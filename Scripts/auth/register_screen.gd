extends Control

const AuthService = preload("res://Scripts/auth/auth_service.gd")
const UiTheme := preload("res://Scripts/meta/ui_theme.gd")
const UiPanelStyle := preload("res://Scripts/meta/ui_panel_style.gd")

@onready var main_card: PanelContainer = $MainCard
@onready var title_main: Label = $MainCard/CardContent/TitleArea/TitleMain
@onready var title_sub: Label = $MainCard/CardContent/TitleArea/TitleSub
@onready var username_input: LineEdit = $MainCard/CardContent/InputArea/UsernameWrapper/UsernameInput
@onready var email_input: LineEdit = $MainCard/CardContent/InputArea/EmailWrapper/EmailInput
@onready var password_input: LineEdit = $MainCard/CardContent/InputArea/PasswordWrapper/PasswordInput
@onready var confirm_input: LineEdit = $MainCard/CardContent/InputArea/ConfirmWrapper/ConfirmInput
@onready var register_btn: Button = $MainCard/CardContent/RegisterBtn
@onready var login_link_btn: Button = $MainCard/CardContent/BottomLinks/LoginLinkBtn
@onready var toast_panel: Panel = $ToastPanel
@onready var toast_label: Label = $ToastPanel/ToastLabel
@onready var auth_service: Node = $AuthService
@onready var bg_gradient: ColorRect = $BgGradient
@onready var username_wrapper: PanelContainer = $MainCard/CardContent/InputArea/UsernameWrapper
@onready var email_wrapper: PanelContainer = $MainCard/CardContent/InputArea/EmailWrapper
@onready var password_wrapper: PanelContainer = $MainCard/CardContent/InputArea/PasswordWrapper
@onready var confirm_wrapper: PanelContainer = $MainCard/CardContent/InputArea/ConfirmWrapper
@onready var card_content: VBoxContainer = $MainCard/CardContent
@onready var title_area: VBoxContainer = $MainCard/CardContent/TitleArea
@onready var input_area: VBoxContainer = $MainCard/CardContent/InputArea

var safe_area: MarginContainer
var main_scroller: ScrollContainer
var main_center: CenterContainer

var api_ready: bool = false
var is_processing_request: bool = false

var username_focused: bool = false
var email_focused: bool = false
var password_focused: bool = false
var confirm_focused: bool = false
var register_btn_hovered: bool = false


func _ready() -> void:
	_ensure_scroll_layout()
	_apply_form_spacing()
	_apply_theme()

	auth_service.register_success.connect(_on_register_success)
	auth_service.register_failed.connect(_on_register_failed)
	auth_service.config_fetched.connect(_on_config_fetched)
	auth_service.config_failed.connect(_on_config_failed)
	
	if AuthService.global_has_fetched_config:
		api_ready = true
		_set_processing_request(false)
		print("🔄 注册页面：使用已缓存的配置")
	else:
		_set_processing_request(true)
		_show_message("正在连接服务器...", false)

	register_btn.pressed.connect(_submit_register)
	login_link_btn.pressed.connect(_on_login_link_pressed)

	username_input.text_submitted.connect(_focus_email)
	email_input.text_submitted.connect(_focus_password)
	password_input.text_submitted.connect(_focus_confirm)
	confirm_input.text_submitted.connect(_on_confirm_submitted)
	
	username_input.focus_entered.connect(func(): _on_input_focus_enter(username_wrapper))
	username_input.focus_exited.connect(func(): _on_input_focus_exit(username_wrapper))
	email_input.focus_entered.connect(func(): _on_input_focus_enter(email_wrapper))
	email_input.focus_exited.connect(func(): _on_input_focus_exit(email_wrapper))
	password_input.focus_entered.connect(func(): _on_input_focus_enter(password_wrapper))
	password_input.focus_exited.connect(func(): _on_input_focus_exit(password_wrapper))
	confirm_input.focus_entered.connect(func(): _on_input_focus_enter(confirm_wrapper))
	confirm_input.focus_exited.connect(func(): _on_input_focus_exit(confirm_wrapper))
	
	register_btn.mouse_entered.connect(_on_register_btn_hover_enter)
	register_btn.mouse_exited.connect(_on_register_btn_hover_exit)
	
	get_tree().root.size_changed.connect(_on_window_resized)
	_on_window_resized()
	
	_play_intro_animation()
	SceneTransition.fade_in()

	# 统一面板视觉与移动端触摸尺寸（样式来源收敛到 UiPanelStyle）
	UiPanelStyle.apply(self)
	UiPanelStyle.watch(self)
	## _ready 早期 viewport 还没拿到真实尺寸（间距会按窄屏算成 10），
	## 等这一帧结束再算一次，宽屏才是 16。
	call_deferred("_apply_form_spacing")

