extends ObjectArea

@export_group("Delivery Settings")
@export var release_object_on_delivery: bool =true #True si entregar libera el objeto al soltarlo
@export var allow_pickup_after_delivery: bool =false #True si el objeto puede volver a recogerse mientras permanece en la zona.


func _ready() -> void:
	super._ready()

	#Las conexiones llaman a reglas propias de entrega.
	object_entered.connect(_on_object_entered)
	object_exited.connect(_on_object_exited)


func _on_object_entered(object: ObjectM) -> void:
	#Evita marcar y contabilizar dos veces el mismo objeto.
	if object.is_delivered:
		return

	#Guarda en el objeto la regla que usara InteractionController.
	object.allow_pickup_after_delivery = allow_pickup_after_delivery

	# Emite delivered: DeliveryManager contara el cambio y el holder puede soltarlo.
	object.deliver(release_object_on_delivery)

	print("DeliveryZone: Object delivered - ", object.object_name)


func _on_object_exited(object: ObjectM) -> void:
	# Solo un objeto entregado puede revertir su entrega al salir.
	if not object.is_delivered:
		return

	# Al salir del área, el objeto deja de considerarse entregado
	object.undo_delivery()

	print("DeliveryZone: Object delivery reverted - ", object.object_name)
