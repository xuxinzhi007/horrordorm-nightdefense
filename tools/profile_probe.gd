extends Node

## Loads ProfileScene, lets it lay out, then dumps the geometry to
## res://.godot/profile_probe.json so the redesign can be checked without
## opening the editor. (ProfileScene wraps MainContainer in a ScrollContainer at
## runtime, so nodes are looked up by name instead of by absolute path.)

const TARGET := "res://Scenes/screens/ProfileScene.tscn"
const OUT := "res://.godot/profile_probe.json"
const NAMES := [
	"HeaderBar", "IdentityCard", "DetailColumn", "AvatarStack", "QuickStats",
	"EditProfileBtn", "SecurityBtn", "BackHallBtn", "GrowthCard", "LevelProgress",
	"TabSection", "TabButtons", "TabContent", "TabContentScroll", "TabContentContainer",
	"FooterLabel",
]

var _scene: Node
var _done := false


func _ready() -> void:
	_scene = load(TARGET).instantiate()
	add_child(_scene)


func _process(_delta: float) -> void:
	if _done:
		return
	_done = true
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	var rows := []
	for node_name in NAMES:
		var node := _scene.find_child(node_name, true, false) as Control
		if node == null:
			rows.append({"node": node_name, "error": "missing"})
			continue
		rows.append({
			"node": node_name,
			"size": [round(node.size.x), round(node.size.y)],
			"pos": [round(node.position.x), round(node.position.y)],
			"visible": node.is_visible_in_tree(),
		})
	var content := _scene.find_child("TabContentContainer", true, false)
	var viewport := get_viewport().get_visible_rect().size
	var payload := {
		"viewport": [round(viewport.x), round(viewport.y)],
		"tab_rows": content.get_child_count() if content != null else -1,
		"nodes": rows,
	}

	var path := ProjectSettings.globalize_path(OUT)
	var handle := FileAccess.open(path, FileAccess.WRITE)
	if handle != null:
		handle.store_string(JSON.stringify(payload, "  "))
		handle.close()
		print("[INFO] profile probe written to " + path)
	else:
		print("[ERROR] cannot write " + path)
	get_tree().quit(0)
