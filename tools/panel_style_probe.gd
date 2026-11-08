extends Node

## Verifies that UiPanelStyle actually rewrote the node-level theme overrides
## (rather than being clobbered by the panel's own _apply_theme).

const TARGETS := [
	"res://Scenes/screens/LoginScreen.tscn",
	"res://Scenes/screens/RegisterScreen.tscn",
	"res://Scenes/overlays/CharacterBuildPanel.tscn",
]
const OUT := "res://.godot/panel_style_probe.json"

var _results := []
var _index := -1
var _current: Node


func _ready() -> void:
	_next()


func _next() -> void:
	_index += 1
	if _current != null:
		_current.queue_free()
		_current = null
	if _index >= TARGETS.size():
		var handle := FileAccess.open(ProjectSettings.globalize_path(OUT), FileAccess.WRITE)
		if handle != null:
			handle.store_string(JSON.stringify({"panels": _results}, "  "))
			handle.close()
			print("[INFO] panel style probe written")
		get_tree().quit(0)
		return
	_current = load(TARGETS[_index]).instantiate()
	add_child(_current)


func _process(_delta: float) -> void:
	if _current == null:
		return
	await get_tree().process_frame
	await get_tree().process_frame

	var report := {"scene": TARGETS[_index], "cards": [], "buttons": [], "inputs": [], "progress": []}
	_collect(_current, report)
	_results.append(report)
	_next()


func _collect(node: Node, report: Dictionary) -> void:
	if node is PanelContainer and report["cards"].size() < 6:
		var combined := node.get_combined_minimum_size()
		report["cards"].append({
			"node": str(node.name),
			"radius": _radius(node.get_theme_stylebox("panel")),
			"size": [round(node.size.x), round(node.size.y)],
			"min": [round(combined.x), round(combined.y)],
			"scale": [snappedf(node.scale.x, 0.001), snappedf(node.scale.y, 0.001)],
		})
	elif node is Button and report["buttons"].size() < 8:
		var style: StyleBox = node.get_theme_stylebox("normal")
		report["buttons"].append({
			"node": str(node.name),
			"radius": _radius(style),
			"bg": _bg(style),
			"min_h": int(node.custom_minimum_size.y),
		})
	elif node is LineEdit and report["inputs"].size() < 4:
		report["inputs"].append({
			"node": str(node.name),
			"radius": _radius(node.get_theme_stylebox("normal")),
			"min_h": int(node.custom_minimum_size.y),
		})
	elif node is ProgressBar and report["progress"].size() < 4:
		report["progress"].append({"node": str(node.name), "radius": _radius(node.get_theme_stylebox("fill"))})
	for child in node.get_children():
		_collect(child, report)


func _radius(style: StyleBox) -> int:
	if style is StyleBoxFlat:
		return int((style as StyleBoxFlat).corner_radius_top_left)
	return -1


func _bg(style: StyleBox) -> String:
	if style is StyleBoxFlat:
		var color := (style as StyleBoxFlat).bg_color
		return "#%02x%02x%02x" % [int(color.r * 255.0), int(color.g * 255.0), int(color.b * 255.0)]
	return "-"
