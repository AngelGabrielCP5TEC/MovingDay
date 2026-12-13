extends Camera3D

# Se emite al seleccionar o perder un objeto detectado.
signal detected_object_changed(object: ObjectM)

@onready var interaction_ray: RayCast3D = $InteractionRay
@onready var hold_controller: Node = $HoldController
@onready var hold_point: Marker3D = $HoldPoint
@onready var player: CharacterBody3D = get_parent().get_parent()

#Objeto detectado actualmente
var detected_object: ObjectM = null
@export var detected_object_name: String = ""


func _process(_delta: float) -> void:
	update_detected_object()



func update_detected_object() -> void:
	# Obliga al RayCast a calcular su colision antes de consultar el resultado.
	interaction_ray.force_raycast_update()

	#Limita detectar objetos solo cuando está libre
	if hold_controller.is_holding_object():
		update_detection_state(null)
		return

	if not interaction_ray.is_colliding():
		update_detection_state(null)
		return

	var collider= interaction_ray.get_collider()

	#Solo los objetos que heredan de ObjectM pueden ser seleccionados.
	if collider is ObjectM:
		update_detection_state(collider)
	else:
		update_detection_state(null)


func update_detection_state(new_object: ObjectM) -> void:
	#Evita emitir cambios si el objeto detectado sigue siendo el mismo.
	if detected_object == new_object:
		return

	detected_object = new_object
	detected_object_name = ""

	if detected_object != null:
		detected_object_name = detected_object.object_name

	#El HUD puede reaccionar a la seleccion o perdida del objeto.
	detected_object_changed.emit(detected_object)



func _unhandled_input(event: InputEvent) -> void:
	# Una pulsacion intenta iniciar la sujecion; se ignoran repeticiones.
	if event.is_action_pressed("interact") and not event.is_echo():
		try_pickup_object()

	# Soltar el boton libera cualquier objeto que siga sujeto.
	if event.is_action_released("interact"):
		hold_controller.release_object()


func try_pickup_object() -> void:
	#Limita sujetar un objeto a la vez
	if hold_controller.is_holding_object():
		return

	if detected_object == null:
		return

	# Los objetos entregados solo pueden recogerse si su zona lo permite.
	if detected_object.is_delivered and not detected_object.allow_pickup_after_delivery:
		return

	# HoldController conserva el estado y ObjectM aplica el comportamiento fisico.
	hold_controller.try_hold_object(
		detected_object,
		hold_point,
		player
	)


func _notification(what: int) -> void:
	# Evita mantener un objeto sujeto si el usuario cambia a otra ventana.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if is_node_ready():
			hold_controller.release_object()
