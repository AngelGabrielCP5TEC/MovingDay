class_name ProgressEntry
extends VBoxContainer

# Referencias a los elementos visuales de la barra de progreso.
@onready var object_name_label: Label = $Header/ObjectName
@onready var progress_count_label: Label = $Header/ProgressCount
@onready var progress_bar: ProgressBar = $ProgressBar


func configure(
	display_name: String,
	delivered_count: int,
	required_count: int
) -> void:
	# Actualiza el nombre del tipo de objeto.
	object_name_label.text = display_name

	# Muestra la cantidad entregada y la cantidad necesaria.
	progress_count_label.text = "%d / %d" % [
		delivered_count,
		required_count
	]

	# Establece el objetivo como valor máximo de la barra.
	# Se utiliza 1 cuando el objetivo es 0 para evitar una división por cero.
	progress_bar.max_value = max(required_count, 1)

	# Limita visualmente la barra al objetivo establecido.
	# El contador numérico conserva la cantidad real entregada.
	progress_bar.value = clampi(
		delivered_count,
		0,
		max(required_count, 1)
	)
