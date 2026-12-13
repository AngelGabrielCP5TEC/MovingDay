extends Control

@onready var object_name_label: Label = $ObjectInfo/Content/ObjectName
@onready var hud_controller: CanvasLayer = $"../.."


func _ready() -> void:
	# Al iniciar no se muestra informacion de objetos hasta existir una seleccion.
	hide()

	# Cada cambio de objeto mostrado actualiza este panel.
	hud_controller.displayed_object_changed.connect(
		update_displayed_object
	)


func update_displayed_object(object: ObjectM) -> void:
	# Null significa que no hay objeto seleccionado ni objeto sujeto.
	if object == null:
		hide()
		return

	object_name_label.text = object.object_name
	show()