## 表单间距：宽屏 16，窄屏压到 10。以前用 6 个空 Control 当间距节点，
## 现在由容器 separation 决定，少 6 个节点且间距只有一处定义。
func _apply_form_spacing() -> void:
	var compact: bool = get_viewport_rect().size.x < 900.0
	var sep: int = 10 if compact else 16
	if is_instance_valid(card_content):
		card_content.add_theme_constant_override("separation", sep)
	if is_instance_valid(input_area):
		input_area.add_theme_constant_override("separation", sep)

func _ensure_scroll_layout() -> void:
	if main_card.get_parent() is CenterContainer:
		main_center = main_card.get_parent() as CenterContainer
		main_scroller = main_center.get_parent() as ScrollContainer
		safe_area = main_scroller.get_parent() as MarginContainer
		return

	var original_index := main_card.get_index()
	remove_child(main_card)

	safe_area = MarginContainer.new()
	safe_area.name = "SafeArea"
	safe_area.set_anchors_preset(Control.PRESET_FULL_RECT)
	safe_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	safe_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(safe_area)
	move_child(safe_area, original_index)

	main_scroller = ScrollContainer.new()
	main_scroller.name = "MainScroller"
	main_scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_scroller.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_scroller.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_scroller.size_flags_vertical = Control.SIZE_EXPAND_FILL
	safe_area.add_child(main_scroller)

	main_center = CenterContainer.new()
	main_center.name = "MainCenter"
	main_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_scroller.add_child(main_center)

	main_center.add_child(main_card)
	main_card.set_anchors_preset(Control.PRESET_TOP_LEFT)
	main_card.position = Vector2.ZERO
	main_card.scale = Vector2.ONE
	main_card.clip_contents = false


func _on_input_focus_enter(wrapper: PanelContainer) -> void:
	wrapper.scale = Vector2.ONE


func _on_input_focus_exit(wrapper: PanelContainer) -> void:
	wrapper.scale = Vector2.ONE


func _on_register_btn_hover_enter() -> void:
	register_btn.scale = Vector2.ONE


func _on_register_btn_hover_exit() -> void:
	register_btn.scale = Vector2.ONE


func _play_intro_animation() -> void:
	main_card.modulate.a = 0.0
	main_card.position = Vector2.ZERO
	title_main.modulate.a = 0.0
	title_sub.modulate.a = 0.0
	username_wrapper.modulate.a = 0.0
	email_wrapper.modulate.a = 0.0
	password_wrapper.modulate.a = 0.0
	confirm_wrapper.modulate.a = 0.0
	register_btn.modulate.a = 0.0
	
	await get_tree().create_timer(0.2).timeout
	
	var tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(main_card, "modulate:a", 1.0, 0.5)
	
	await get_tree().create_timer(0.3).timeout
	
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(title_main, "modulate:a", 1.0, 0.4)
	
	await get_tree().create_timer(0.15).timeout
	
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(title_sub, "modulate:a", 1.0, 0.4)
	
	await get_tree().create_timer(0.15).timeout
	
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(username_wrapper, "modulate:a", 1.0, 0.4)
	
	await get_tree().create_timer(0.1).timeout
	
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(email_wrapper, "modulate:a", 1.0, 0.4)
	
	await get_tree().create_timer(0.1).timeout
	
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(password_wrapper, "modulate:a", 1.0, 0.4)
	
	await get_tree().create_timer(0.1).timeout
	
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(confirm_wrapper, "modulate:a", 1.0, 0.4)
	
	await get_tree().create_timer(0.1).timeout
	
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(register_btn, "modulate:a", 1.0, 0.4)

