class_name Box
extends ObjectM


func configure_object() -> void:
	# Asigna el identificador y las dimensiones fisicas de la caja.
	object_name = "Box"

	object_width = 1.0
	object_height = 1.0
	object_depth = 1.0

	#Variable de RigidBody3D
	mass = 5.0
