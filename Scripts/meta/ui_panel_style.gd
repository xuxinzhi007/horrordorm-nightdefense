extends RefCounted

## One place that decides how an overlay/panel looks.
##
## Every panel used to build its own Theme in `_apply_theme()`, so the same
## "primary button" or "glass card" existed in five slightly different shapes.
## Panels now call `UiPanelStyle.apply(self)` at the end of `_ready()`, and:
##
##   * every PanelContainer becomes a card (outer / inner / pill by name),
##   * every Button gets a role (primary / ghost / pill) instead of "all purple",
##   * LineEdit, ProgressBar and touch target sizes are normalised,
##   * `watch()` re-applies on window resize so mobile gets finger-sized
##     buttons without each panel re-implementing it.
##
## It only writes node-level theme overrides, so it always wins over a
## panel-level `Theme` and never has to touch the scene files.

const UiTheme := preload("res://Scripts/meta/ui_theme.gd")

const TOUCH_MIN_HEIGHT := 48.0
const COMPACT_WIDTH := 900.0

## Button name fragments -> role.
const PRIMARY_HINTS := [
	"login", "signin", "register", "confirm", "submit", "save", "apply",
	"enter", "start", "buy", "purchase", "upgrade", "allocat", "reset_talent",
]
const GHOST_HINTS := [
	"back", "close", "cancel", "forget", "link", "guest", "later", "skip",
	"return", "dismiss", "collapse", "toggle",
]


## style_panels=false keeps a panel’s own card colours (used by the growth
## panel, which colour-codes its sections on purpose) and only normalises
## buttons, inputs and touch sizes.
static func apply(root: Control, style_panels: bool = true) -> void:
	if root == null or not is_instance_valid(root):
		return
	var compact := _is_compact(root)
	_walk(root, compact, root, style_panels)


## Re-applies on resize (throttled by a flag so it is safe to call twice).
static func watch(root: Control) -> void:
	if root == null or not is_instance_valid(root):
		return
	if root.has_meta("ui_panel_style_watched"):
		return
	root.set_meta("ui_panel_style_watched", true)
	var viewport := root.get_viewport()
	if viewport == null:
		return
	viewport.size_changed.connect(func() -> void:
		if is_instance_valid(root):
			apply(root)
	)


static func is_compact(root: Control) -> bool:
	return _is_compact(root)


static func _is_compact(root: Control) -> bool:
	if root == null or not root.is_inside_tree():
		return false
	return root.get_viewport_rect().size.x < COMPACT_WIDTH


static func _walk(node: Node, compact: bool, root: Control, style_panels: bool) -> void:
	# `Panel` 也要管：SettingsOverlay 的 CenterPanel 就是裸 Panel，漏掉它会导致
	# 同一种卡片在一片面板里长两个样。
	if node is PanelContainer or node is Panel:
		if style_panels:
			_style_panel(node as Control, compact)
	elif node is Button:
		_style_button(node, compact)
	elif node is LineEdit:
		_style_line_edit(node)
	elif node is ProgressBar:
		_style_progress(node)
	for child in node.get_children():
		_walk(child, compact, root, style_panels)


# ---------------------------------------------------------------- cards

static func _style_panel(panel: Control, compact: bool) -> void:
	# A PanelContainer wrapping a single LineEdit is a field shell: the input
	# already draws its own rounded border, so painting a card here produces the
	# "form inside a form" double frame.
	if _is_input_shell(panel):
		panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		return
	var key := String(panel.name).to_lower()
	if key.contains("badge") or key.contains("chip") or key.contains("tag") or key.contains("dot"):
		panel.add_theme_stylebox_override("panel", _pill())
		return
	var is_outer := key.contains("card") or key.contains("panel") or key.contains("banner") or key.contains("strip")
	if is_outer:
		panel.add_theme_stylebox_override("panel", UiTheme.modern_glass_card(20 if not compact else 16, 0.86))
	else:
		panel.add_theme_stylebox_override("panel", UiTheme.modern_glass_card(14, 0.66))


static func _is_input_shell(panel: Control) -> bool:
	var children := panel.get_children()
	if children.size() != 1:
		return false
	var only := children[0]
	return only is LineEdit or only is TextEdit


