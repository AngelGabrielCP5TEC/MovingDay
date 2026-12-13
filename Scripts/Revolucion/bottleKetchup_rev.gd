
extends MeshInstance3D

@export var textura: Texture2D


func _ready() -> void:

	# Perfil 2D de la botella de ketchup o mostaza
	var perfil: Array[Vector2] = [
		Vector2(0.0, 0.0),
		Vector2(0.15, 0.0),
		Vector2(0.15, 0.05),
		Vector2(0.2, 0.05),
		Vector2(0.2, 0.75),
		Vector2(0.15, 0.75), 
		Vector2(0.15, 0.8),
		Vector2(0.03, 0.8),
		Vector2(0, 1)
	]

	var vertices := PackedVector3Array([])
	var triangulos := PackedInt32Array([])

	# Generar objeto de revolucion
	Revolucion.generarRevolucion(
		perfil, 6, vertices, triangulos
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
	mat.roughness = 1

	material_override = mat
