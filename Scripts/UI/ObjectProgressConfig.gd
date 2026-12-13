class_name ObjectProgressConfig
extends Resource

# Modos disponibles para determinar la cantidad necesaria.
enum TargetMode {
	MANUAL,
	AUTOMATIC
}

@export_group("Object")
@export var object_name: String = "Burger"
@export var display_name: String = "Hamburguesas"

@export_group("Progress")
@export var target_mode: TargetMode = TargetMode.MANUAL
@export_range(0, 999, 1) var required_count: int = 1

@export_group("Appearance")
@export var icon: Texture2D
@export var bar_color: Color = Color.WHITE
