
class_name DeliveryManager
extends Node

# Señales
signal progress_changed(delivered_count: int, total_count: int)
signal progress_data_changed(progress_data: Dictionary)

#Se emite cuando se han completado todos los objetivos de entrega.
signal all_deliveries_completed


# Configuración manual de las cantidades necesarias para cada tipo de objeto.
# La clave debe coincidir con el object_name definido en ObjectM.
@export_group("Progress Configuration")
@export var required_objects: Dictionary = {
	"Burger": 1,
	"Box": 1
}


# Progreso general de todos los objetos.
var delivered_count: int = 0
var total_count: int = 0

# Evita que el evento de finalización se ejecute más de una vez.
var completion_event_started: bool = false

# Guarda la cantidad de objetos entregados de cada tipo.
var delivered_by_type: Dictionary = {}

# Guarda la cantidad necesaria de cada tipo de objeto.
var required_by_type: Dictionary = {}


func _ready() -> void:
	# Espera a que los demás nodos terminen su inicialización.
	call_deferred("initialize_progress")


func initialize_progress() -> void:
	# Busca todos los objetos registrados como entregables.
	var objects := get_tree().get_nodes_in_group("deliverable_objects")

	# Inicializa los contadores utilizando las cantidades configuradas.
	for object_type in required_objects:
		delivered_by_type[object_type] = 0
		required_by_type[object_type] = int(
			required_objects[object_type]
		)

	# Conecta las señales de los objetos que tienen progreso configurado.
	for object in objects:
		# El sistema solo contabiliza objetos que hereden de ObjectM.
		if not object is ObjectM:
			continue

		var object_type: String = object.object_name

		# Ignora los objetos que no tienen una cantidad configurada.
		if not delivered_by_type.has(object_type):
			continue

		object.delivered.connect(
			_on_object_delivered.bind(object_type)
		)

		object.delivery_reverted.connect(
			_on_object_delivery_reverted.bind(object_type)
		)

		# Recupera el estado inicial de los objetos entregados.
		if object.is_delivered:
			delivered_by_type[object_type] += 1

	# Calcula y comunica el progreso inicial.
	update_global_progress()
	emit_progress_updates()


func _on_object_delivered(
	_release_from_holder: bool,
	object_type: String
) -> void:
	# Comprueba que el tipo de objeto tenga un contador registrado.
	if not delivered_by_type.has(object_type):
		return

	# Aumenta el progreso del tipo de objeto correspondiente.
	delivered_by_type[object_type] += 1

	update_global_progress()
	emit_progress_updates()


func _on_object_delivery_reverted(object_type: String) -> void:
	# Comprueba que el tipo de objeto tenga un contador registrado.
	if not delivered_by_type.has(object_type):
		return

	# Resta el objeto entregado sin permitir valores negativos.
	delivered_by_type[object_type] = max(
		0,
		delivered_by_type[object_type] - 1
	)

	update_global_progress()
	emit_progress_updates()


func update_global_progress() -> void:
	# Reinicia los valores generales antes de calcularlos.
	delivered_count = 0
	total_count = 0

	# Suma el progreso de todos los tipos de objetos.
	for object_type in delivered_by_type:
		delivered_count += delivered_by_type[object_type]
		total_count += required_by_type[object_type]


func emit_progress_updates() -> void:
	# Comprueba si se han completado todos los objetivos.
	check_all_deliveries_completed()

	# Mantiene la señal anterior para que el HUD actual siga funcionando.
	progress_changed.emit(delivered_count, total_count)

	# Comunica el progreso individual de cada tipo de objeto.
	progress_data_changed.emit(get_progress_data())


func get_progress_data() -> Dictionary:
	# Construye un diccionario con los datos necesarios para cada barra.
	var progress_data: Dictionary = {}

	for object_type in delivered_by_type:
		progress_data[object_type] = {
			"delivered": delivered_by_type[object_type],
			"required": required_by_type[object_type]
		}

	return progress_data



func check_all_deliveries_completed() -> void:
	# Evita iniciar el evento más de una vez.
	if completion_event_started:
		return

	# Evita considerar completada una misión sin objetivos.
	if total_count <= 0:
		return

	# Comprueba si se han alcanzado todos los objetivos.
	if delivered_count >= total_count:
		completion_event_started = true

		# Comunica que todos los objetivos han sido completados.
		all_deliveries_completed.emit()