func _on_window_resized() -> void:
	var screen_size: Vector2 = get_viewport().get_visible_rect().size
	var pad_x: float = clampf(screen_size.x * 0.03, 14.0, 64.0)
	var pad_y: float = clampf(screen_size.y * 0.035, 24.0, 56.0)
	safe_area.offset_left = pad_x
	safe_area.offset_right = -pad_x
	safe_area.offset_top = pad_y
	safe_area.offset_bottom = -pad_y
	## 间距跟着窗口宽度走：_ready 时窗口尺寸未必已定，必须在这里再算一次。
	_apply_form_spacing()

	var available_height: float = maxf(360.0, screen_size.y - pad_y * 2.0)
	var card_width: float = clampf(screen_size.x * 0.62, 340.0, 840.0)
	if screen_size.x < 760.0:
		card_width = maxf(320.0, screen_size.x - pad_x * 2.0 - 8.0)
	var min_card_height: float = 500.0 if screen_size.y < 760.0 else 540.0
	var card_height: float = clampf(available_height * 0.64, min_card_height, 580.0)
	main_card.custom_minimum_size = Vector2(card_width, card_height)
	main_card.offset_left = 0.0
	main_card.offset_right = 0.0
	main_card.offset_top = 0.0
	main_card.offset_bottom = 0.0
	main_card.scale = Vector2.ONE
	main_center.custom_minimum_size = Vector2(maxf(320.0, card_width), available_height)
	main_scroller.scroll_horizontal = 0
	main_scroller.scroll_vertical = 0
	
	var font_scale: float = UiTheme.responsive_ui_font_scale(screen_size)
	var compact := screen_size.x < 760.0
	var title_size = int((32 if compact else 38) * font_scale)
	var sub_size = int((13 if compact else 15) * font_scale)
	var input_size = int((16 if compact else 17) * font_scale)
	var btn_size = int((20 if compact else 22) * font_scale)
	var input_height := 46.0 if compact else 50.0
	var button_height := 52.0 if compact else 56.0

	card_content.add_theme_constant_override("separation", 8 if compact else 10)
	title_area.add_theme_constant_override("separation", 2)
	input_area.add_theme_constant_override("separation", 8 if compact else 10)
	title_main.custom_minimum_size = Vector2(0, 48 if compact else 56)
	title_sub.custom_minimum_size = Vector2(0, 22)
	for wrapper in [username_wrapper, email_wrapper, password_wrapper, confirm_wrapper]:
		wrapper.custom_minimum_size = Vector2(0, input_height)
	register_btn.custom_minimum_size = Vector2(0, button_height)
	
	title_main.add_theme_font_size_override("font_size", title_size)
	title_sub.add_theme_font_size_override("font_size", sub_size)
	username_input.add_theme_font_size_override("font_size", input_size)
	email_input.add_theme_font_size_override("font_size", input_size)
	password_input.add_theme_font_size_override("font_size", input_size)
	confirm_input.add_theme_font_size_override("font_size", input_size)
	register_btn.add_theme_font_size_override("font_size", btn_size)
	login_link_btn.add_theme_font_size_override("font_size", int(18 * font_scale))
	toast_label.add_theme_font_size_override("font_size", int(20 * font_scale))


