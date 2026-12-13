extends Node

# Limite de distancia permitida entre el jugador y el objeto sujeto.
@export_group("Transport")
@export var max_hold_distance: float = 4.0

var held_object: ObjectM = null
var player: CharacterBody3D = null

#Permite al HUD saber cuando empieza o termina una sujecion.
signal held_object_changed(object: ObjectM)


func try_hold_object(
	object: ObjectM,
	hold_point: Node3D,
	player_reference: CharacterBody3D
) -> void:
	#Limita a solo poder cargar un objeto a la vez
	if held_object != null:
		return

	held_object= object
	player= player_reference

	#El objeto recibe el hold point y aplica las fuerzas necesarias para moverlo ahí
	held_object.start_holding(hold_point, player)
	#Si el objeto se entrega, el controlador decide si debe soltarlo.
	
	# Evita conectar varias veces la misma señal al mismo método.
	if not object.delivered.is_connected(_on_object_delivered):
		object.delivered.connect(_on_object_delivered)

	held_object_changed.emit(held_object)


func release_object() -> void:
	# No hace nada si no hay nada sujeto.
	if held_object == null:
		return

	var released_object := held_object

	# Detiene las fuerzas y elimina cualquier referencia temporal del objeto.
	if is_instance_valid(released_object):
		released_object.stop_holding()

	held_object = null
	player = null

	held_object_changed.emit(null)



func is_holding_object() -> bool:
	return held_object != null


func _physics_process(_delta: float) -> void:
	#Sin objeto sujeto no se realizan comprobaciones.
	if held_object == null:
		return

	# El objeto pudo ser eliminado mientras seguia registrado como sujeto.
	if not is_instance_valid(held_object):
		held_object = null
		player = null
		return

	#Si el jugador desaparece o deja de ser valido, se cancela la sujecion
	if player == null or not is_instance_valid(player):
		release_object()
		return

	#Se mide la distancia real entre las posiciones globales.
	var distance := player.global_position.distance_to(
		held_object.global_position
	)

	#Si el objeto está muy lejos, se cancela la sujeción
	if distance > max_hold_distance:
		release_object()


func _on_object_delivered(release_from_holder: bool) -> void:
	#La DeliveryZone decide si la entrega debe soltar automaticamente el objeto.
	if release_from_holder:
		release_object()
