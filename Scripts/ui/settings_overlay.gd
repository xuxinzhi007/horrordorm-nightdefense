extends Control

const UiTheme := preload("res://Scripts/meta/ui_theme.gd")
const UiPanelStyle := preload("res://Scripts/meta/ui_panel_style.gd")

@onready var dim_rect: ColorRect = $DimRect
@onready var center_panel: Panel = $DimRect/CenterPanel
@onready var title_label: Label = $DimRect/CenterPanel/Margin/VBox/TitleLabel
@onready var volume_slider: HSlider = $DimRect/CenterPanel/Margin/VBox/MasterRow/HSlider
@onready var volume_value: Label = $DimRect/CenterPanel/Margin/VBox/MasterRow/VolumeValue
@onready var hint_label: Label = $DimRect/CenterPanel/Margin/VBox/HintLabel
@onready var close_btn: Button = $DimRect/CenterPanel/Margin/VBox/CloseBtn


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	dim_rect.gui_input.connect(_on_dim_gui_input)
	volume_slider.value_changed.connect(_on_volume_changed)
	close_btn.pressed.connect(close_panel)
	get_tree().root.size_changed.connect(_layout_panel)
	_apply_theme()
	_refresh_volume()
	_layout_panel()
	UiPanelStyle.apply(self)
	UiPanelStyle.watch(self)


func open_panel() -> void:
	_refresh_volume()
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	UiTheme.pop_open(center_panel, 0.2)


func close_panel() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	GameAudio.ui_click()


func _on_dim_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		close_panel()
	elif event is InputEventScreenTouch and event.pressed:
		close_panel()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close_panel()
		get_viewport().set_input_as_handled()


func _on_volume_changed(value: float) -> void:
	GameAudio.set_master_volume_percent(value)
	volume_value.text = "%d%%" % int(round(value))


func _refresh_volume() -> void:
	var value := GameAudio.get_master_volume_percent()
	volume_slider.value = value
	volume_value.text = "%d%%" % int(round(value))


func _layout_panel() -> void:
	if not is_instance_valid(center_panel):
		return
	var viewport_size := get_viewport_rect().size
	var panel_width := clampf(viewport_size.x * 0.86, 320.0, 600.0)
	var panel_height := clampf(viewport_size.y * 0.54, 280.0, 420.0)
	center_panel.offset_left = -panel_width * 0.5
	center_panel.offset_top = -panel_height * 0.5
	center_panel.offset_right = panel_width * 0.5
	center_panel.offset_bottom = panel_height * 0.5


func _apply_theme() -> void:
	center_panel.add_theme_stylebox_override("panel", UiTheme.defeat_modal_card(14))
	title_label.add_theme_color_override("font_color", Color8(244, 240, 232, 255))
	title_label.add_theme_font_size_override("font_size", 24)
	hint_label.add_theme_color_override("font_color", Color8(170, 179, 186, 255))
	volume_value.add_theme_color_override("font_color", Color8(126, 185, 166, 255))
	close_btn.add_theme_stylebox_override("normal", UiTheme.defeat_primary_button(8))
	close_btn.add_theme_stylebox_override("hover", UiTheme.defeat_primary_button(8))
	close_btn.add_theme_color_override("font_color", Color8(244, 248, 246, 255))
	volume_slider.add_theme_stylebox_override("slider", UiTheme.modern_slider_track())
	volume_slider.add_theme_stylebox_override("grabber_area", UiTheme.modern_slider_grabber_area())
	volume_slider.add_theme_stylebox_override("grabber_area_highlight", UiTheme.modern_slider_grabber_area_highlight())
