extends Control

@onready var delivered_count_label: Label = $DeliveryInfo/Content/DeliveredCount
@onready var hud_controller: CanvasLayer = $"../.."


func _ready() -> void:
	print("EnvironmentHUD: Ready")
	print("HUDController encontrado: ", hud_controller)

	hud_controller.delivery_progress_changed.connect(
		update_delivery_progress
	)


func update_delivery_progress(
	delivered_count: int,
	total_count: int
) -> void:
	# Formatea los enteros recibidos como el texto visible del progreso.
	print("EnvironmentHUD recibe: ", delivered_count, " / ", total_count)

	delivered_count_label.text = "Progreso: %d / %d" % [
		delivered_count,
		total_count
	]
