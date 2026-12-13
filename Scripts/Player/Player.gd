
extends CharacterBody3D

# Estos valores aparecen en el Inspector y permiten ajustar el movimiento.
@export_group("Movement")
@export var move_speed: float = 5.0
@export var jump_velocity: float = 4.5

# Sensibilidad aplicada a los movimientos horizontal y vertical del raton.
@export_group("Camera")
@export var mouse_sensitivity: float = 0.002

@onready var head: Node3D = $Head

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	#El cursor queda capturado en la ventana
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	#Movimiento de la cabeza mediante el movimiento del ratón
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		#Impide mirar completamente hacia arriba o hacia abajo
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89.0), deg_to_rad(89.0))

	#Libera el cursor para que pueda salir de la ventana del juego conESC
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _physics_process(delta: float) -> void:
	#Aplica gravedad
	if not is_on_floor():
		velocity.y -= gravity * delta

	#Detecta si está en el suelo para permitir saltar
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Input.get_vector() convierte las cuatro teclas WASD en un Vector2.
	var input_dir := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
        "move_backward"
	)

	# Se transforma la direccion local del personaje a direccion global.
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	# Si hay movimiento se asigna velocidad; si no, se reduce hasta cero.
	if direction:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

	# Godot mueve el cuerpo y procesa las colisiones de esta iteracion de fisicas.
	move_and_slide()