func _apply_theme() -> void:
	var theme_obj := Theme.new()

	theme_obj.set_stylebox("normal",   "LineEdit", UiTheme.modern_line_edit_normal(16))
	theme_obj.set_stylebox("read_only","LineEdit", UiTheme.modern_line_edit_normal(16))
	theme_obj.set_stylebox("focus",    "LineEdit", UiTheme.modern_line_edit_focus(16))
	theme_obj.set_stylebox("normal",   "Button",   UiTheme.modern_primary_button_normal(24))
	theme_obj.set_stylebox("hover",    "Button",   UiTheme.modern_primary_button_hover(24))
	theme_obj.set_stylebox("pressed",  "Button",   UiTheme.modern_primary_button_pressed(24))
	theme_obj.set_stylebox("panel",    "PanelContainer", UiTheme.modern_glass_card(30, 0.94))

	theme_obj.set_color("font_color",             "Button",  UiTheme.Colors.TEXT_LIGHT)
	theme_obj.set_color("font_color",             "Label",   UiTheme.Colors.TEXT_MAIN)
	theme_obj.set_color("font_color",             "LineEdit", UiTheme.Colors.TEXT_MAIN)
	theme_obj.set_color("caret_color",            "LineEdit", UiTheme.Colors.ACCENT_PINK)
	theme_obj.set_color("selection_color",        "LineEdit",
		Color(UiTheme.Colors.ACCENT_PINK.r, UiTheme.Colors.ACCENT_PINK.g, UiTheme.Colors.ACCENT_PINK.b, 0.35))
	theme_obj.set_color("placeholder_font_color", "LineEdit", UiTheme.Colors.TEXT_MUTED)

	title_main.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_sub.autowrap_mode  = TextServer.AUTOWRAP_WORD_SMART
	title_main.add_theme_font_size_override("font_size", 46)
	title_main.add_theme_color_override("font_color", UiTheme.Colors.ACCENT_PINK)
	title_sub.add_theme_font_size_override("font_size", 18)
	title_sub.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)

	var line_size := 20
	username_input.add_theme_font_size_override("font_size", line_size)
	email_input.add_theme_font_size_override("font_size", line_size)
	password_input.add_theme_font_size_override("font_size", line_size)
	confirm_input.add_theme_font_size_override("font_size", line_size)
	register_btn.add_theme_font_size_override("font_size", 24)
	login_link_btn.add_theme_font_size_override("font_size", 18)

	var flat_clear := StyleBoxEmpty.new()
	login_link_btn.flat = true
	login_link_btn.add_theme_stylebox_override("normal",  flat_clear)
	login_link_btn.add_theme_stylebox_override("hover",   flat_clear)
	login_link_btn.add_theme_stylebox_override("pressed", flat_clear)
	login_link_btn.add_theme_stylebox_override("focus",   flat_clear)
	login_link_btn.add_theme_color_override("font_color",         UiTheme.Colors.ACCENT_PINK)
	login_link_btn.add_theme_color_override("font_hover_color",   UiTheme.Colors.PRIMARY_LIGHT)
	login_link_btn.add_theme_color_override("font_pressed_color", UiTheme.Colors.PRIMARY_LIGHT)

	toast_label.add_theme_font_size_override("font_size", 20)

	var toast_bg := StyleBoxFlat.new()
	toast_bg.bg_color = Color(0.118, 0.082, 0.251, 0.96)
	toast_bg.border_color = UiTheme.Colors.PRIMARY
	toast_bg.set_border_width_all(1)
	toast_bg.corner_radius_top_left    = 22
	toast_bg.corner_radius_top_right   = 22
	toast_bg.corner_radius_bottom_left = 22
	toast_bg.corner_radius_bottom_right = 22
	toast_panel.add_theme_stylebox_override("panel", toast_bg)

	self.theme = theme_obj
	var card_style := UiTheme.modern_glass_card(30, 0.95)
	card_style.content_margin_left = 26
	card_style.content_margin_top = 20
	card_style.content_margin_right = 26
	card_style.content_margin_bottom = 20
	main_card.add_theme_stylebox_override("panel", card_style)

	var wrapper_panel := UiTheme.modern_line_edit_normal(16)
	username_wrapper.add_theme_stylebox_override("panel", wrapper_panel)
	email_wrapper.add_theme_stylebox_override("panel", wrapper_panel.duplicate())
	password_wrapper.add_theme_stylebox_override("panel", wrapper_panel.duplicate())
	confirm_wrapper.add_theme_stylebox_override("panel", wrapper_panel.duplicate())
	if has_node("BgColor"):
		($BgColor as ColorRect).color = UiTheme.Colors.BG_DEEP
	_set_gradient(UiTheme.Colors.BG_GRAD_A, UiTheme.Colors.BG_GRAD_B)


