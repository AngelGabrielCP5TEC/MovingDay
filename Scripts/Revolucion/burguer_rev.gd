
extends MeshInstance3D

@export var textura: Texture2D


func _ready() -> void:

	# Perfil 2D de la hamburguesa
	var perfil: Array[Vector2] = [
		Vector2(0.0, 0.0), #inicio del pan
		Vector2(0.6, 0.0),
		Vector2(0.6, 0.2),
		Vector2(0.5, 0.2), #fin del pan - inicio de la carne
		Vector2(0.6, 0.3),
		Vector2(0.5, 0.4), #fin de la carne - inicio del queso
		Vector2(0.55, 0.45),
		Vector2(0.5, 0.5), #fin del queso - inicio del pan
		Vector2(0.6, 0.5),
		Vector2(0.6, 0.7),
		Vector2(0.4, 0.9),
		Vector2(0.2, 1.0),
		Vector2(0.0, 1.0) #fin del pan
	]

	var vertices := PackedVector3Array([])
	var triangulos := PackedInt32Array([])

	# Generar objeto de revolucion
	Revolucion.generarRevolucion(
		perfil, 8, vertices, triangulos
	)

	# Calcular normales y coordenadas UV
	var normales := Utilidades.calcNormales(vertices, triangulos)
	var uvs := Utilidades.calcUV(vertices)

	# Crear tablas de la malla
	var tablas: Array = []
	tablas.resize(Mesh.ARRAY_MAX)

	tablas[Mesh.ARRAY_VERTEX] = vertices
	tablas[Mesh.ARRAY_INDEX] = triangulos
	tablas[Mesh.ARRAY_NORMAL] = normales
	tablas[Mesh.ARRAY_TEX_UV] = uvs

	# Crear ArrayMesh
	mesh = ArrayMesh.new()

	mesh.add_surface_from_arrays(
		Mesh.PRIMITIVE_TRIANGLES,
		tablas
	)

	# Crear material
	var mat := StandardMaterial3D.new()

	mat.albedo_texture = textura
	mat.albedo_color = Color.WHITE

	mat.metallic = 0.0
	mat.roughness = 0.5

	material_override = mat
