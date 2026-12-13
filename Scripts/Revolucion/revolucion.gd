extends Node


func generarRevolucion(
	perfil: Array[Vector2],
	num_copias: int,
	vertices: PackedVector3Array,
	triangulos: PackedInt32Array
) -> void:

	var n := perfil.size()

	# --------------------------------
	# Crear las copias del perfil
	# --------------------------------

	for i in num_copias:

		var angulo := 2.0 * PI * float(i) / float(num_copias)

		for j in n:

			var x := perfil[j].x
			var y := perfil[j].y

			# Rotación alrededor del eje Y
			var x_rot := x * cos(angulo)
			var z_rot := -x * sin(angulo)

			vertices.append(
				Vector3(x_rot, y, z_rot)
			)

	#Unir columnas para generar la malla
	for i in num_copias:
	 
		# La ultima columna se conecta con la primera
		var siguiente := (i + 1) % num_copias

		for j in n - 1:

			var a := i * n + j
			var b := i * n + j + 1
			var c := siguiente * n + j
			var d := siguiente * n + j + 1

			# Primer triángulo
			triangulos.append(a)
			triangulos.append(b)
			triangulos.append(c)

			# Segundo triángulo
			triangulos.append(b)
			triangulos.append(d)
			triangulos.append(c)