func _set_gradient(col_top: Color, col_bottom: Color) -> void:
	var shader_material := bg_gradient.material as ShaderMaterial
	if shader_material:
		shader_material.set_shader_parameter("color_top", col_top)
		shader_material.set_shader_parameter("color_bottom", col_bottom)


func _on_config_fetched(_url: String) -> void:
	api_ready = true
	_set_processing_request(false)
	_hide_message()
	_show_message("已连接到服务器！", false)
	await get_tree().create_timer(0.5).timeout
	_hide_message()


func _on_config_failed(_error: String) -> void:
	api_ready = true
	_set_processing_request(false)
	_show_message("无法连接到服务器，请检查后端是否启动", true)


func _show_message(message: String, is_error: bool = false) -> void:
	toast_label.text = message
	toast_label.modulate = Color.WHITE
	toast_label.remove_theme_color_override("font_color")
	if is_error:
		toast_label.add_theme_color_override("font_color", Color8(210, 55, 85))
	else:
		toast_label.add_theme_color_override("font_color", Color8(40, 145, 75))
	toast_panel.visible = true


func _hide_message() -> void:
	toast_panel.visible = false
	toast_label.remove_theme_color_override("font_color")


func _set_processing_request(processing: bool) -> void:
	is_processing_request = processing
	username_input.editable = not processing
	email_input.editable = not processing
	password_input.editable = not processing
	confirm_input.editable = not processing
	register_btn.disabled = processing
	login_link_btn.disabled = processing


func _focus_email(_new_text: String) -> void:
	email_input.grab_focus()


func _focus_password(_new_text: String) -> void:
	password_input.grab_focus()


func _focus_confirm(_new_text: String) -> void:
	confirm_input.grab_focus()


func _on_confirm_submitted(_new_text: String) -> void:
	_submit_register()


func _on_login_link_pressed() -> void:
	if is_processing_request:
		return
	SceneTransition.transition_to("res://Scenes/screens/LoginScreen.tscn")


func _submit_register() -> void:
	if not api_ready:
		_show_message("正在连接服务器，请稍候...", true)
		return

	var username := username_input.text.strip_edges()
	var email := email_input.text.strip_edges()
	var password := password_input.text.strip_edges()
	var confirm := confirm_input.text.strip_edges()

	if username.is_empty() or email.is_empty() or password.is_empty() or confirm.is_empty():
		_show_message("请填写用户名、邮箱和密码", true)
		return

	if not email.contains("@"):
		_show_message("请输入有效的邮箱地址", true)
		return

	if password != confirm:
		_show_message("两次输入的密码不一致", true)
		return

	_hide_message()
	_set_processing_request(true)
	auth_service.register(username, password, email)


func _on_register_success(_user_data: Dictionary) -> void:
	_set_processing_request(false)
	GameAudio.ui_confirm()
	_show_message("注册成功！请返回登录", false)
	await get_tree().create_timer(1.2).timeout
	SceneTransition.transition_to("res://Scenes/screens/LoginScreen.tscn")


func _on_register_failed(error: String) -> void:
	_set_processing_request(false)
	_show_message(error, true)
