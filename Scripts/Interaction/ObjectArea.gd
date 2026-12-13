class_name ObjectArea
extends Area3D

signal object_entered(object: ObjectM)
signal object_exited(object: ObjectM)


@export_group("Object Filtering")
@export var accepted_object_names: Array[String] = [] #Lista  de nombres. Si queda vacia acepta cualquier ObjectM

var detected_objects: Array[ObjectM] = []


func _ready() -> void:
	# Conecta las colisiones propias de Area3D con los metodos de filtrado.
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	# Esta area solo responde a objetos manipulables.
	if not body is ObjectM:
		return

	if not accepts_object(body):
		return

	# Evita anadir dos veces el mismo objeto si recibe varios avisos.
	if detected_objects.has(body):
		return

	detected_objects.append(body)
	object_entered.emit(body)


func _on_body_exited(body: Node3D) -> void:
	# Solo se procesa la salida si este nodo habia registrado el objeto.
	if not body is ObjectM:
		return

	if not detected_objects.has(body):
		return

	detected_objects.erase(body)
	object_exited.emit(body)


func accepts_object(object: ObjectM) -> bool:
	# Una lista vacia representa el filtro general: acepta todos los objetos.
	if accepted_object_names.is_empty():
		return true

	# Si hay lista, el nombre del objeto debe estar entre los permitidos.
	return accepted_object_names.has(object.object_name)


func get_object_count() -> int:
	# Devuelve una instantanea del numero actual de objetos aceptados.
	return detected_objects.size()
