class_name FoodTruck
extends Node3D


# Referencia al sistema encargado de gestionar las entregas.
@export_group("References")
@export var delivery_manager: DeliveryManager


# Referencia al PathFollow3D que controla el recorrido del carrito.
@export var path_follow: PathFollow3D
# Referencia al árbol que recibirá el impacto.
@export var tree_animation: TreeAnimation
#Escena que se instancia (debería ser una partícula) cuando el FoodTruck avanza.
@export var smock_particles_scene: PackedScene


# Configuración del movimiento.
@export_group("Departure Animation")

# Tiempo que tarda el carrito en recorrer toda la trayectoria.
@export_range(0.1, 60.0, 0.1) var departure_duration: float = 6.0



# Indica si el carrito ya ha comenzado su secuencia de salida.
var departure_started: bool = false

# Almacena el Tween encargado de animar el recorrido.
var departure_tween: Tween


func _ready() -> void:
	# Comprueba que se haya asignado el DeliveryManager.
	if delivery_manager == null:
		push_error("FoodTruck: DeliveryManager has not been assigned.")
		return

	# Comprueba que se haya asignado el PathFollow3D.
	if path_follow == null:
		push_error("FoodTruck: PathFollow3D has not been assigned.")
		return
	
	# Comprueba que se haya asignado la animación del árbol.
	if tree_animation == null:
		push_error("FoodTruck: TreeAnimation has not been assigned.")
		return

	# Sitúa el carrito al principio de la trayectoria.
	path_follow.progress_ratio = 0.0

	# Escucha el evento de finalización de todas las entregas.
	delivery_manager.all_deliveries_completed.connect(
		start_departure
	)


func start_departure() -> void:
	# Evita iniciar la secuencia más de una vez.
	if departure_started:
		return

	# Comprueba que exista una trayectoria válida.
	if path_follow == null:
		push_error("FoodTruck: Cannot start departure without PathFollow3D.")
		return

	departure_started = true

	# Crea la animación que desplazará el carrito por la trayectoria.
	departure_tween = create_tween()

	# Anima el progreso desde la posición inicial hasta el final.
	departure_tween.tween_property(
		path_follow,
		"progress_ratio",
		1.0,
		departure_duration
	).set_trans(Tween.TRANS_LINEAR)

	# Informa cuando el carrito haya terminado el recorrido.
	departure_tween.finished.connect(_on_departure_finished)


func _on_departure_finished() -> void:
	# Confirma que el recorrido ha terminado.
	print("FoodTruck: Departure movement completed.")

	# Reproduce la animación de impacto del árbol.
	tree_animation.play_impact()
