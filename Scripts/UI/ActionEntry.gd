extends HBoxContainer

@onready var input_label: Label = $InputLabel
@onready var description_label: Label = $DescriptionLabel


func configure(input_text: String, description_text: String) -> void:
	# Convierte los datos de una accion en dos etiquetas visibles.
	input_label.text = input_text
	description_label.text = description_text
