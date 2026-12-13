extends Control

const ACTION_ENTRY_SCENE: PackedScene = preload(
	"res://Scenes/UI/ActionEntry.tscn"
)

@onready var actions_container: VBoxContainer = (
	$InteractionInfo/ActionsContainer
)

@onready var hud_controller: CanvasLayer = $"../.."


func _ready() -> void:
	# Sin acciones disponibles el panel permanece oculto.
	hide()

	hud_controller.interaction_actions_changed.connect(
		update_actions
	)


func update_actions(actions: Array[Dictionary]) -> void:
	# Las entradas anteriores se eliminan antes de recrear las actuales.
	clear_actions()

	if actions.is_empty():
		hide()
		return

	for action in actions:
		var action_entry = ACTION_ENTRY_SCENE.instantiate()

		actions_container.add_child(action_entry)

		# Traduce el nombre interno de la accion a texto visible.
		action_entry.configure(
			get_input_display_name(action.get("input_action", "")),
			action.get("description", "")
		)

	show()


func clear_actions() -> void:
	# queue_free elimina los nodos al final del ciclo seguro de procesamiento.
	for child in actions_container.get_children():
		child.queue_free()


func get_input_display_name(action_name: String) -> String:
	# Permite mostrar automaticamente el control configurado en el Input Map.
	var events := InputMap.action_get_events(action_name)
	var input_names: Array[String] = []

	for event in events:
		var input_name := ""

		if event is InputEventMouseButton:
			match event.button_index:
				MOUSE_BUTTON_LEFT:
					input_name = "Click izquierdo"
				MOUSE_BUTTON_RIGHT:
					input_name = "Click derecho"
				MOUSE_BUTTON_MIDDLE:
					input_name = "Click central"
				_:
					input_name = "Botón del ratón"

		elif event is InputEventKey:
			var keycode: Key = event.physical_keycode

			if keycode == 0:
				keycode = event.keycode

			input_name = OS.get_keycode_string(keycode)

		elif event is InputEventJoypadButton:
			input_name = "Botón de mando"

		if input_name != "" and not input_names.has(input_name):
			input_names.append(input_name)

	return " / ".join(input_names)
