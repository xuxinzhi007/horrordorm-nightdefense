extends SceneTree

## End-to-end check: put the hall in the tree (so _ready runs), then verify
## that the scripts are attached, the buttons are wired, and the icons resolved.

const HALL := "res://Scenes/screens/HallScene.tscn"
const BUTTONS := [
	"MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/EnterBtn",
	"MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/CloudBtn",
	"MainContainer/TopBar/TopBarMargin/TopBarHBox/TopActions/SettingsBtn",
	"MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/QuickAccess/FriendsBtn",
]
const ICONS := [
	"MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/ModeIcon",
	"MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/ModeIcon",
	"MainContainer/TopBar/TopBarMargin/TopBarHBox/TopActions/SettingsBtn",
]

var _root = null
var _frames := 0

func _initialize() -> void:
	_root = load(HALL).instantiate()
	get_root().add_child(_root)

func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 4:
		return false

	var script = _root.get_script()
	var report := {
		"root_script": script.resource_path if script != null else null,
		"buttons": [],
		"icons": [],
	}
	for path in BUTTONS:
		var btn = _root.get_node_or_null(NodePath(path))
		if btn == null:
			report["buttons"].append({"node": str(path).get_file(), "error": "not found"})
			continue
		report["buttons"].append({
			"node": str(btn.name),
			"text": str(btn.get("text")),
			"disabled": bool(btn.get("disabled")),
			"pressed_connections": btn.pressed.get_connections().size(),
			"mouse_filter": int(btn.mouse_filter),
		})
	for path in ICONS:
		var node = _root.get_node_or_null(NodePath(path))
		if node == null:
			report["icons"].append({"node": str(path).get_file(), "error": "not found"})
			continue
		var tex = node.get("texture") if node is TextureRect else node.get("icon")
		report["icons"].append({
			"node": str(node.name),
			"texture": tex.resource_path if tex != null else null,
			"size": [tex.get_width(), tex.get_height()] if tex != null else null,
		})

	print("[RESULT]" + JSON.stringify(report))
	_root.queue_free()
	quit(0)
	return true
