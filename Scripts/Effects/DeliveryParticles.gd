extends Node3D

# Referencia al sistema de partículas.
@onready var particles: GPUParticles3D = $GPUParticles3D


func _ready() -> void:
	# Cuando termine la animación, elimina toda la escena.
	particles.finished.connect(queue_free)

	# Inicia la emisión de partículas.
	particles.emitting = true
