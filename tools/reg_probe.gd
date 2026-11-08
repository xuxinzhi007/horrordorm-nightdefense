extends Node

## Measures the registration card so its fixed offsets and non-uniform scale can
## be replaced with something that actually fits the content.

const TARGET := "res://Scenes/screens/RegisterScreen.tscn"
const OUT := "res://.godot/reg_probe.json"

var _scene: Node


func _ready() -> void:
	_scene = load(TARGET).instantiate()
	add_child(_scene)


func _process(_delta: float) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	var card := _scene.find_child("MainCard", true, false) as Control
	var viewport := get_viewport().get_visible_rect().size
	var report := {"viewport": [round(viewport.x), round(viewport.y)]}
	if card != null:
		var combined := card.get_combined_minimum_size()
		report["card"] = {
			"size": [round(card.size.x), round(card.size.y)],
			"min": [round(combined.x), round(combined.y)],
			"scale": [snappedf(card.scale.x, 0.001), snappedf(card.scale.y, 0.001)],
			"offset": [round(card.offset_left), round(card.offset_top), round(card.offset_right), round(card.offset_bottom)],
		}
	var handle := FileAccess.open(ProjectSettings.globalize_path(OUT), FileAccess.WRITE)
	if handle != null:
		handle.store_string(JSON.stringify(report, "  "))
		handle.close()
		print("[INFO] reg probe written")
	get_tree().quit(0)