static func _pill() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.19, 0.15, 0.31, 0.75)
	style.border_color = Color(0.73, 0.58, 0.94, 0.28)
	style.set_border_width_all(1)
	style.set_corner_radius_all(999)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style


# ---------------------------------------------------------------- buttons

static func _style_button(button: Button, compact: bool) -> void:
	var role := _button_role(String(button.name).to_lower())
	var parent_name := String(button.get_parent().name).to_lower() if button.get_parent() != null else ""
	if parent_name.contains("link") or parent_name.contains("bottom") or parent_name.contains("footer"):
		role = "ghost"
	match role:
		"primary":
			button.add_theme_stylebox_override("normal", UiTheme.modern_primary_button_normal(14))
			button.add_theme_stylebox_override("hover", UiTheme.modern_primary_button_hover(14))
			button.add_theme_stylebox_override("pressed", UiTheme.modern_primary_button_pressed(14))
			button.add_theme_color_override("font_color", UiTheme.Colors.TEXT_LIGHT)
		"pill":
			button.add_theme_stylebox_override("normal", _pill())
			button.add_theme_stylebox_override("hover", _pill_hover())
			button.add_theme_stylebox_override("pressed", _pill())
			button.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
		_:
			button.add_theme_stylebox_override("normal", _ghost(false))
			button.add_theme_stylebox_override("hover", _ghost(true))
			button.add_theme_stylebox_override("pressed", _ghost(false))
			button.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)

	# Finger-sized targets on small screens, never smaller than the design one.
	var minimum := TOUCH_MIN_HEIGHT if compact else 40.0
	if button.custom_minimum_size.y < minimum:
		button.custom_minimum_size.y = minimum

	# 带 icon 且文字只是 fallback（“关闭”/“完成”）的按钮，统一成 44x44，
	# 否则各面板关闭键 40 / 44 / 52 混着来，一排看下来就是没对齐。
	var label := String(button.text).strip_edges()
	if button.icon != null and label.length() <= 3:
		var side: float = TOUCH_MIN_HEIGHT if compact else 44.0
		button.custom_minimum_size = Vector2(side, side)


static func _button_role(name_lower: String) -> String:
	for hint in GHOST_HINTS:
		if name_lower.contains(hint):
			return "ghost"
	for hint in PRIMARY_HINTS:
		if name_lower.contains(hint):
			return "primary"
	if name_lower.contains("tab"):
		return "ghost"
	return "pill"


static func _ghost(hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.24, 0.19, 0.38, 0.9) if hovered else Color(0.16, 0.13, 0.26, 0.7)
	style.border_color = Color(0.73, 0.58, 0.94, 0.45 if hovered else 0.2)
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 11.0
	style.content_margin_bottom = 11.0
	return style


static func _pill_hover() -> StyleBoxFlat:
	var style := _pill()
	style.bg_color = Color(0.27, 0.21, 0.42, 0.9)
	style.border_color = Color(0.98, 0.58, 0.74, 0.45)
	return style


# ---------------------------------------------------------------- inputs

static func _style_line_edit(input: LineEdit) -> void:
	input.add_theme_stylebox_override("normal", UiTheme.modern_line_edit_normal(14))
	input.add_theme_stylebox_override("focus", UiTheme.modern_line_edit_focus(14))
	input.add_theme_stylebox_override("read_only", UiTheme.modern_line_edit_normal(14))
	input.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
	input.add_theme_color_override("caret_color", UiTheme.Colors.ACCENT_PINK)
	input.add_theme_color_override("placeholder_font_color", UiTheme.Colors.TEXT_MUTED)
	input.custom_minimum_size.y = maxf(input.custom_minimum_size.y, TOUCH_MIN_HEIGHT)


static func _style_progress(bar: ProgressBar) -> void:
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.10, 0.08, 0.18, 0.9)
	background.set_corner_radius_all(8)
	bar.add_theme_stylebox_override("background", background)
	var fill := StyleBoxFlat.new()
	fill.bg_color = UiTheme.Colors.ACCENT_CYAN
	fill.set_corner_radius_all(8)
	fill.shadow_color = Color(
		UiTheme.Colors.ACCENT_CYAN.r, UiTheme.Colors.ACCENT_CYAN.g, UiTheme.Colors.ACCENT_CYAN.b, 0.4)
	fill.shadow_size = 8
	bar.add_theme_stylebox_override("fill", fill)
