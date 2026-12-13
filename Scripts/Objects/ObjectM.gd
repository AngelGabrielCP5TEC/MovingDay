@abstract
class_name ObjectM extends RigidBody3D

# Identificación
@export var object_name: String = "ObjectM"

# Dimensiones físicas del objeto
@export_group("Dimensiones")
@export var object_width: float = 1.0
@export var object_height: float = 1.0
@export var object_depth: float = 1.0

# Propiedades de transporte
@export_group("Transporte")
@export var hold_distance: float = 1.5
@export var hold_stiffness: float = 50.0
@export var hold_damping: float = 8.0
@export var hold_max_speed: float = 5.0
@export var max_angular_deviation: float = 10.0
@export var rotation_stiffness: float = 20.0
@export var rotation_damping: float = 5.0

# Variables para sujeción
var hold_point: Node3D = null
var holding_player: CharacterBody3D = null
var original_collision_mask: int = 0
var hold_rotation: Quaternion

# Estado del objeto
var is_held: bool = false
var is_delivered: bool = false
var angular_deviation_exceeded: bool = false
var allow_pickup_after_delivery: bool = false

signal delivered(release_from_holder: bool)
signal delivery_reverted


# Configuración del objeto
@abstract
func configure_object() -> void


func _ready() -> void:
	# Cada clase concreta usa configure_object() para asignar nombre y propiedades.
	configure_object()


# Funciones para sujetarlo

func start_holding(target: Node3D, player: CharacterBody3D) -> void:
	#Registro de estado en consola (Borrar después
	print("ObjectM: start_holding ejecutado")
	print("HoldPoint: ", target.global_position)

	is_held = true
	hold_point = target
	holding_player = player

	# El objeto no empieza con una rotacion dirigida hacia un eje concreto.
	hold_rotation = Quaternion.IDENTITY

	#Evitar que el jugador que toma al objeto y este colisionen
	add_collision_exception_with(holding_player)


func stop_holding() -> void:
	is_held = false
	hold_point = null

	if is_instance_valid(holding_player):
		remove_collision_exception_with(holding_player)

	holding_player = null


#Físicas del objeto
func _physics_process(_delta: float) -> void:
	#Si no esta sujeto no se aplican fuerzas de sujeción
	if not is_held or hold_point == null:
		return

	var displacement := hold_point.global_position - global_position
	# La diferencia de posicion se transforma en una velocidad deseada.
	var target_velocity := displacement * hold_stiffness
	# limit_length evita que el objeto salga disparado al alejarse demasiado.
	target_velocity = target_velocity.limit_length(hold_max_speed)

	var velocity_difference := target_velocity - linear_velocity
	# Damping convierte la diferencia de velocidad en fuerza y compensa la masa.
	var movement_force := velocity_difference * hold_damping * mass

	apply_central_force(movement_force)
	# Detecta si el objeto sujeto se ha inclinado demasiado respecto a su referencia.
	check_angular_deviation()


# Control de rotación mediante la inercia

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	# Este metodo forma parte de la integracion de fisicas de Godot.
	if not is_held:
		return

	var current_rotation := state.transform.basis.get_rotation_quaternion()
	# La diferencia entre la rotacion actual y la referencia produce el error.
	var rotation_difference := hold_rotation * current_rotation.inverse()

	if rotation_difference.w < 0.0:
		rotation_difference = Quaternion(
			-rotation_difference.x,
			-rotation_difference.y,
			-rotation_difference.z,
			-rotation_difference.w
		)

	var rotation_axis := Vector3(
		rotation_difference.x,
		rotation_difference.y,
		rotation_difference.z
	)

	if rotation_axis.length_squared() < 0.000001:
		return

	# Se convierte el eje de rotacion y su intensidad en un angulo.
	var rotation_angle := 2.0 * atan2(
		rotation_axis.length(),
		rotation_difference.w
	)

	rotation_axis = rotation_axis.normalized()

	var rotation_error := rotation_axis * rotation_angle

	# Rigidez corrige el error y damping evita oscilaciones permanentes.
	var target_angular_acceleration := (
		rotation_error * rotation_stiffness
		- state.angular_velocity * rotation_damping
	)

	var correction_torque := (
		# La inercia inversa convierte aceleracion angular deseada en torque.
		state.inverse_inertia_tensor.inverse()
		* target_angular_acceleration
	)

	state.apply_torque(correction_torque)

# Eventos de desviación angular

func on_angular_deviation_exceeded(angle_degrees: float) -> void:
	# Punto de extension para que una subclase pueda reaccionar visual o fisicamente.
	pass


func on_angular_deviation_recovered() -> void:
	# Punto de extension para restaurar estado al volver dentro del limite.
	pass


func check_angular_deviation() -> void:
	# Sin sujecion no puede existir una desviacion activa.
	if not is_held:
		angular_deviation_exceeded = false
		return

	var current_rotation := global_basis.get_rotation_quaternion()
	var rotation_difference := hold_rotation * current_rotation.inverse()

	# Se calcula cuanto ha girado el objeto respecto a Quaternion.IDENTITY.
	var angle_degrees := rad_to_deg(
		2.0 * atan2(
			Vector3(
				rotation_difference.x,
				rotation_difference.y,
				rotation_difference.z
			).length(),
			absf(rotation_difference.w)
		)
	)

	if angle_degrees > max_angular_deviation:
		if not angular_deviation_exceeded:
			angular_deviation_exceeded = true
			on_angular_deviation_exceeded(angle_degrees)
	else:
		if angular_deviation_exceeded:
			angular_deviation_exceeded = false
			on_angular_deviation_recovered()




#Entrega

func deliver(release_from_holder: bool) -> void:
	#Evitar doble entrega
	if is_delivered:
		return

	is_delivered = true
	# El booleano indica si HoldController debe soltar el objeto.
	delivered.emit(release_from_holder)


func undo_delivery() -> void:
	if not is_delivered:
		return

	is_delivered = false
	delivery_reverted.emit()
