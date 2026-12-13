class_name TreeAnimation
extends Node3D


# Configuración de la animación.
@export_group("Impact Animation")
# Ángulo máximo de inclinación del árbol.
@export_range(0.0, 90.0, 1.0) var tilt_angle: float = 12.0
# Tiempo que tarda el árbol en inclinarse.
@export_range(0.1, 5.0, 0.1) var tilt_duration: float = 0.25

# Guarda la rotación original del árbol.
var original_rotation: Vector3

# Evita reproducir varias veces la animación.
var impact_started: bool = false


func _ready() -> void:
	# Guarda la rotación inicial del árbol.
	original_rotation = rotation


func play_impact() -> void:
	# Evita reproducir nuevamente la animación.
	if impact_started:
		return

	impact_started = true

	# Crea la animación de inclinación.
	var tween = create_tween()

	# Inclina el árbol y lo mantiene en esa posición.
	tween.tween_property(
		self,
		"rotation:z",
		original_rotation.z + deg_to_rad(tilt_angle),
		tilt_duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
