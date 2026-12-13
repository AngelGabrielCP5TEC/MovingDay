
extends Control

# Escena reutilizable que representa cada barra de progreso.
const PROGRESS_ENTRY_SCENE: PackedScene = preload(
	"res://Scenes/UI/ProgressEntry.tscn"
)

# Referencias a los elementos de la interfaz.
@onready var delivered_count_label: Label = $DeliveryInfo/Content/DeliveredCount
@onready var progress_container: VBoxContainer = $DeliveryInfo/Content/ProgressContainer
@onready var hud_controller: CanvasLayer = $"../.."

# Guarda las barras creadas para poder actualizarlas sin duplicarlas.
var progress_entries: Dictionary = {}


func _ready() -> void:
	# Conecta las señales que comunican el progreso del juego.
	hud_controller.delivery_progress_changed.connect(
		update_delivery_progress
	)

	hud_controller.progress_data_changed.connect(
		update_progress_entries
	)


func update_delivery_progress(
	delivered_count: int,
	total_count: int
) -> void:
	# Actualiza el contador general de objetos entregados.
	delivered_count_label.text = "Progreso total: %d / %d" % [
		delivered_count,
		total_count
	]


func update_progress_entries(progress_data: Dictionary) -> void:
	# Recorre los tipos de objetos y actualiza sus respectivas barras.
	for object_type in progress_data:
		var object_data: Dictionary = progress_data[object_type]

		# Comprueba si ya existe una barra para este tipo de objeto.
		if not progress_entries.has(object_type):
			create_progress_entry(object_type)

		# Recupera la instancia correspondiente.
		var progress_entry: ProgressEntry = progress_entries[object_type]

		# Actualiza la información visual de la barra.
		progress_entry.configure(
			object_type,
			object_data["delivered"],
			object_data["required"]
		)


func create_progress_entry(object_type: String) -> void:
	# Crea una nueva instancia de la escena de progreso.
	var progress_entry = PROGRESS_ENTRY_SCENE.instantiate()

	# Añade la barra al contenedor de progreso.
	progress_container.add_child(progress_entry)

	# Guarda la referencia para poder actualizarla posteriormente.
	progress_entries[object_type] = progress_entry
