extends CanvasLayer

signal selected_object_changed(object: ObjectM)
signal delivery_progress_changed(delivered_count: int, total_count: int)
signal progress_data_changed(progress_data: Dictionary)

@export_group("Game References")
@export var player: CharacterBody3D
@export var delivery_manager: DeliveryManager

var player_camera: Camera3D
var selected_object: ObjectM = null

signal displayed_object_changed(object: ObjectM)
signal interaction_actions_changed(actions: Array[Dictionary])

var held_object: ObjectM = null
var displayed_object: ObjectM = null
var hold_controller: Node


func _ready() -> void:
	# Primero se localizan las referencias exportadas y se conectan sus senales.
	print("HUDController: Ready")
	print("Player asignado: ", player)
	print("DeliveryManager asignado: ", delivery_manager)

	if player == null:
		push_error("Player has not been assigned.")
	else:
		player_camera = player.get_node_or_null("Head/Camera3D") as Camera3D

		if player_camera == null:
			push_error("Player Camera could not be found.")
		else:
			player_camera.detected_object_changed.connect(
				set_selected_object
			)

	if delivery_manager == null:
		push_error("DeliveryManager has not been assigned.")
	else:
		# Conecta las señales que comunican el progreso general e individual.
		delivery_manager.progress_changed.connect(_on_delivery_progress_changed)
		delivery_manager.progress_data_changed.connect(_on_progress_data_changed)

		# Recupera el progreso inicial para mostrarlo desde el comienzo.
		_on_delivery_progress_changed(
			delivery_manager.delivered_count,
			delivery_manager.total_count
		)

		_on_progress_data_changed(
			delivery_manager.get_progress_data()
		)
	
	hold_controller = player_camera.get_node_or_null("HoldController")

	if hold_controller == null:
		push_error("HoldController could not be found.")
	else:
		hold_controller.held_object_changed.connect(
			_on_held_object_changed
		)




func set_selected_object(object: ObjectM) -> void:
	# Evita reconstruir el HUD si el objeto detectado no cambio.
	if selected_object == object:
		return

	selected_object = object
	# Una seleccion puede modificar tanto el nombre mostrado como las acciones.
	update_displayed_object()
	update_interaction_actions()


func _on_delivery_progress_changed(
	delivered_count: int,
	total_count: int
) -> void:
	# Propaga hacia los paneles el progreso ya calculado por DeliveryManager.
	print("HUDController recibe: ", delivered_count, " / ", total_count)
	
	delivery_progress_changed.emit(
		delivered_count,
		total_count
	)


func _on_held_object_changed(object: ObjectM) -> void:
	# Al cambiar la sujecion se actualiza nombre y accion disponibles.
	held_object = object
	update_displayed_object()
	update_interaction_actions()


func update_displayed_object() -> void:
	# La prioridad es el objeto sujeto; si no existe, se usa el seleccionado.
	var object_to_display: ObjectM = held_object

	if object_to_display == null:
		object_to_display = selected_object

	if displayed_object == object_to_display:
		return

	displayed_object = object_to_display
	# Los controles hijos deciden si muestran u ocultan el panel.
	displayed_object_changed.emit(displayed_object)


func update_interaction_actions() -> void:
	# Cada situacion produce una lista distinta de acciones.
	var actions: Array[Dictionary] = []

	if held_object != null:
		actions.append({
			"input_action": "interact",
			"description": "Soltar objeto"
		})

	elif selected_object != null:
		if not selected_object.is_delivered \
		or selected_object.allow_pickup_after_delivery:
			actions.append({
				"input_action": "interact",
				"description": "Mantener para agarrar"
			})

	interaction_actions_changed.emit(actions)

func _on_progress_data_changed(progress_data: Dictionary) -> void:
	# Comunica los datos individuales de progreso a los elementos del HUD.
	progress_data_changed.emit(progress_data)
