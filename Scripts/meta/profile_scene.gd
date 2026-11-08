extends Control

const UiTheme := preload("res://Scripts/meta/ui_theme.gd")
const _ICON_BACK_PATH := "res://Assets/ui/icons/topbar_back.svg"
const _ICON_EXIT_PATH := "res://Assets/ui/icons/topbar_exit.svg"
const _ICON_EDIT_PATH := "res://Assets/ui/icons/profile_edit.svg"
const _ICON_SECURITY_PATH := "res://Assets/ui/icons/profile_security.svg"

@onready var main_container: VBoxContainer = $MainContainer
@onready var back_btn: Button = $MainContainer/HeaderBar/HeaderContent/BackBtn
@onready var title_label: Label = $MainContainer/HeaderBar/HeaderContent/TitleBlock/TitleLabel
@onready var title_hint: Label = $MainContainer/HeaderBar/HeaderContent/TitleBlock/TitleHint
@onready var header_status: Label = $MainContainer/HeaderBar/HeaderContent/HeaderStatus
@onready var body_shell: BoxContainer = $MainContainer/BodyShell
@onready var identity_card: PanelContainer = $MainContainer/BodyShell/IdentityCard
@onready var detail_column: VBoxContainer = $MainContainer/BodyShell/DetailColumn
@onready var avatar_circle: Panel = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/IdentityTop/AvatarStack/AvatarCircle
@onready var avatar_initial: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/IdentityTop/AvatarStack/AvatarCircle/AvatarInitial
@onready var vip_badge: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/IdentityTop/AvatarStack/VIPBadge
@onready var player_name: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/IdentityTop/IdentityMeta/PlayerName
@onready var player_uid: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/IdentityTop/IdentityMeta/PlayerUID
@onready var profile_tagline: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/IdentityTop/IdentityMeta/ProfileTagline
@onready var email_value: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/ContactCard/ContactMargin/ContactContent/EmailValue
@onready var join_value: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/ContactCard/ContactMargin/ContactContent/JoinValue
@onready var coins_value: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats/CoinsCard/CoinsBox/CoinsValue
@onready var signin_value: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats/SignInCard/SignInBox/SignInValue
@onready var friends_value: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats/FriendsCard/FriendsBox/FriendsValue
@onready var vip_state_value: Label = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats/VipStateCard/VipStateBox/VipStateValue
@onready var level_badge: Label = $MainContainer/BodyShell/DetailColumn/GrowthCard/GrowthMargin/GrowthContent/GrowthHeader/LevelBadge
@onready var level_progress: ProgressBar = $MainContainer/BodyShell/DetailColumn/GrowthCard/GrowthMargin/GrowthContent/LevelProgress
@onready var exp_value: Label = $MainContainer/BodyShell/DetailColumn/GrowthCard/GrowthMargin/GrowthContent/GrowthMeta/ExpCard/ExpBox/ExpValue
@onready var next_level_value: Label = $MainContainer/BodyShell/DetailColumn/GrowthCard/GrowthMargin/GrowthContent/GrowthMeta/NextLevelCard/NextLevelBox/NextLevelValue
@onready var tab_profile: Button = $MainContainer/BodyShell/DetailColumn/TabSection/TabSectionMargin/TabSectionContent/TabButtons/TabProfile
@onready var tab_achievements: Button = $MainContainer/BodyShell/DetailColumn/TabSection/TabSectionMargin/TabSectionContent/TabButtons/TabAchievements
@onready var tab_collections: Button = $MainContainer/BodyShell/DetailColumn/TabSection/TabSectionMargin/TabSectionContent/TabButtons/TabCollections
@onready var tab_settings: Button = $MainContainer/BodyShell/DetailColumn/TabSection/TabSectionMargin/TabSectionContent/TabButtons/TabSettings
@onready var tab_content_container: VBoxContainer = $MainContainer/BodyShell/DetailColumn/TabSection/TabSectionMargin/TabSectionContent/TabContent/TabContentScroll/TabContentContainer
@onready var edit_profile_btn: Button = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/ActionButtons/EditProfileBtn
@onready var security_btn: Button = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/ActionButtons/SecurityBtn
@onready var back_hall_btn: Button = $MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/ActionButtons/BackHallBtn
@onready var footer_label: Label = $MainContainer/FooterLabel
@onready var bg_gradient: ColorRect = $BgGradient

var _current_tab: String = "profile"
var _player_data: Dictionary = {}
var _gradient_phase: float = 0.0
var _avatar_texture_rect: TextureRect
var _avatar_request: HTTPRequest
var _avatar_request_serial: int = 0
var _main_margin: MarginContainer
var _tab_content_scroll: ScrollContainer
var _uid_toast_tween: Tween

func _ready() -> void:
	_ensure_viewport_scroller()
	_setup_avatar_texture_node()
	_apply_theme()
	_setup_buttons()
	_setup_tabs()
	_load_player_data()
	_select_tab("profile")
	_setup_interactions()
	get_tree().root.size_changed.connect(_on_window_resized)
	_on_window_resized()
	_play_intro_animation()
	SceneTransition.fade_in()

## A ScrollContainer owns its child's rect, so offsets on MainContainer are
## ignored. Wrapping it in a MarginContainer is what actually gives the layout
## a gutter on every window size.
func _ensure_viewport_scroller() -> void:
	if main_container.get_parent() is MarginContainer:
		return
	var original_index := main_container.get_index()
	remove_child(main_container)

	var scroller := ScrollContainer.new()
	scroller.name = "MainScroller"
	scroller.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroller.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroller.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroller.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(scroller)
	move_child(scroller, original_index)

	var margin := MarginContainer.new()
	margin.name = "MainMargin"
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroller.add_child(margin)

	margin.add_child(main_container)
	main_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_main_margin = margin


func _process(delta: float) -> void:
	_gradient_phase = wrapf(_gradient_phase + delta * 0.06, 0.0, 1.0)
	var top := UiTheme.Colors.BG_GRAD_A.lerp(UiTheme.Colors.PRIMARY_DARK, _gradient_phase)
	var bottom := UiTheme.Colors.BG_GRAD_B.lerp(Color(0.03, 0.06, 0.12, 1.0), _gradient_phase)
	_set_gradient(top, bottom)

func _set_gradient(col_top: Color, col_bottom: Color) -> void:
	var shader_material := bg_gradient.material as ShaderMaterial
	if shader_material:
		shader_material.set_shader_parameter("color_top", col_top)
		shader_material.set_shader_parameter("color_bottom", col_bottom)

func _load_player_data() -> void:
	var user_dict := UserStorage.get_current_user()
	_player_data = _normalize_player_data(user_dict)
	_update_ui()

func _normalize_player_data(user_dict: Dictionary) -> Dictionary:
	var username := _first_non_empty(user_dict, ["username", "nickname", "feishu_name", "wechat_nickname"], "\u840c\u661f\u65c5\u4eba")
	var user_id := _first_non_empty(user_dict, ["moe_no", "display_user_id", "id"], "10001")
	var signature := _first_non_empty(user_dict, ["signature"], "\u8fd8\u6ca1\u6709\u8bbe\u7f6e\u4e2a\u6027\u7b7e\u540d\uff0c\u5148\u53bb\u5927\u5385\u5f00\u542f\u4eca\u5929\u7684\u5192\u9669\u5427\u3002")
	var email := _first_non_empty(user_dict, ["email", "feishu_email"], "\u672a\u7ed1\u5b9a")
	var avatar_url := _extract_avatar_url(user_dict)
	var vip_level := _resolve_vip_level(user_dict)
	var level := _first_int(user_dict, ["level", "current_level"], 1)
	var exp_total := _first_int(user_dict, ["experience", "exp", "total_exp"], 0)
	var next_level_exp := _first_int(user_dict, ["next_level_exp"], 100)
	var coins := _resolve_currency(user_dict)
	var signin_days := _first_int(user_dict, ["signin_days", "checkin_days", "continuous_checkin_days"], -1)
	var friends_count := _first_int(user_dict, ["friends_count", "following_count", "follower_count"], 0)
	var created_at := _first_non_empty(user_dict, ["created_at", "CreatedAt", "reg_time"], "")
	var vip_state := "\u6807\u51c6"
	if user_dict.get("is_vip", false) or vip_level > 0:
		vip_state = "\u5df2\u5f00\u901a"
	if next_level_exp <= 0:
		next_level_exp = 100
	var exp_current := exp_total
	if next_level_exp > 0:
		exp_current = posmod(exp_total, next_level_exp)
	return {
		"username": username,
		"user_id": user_id,
		"signature": signature,
		"email": email,
		"avatar_url": avatar_url,
		"vip_level": vip_level,
		"vip_state": vip_state,
		"level": maxi(1, level),
		"exp_total": maxi(0, exp_total),
		"exp_current": maxi(0, exp_current),
		"next_level_exp": maxi(1, next_level_exp),
		"coins": coins,
		"signin_days": signin_days,
		"friends_count": maxi(0, friends_count),
		"created_at": _format_datetime_text(created_at),
		"raw_user": user_dict.duplicate(true)
	}

func _update_ui() -> void:
	player_name.text = str(_player_data.get("username", "\u840c\u661f\u65c5\u4eba"))
	player_uid.text = "\u8d26\u53f7 #%s" % str(_player_data.get("user_id", "10001"))
	profile_tagline.text = str(_player_data.get("signature", ""))
	email_value.text = str(_player_data.get("email", "\u672a\u7ed1\u5b9a"))
	join_value.text = str(_player_data.get("created_at", "\u5f85\u540c\u6b65"))
	coins_value.text = _format_number(int(_player_data.get("coins", 0)))
	var signin_days := int(_player_data.get("signin_days", -1))
	signin_value.text = "\u672a\u540c\u6b65" if signin_days < 0 else ("%d \u5929" % signin_days)
	friends_value.text = "%d" % int(_player_data.get("friends_count", 0))
	vip_state_value.text = str(_player_data.get("vip_state", "\u6807\u51c6"))
	level_badge.text = "Lv.%d" % int(_player_data.get("level", 1))
	exp_value.text = _format_number(int(_player_data.get("exp_total", 0)))
	next_level_value.text = _format_number(int(_player_data.get("next_level_exp", 100)))
	var exp_current := float(_player_data.get("exp_current", 0))
	var exp_limit := maxf(1.0, float(_player_data.get("next_level_exp", 100)))
	level_progress.max_value = exp_limit
	level_progress.value = clampf(exp_current, 0.0, exp_limit)
	avatar_initial.text = _build_avatar_initial(str(_player_data.get("username", "")))
	_refresh_avatar_display()
	var vip_level := int(_player_data.get("vip_level", 0))
	vip_badge.visible = vip_level > 0
	if vip_level > 0:
		vip_badge.text = "VIP %d" % vip_level
	header_status.text = "\u5728\u7ebf" if UserStorage.is_logged_in() else "\u79bb\u7ebf"

func _setup_buttons() -> void:
	back_btn.pressed.connect(_go_back_to_hall)
	back_hall_btn.pressed.connect(_go_back_to_hall)
	edit_profile_btn.pressed.connect(_on_edit_profile)
	security_btn.pressed.connect(_on_security)
	_apply_button_icon(back_btn, _ICON_BACK_PATH, "", true)
	_apply_button_icon(back_hall_btn, _ICON_EXIT_PATH, "返回大厅")
	_apply_button_icon(edit_profile_btn, _ICON_EDIT_PATH, "编辑资料")
	_apply_button_icon(security_btn, _ICON_SECURITY_PATH, "账号安全")
	for btn in [back_btn, edit_profile_btn, security_btn, back_hall_btn]:
		btn.mouse_entered.connect(func() -> void: _on_button_hover_enter(btn))
		btn.mouse_exited.connect(func() -> void: _on_button_hover_exit(btn))


func _apply_button_icon(btn: Button, path: String, fallback_text: String, icon_only: bool = false) -> void:
	if not is_instance_valid(btn):
		return
	btn.text = "" if icon_only else fallback_text
	if ResourceLoader.exists(path):
		var tex: Texture2D = load(path) as Texture2D
		if tex != null:
			btn.icon = tex

func _setup_tabs() -> void:
	tab_profile.pressed.connect(_select_tab.bind("profile"))
	tab_achievements.pressed.connect(_select_tab.bind("achievements"))
	tab_collections.pressed.connect(_select_tab.bind("collections"))
	tab_settings.pressed.connect(_select_tab.bind("settings"))

func _select_tab(tab_name: String) -> void:
	_current_tab = tab_name
	_reset_tab_button_styles()
	match tab_name:
		"profile":
			_mark_active_tab(tab_profile)
			_show_profile_content()
		"achievements":
			_mark_active_tab(tab_achievements)
			_show_growth_content()
		"collections":
			_mark_active_tab(tab_collections)
			_show_collection_content()
		"settings":
			_mark_active_tab(tab_settings)
			_show_settings_content()
	_animate_tab_change()


## New content drops in instead of popping; the scroll position also resets so
## switching tabs never lands mid-list.
func _animate_tab_change() -> void:
	if is_instance_valid(_tab_content_scroll):
		_tab_content_scroll.scroll_vertical = 0
	var target: Control = tab_content_container
	if not is_instance_valid(target):
		return
	target.modulate.a = 0.0
	target.position.y = 8.0
	var tween := create_tween().set_parallel(true).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(target, "modulate:a", 1.0, 0.18)
	tween.tween_property(target, "position:y", 0.0, 0.22)


func _reset_tab_button_styles() -> void:
	for btn in [tab_profile, tab_achievements, tab_collections, tab_settings]:
		btn.add_theme_stylebox_override("normal", UiTheme.modern_glass_card(12, 0.55))
		btn.add_theme_stylebox_override("hover", UiTheme.modern_glass_card(12, 0.78))
		btn.add_theme_stylebox_override("pressed", UiTheme.modern_glass_card(12, 0.82))
		btn.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)


func _mark_active_tab(btn: Button) -> void:
	var active_style := UiTheme.modern_primary_button_normal(12)
	active_style.border_width_bottom = 2
	active_style.border_color = Color(
		UiTheme.Colors.ACCENT_CYAN.r, UiTheme.Colors.ACCENT_CYAN.g, UiTheme.Colors.ACCENT_CYAN.b, 0.85)
	btn.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
	btn.add_theme_stylebox_override("normal", active_style)
	btn.add_theme_stylebox_override("hover", UiTheme.modern_primary_button_hover(12))
	btn.add_theme_stylebox_override("pressed", UiTheme.modern_primary_button_pressed(12))


func _clear_tab_content() -> void:
	for child in tab_content_container.get_children():
		child.queue_free()

func _show_profile_content() -> void:
	_clear_tab_content()
	_add_info_row("\u5c55\u793a\u6635\u79f0", str(_player_data.get("username", "-")))
	_add_info_row("\u8d26\u53f7\u7f16\u53f7", str(_player_data.get("user_id", "-")))
	_add_info_row("\u90ae\u7bb1", str(_player_data.get("email", "\u672a\u7ed1\u5b9a")))
	_add_info_row("\u4e2a\u6027\u7b7e\u540d", str(_player_data.get("signature", "\u672a\u8bbe\u7f6e")))
	_add_info_row("\u6ce8\u518c\u65f6\u95f4", str(_player_data.get("created_at", "\u5f85\u540c\u6b65")))

func _show_growth_content() -> void:
	_clear_tab_content()
	_add_info_row("\u5f53\u524d\u7b49\u7ea7", "Lv.%d" % int(_player_data.get("level", 1)))
	_add_info_row("\u7d2f\u8ba1\u7ecf\u9a8c", _format_number(int(_player_data.get("exp_total", 0))))
	_add_info_row("\u5347\u7ea7\u9608\u503c", _format_number(int(_player_data.get("next_level_exp", 100))))
	var signin_days := int(_player_data.get("signin_days", -1))
	_add_info_row("\u7b7e\u5230\u8fdb\u5ea6", "\u672a\u540c\u6b65" if signin_days < 0 else ("%d \u5929" % signin_days))
	_add_info_row("\u4f1a\u5458\u72b6\u6001", str(_player_data.get("vip_state", "\u6807\u51c6")))

func _show_collection_content() -> void:
	_clear_tab_content()
	_add_state_card("\u6536\u85cf\u6a21\u5757", "\u5f53\u524d\u7248\u672c\u5148\u4fdd\u7559\u5165\u53e3\uff0c\u540e\u7eed\u9002\u5408\u63a5\u5165\u89d2\u8272\u5916\u89c2\u3001\u5934\u50cf\u6846\u548c\u5192\u9669\u56fe\u9274\u3002")
	_add_state_card("\u8d44\u6e90\u51c6\u5907", "\u5982\u679c\u540e\u7aef\u540e\u7eed\u63d0\u4f9b user collection / inventory \u8be6\u60c5\uff0c\u8fd9\u91cc\u53ef\u4ee5\u76f4\u63a5\u6269\u5c55\u4e3a\u5217\u8868\u89c6\u56fe\u3002")

func _show_settings_content() -> void:
	_clear_tab_content()
	_add_state_card("\u8d26\u53f7\u5b89\u5168", "\u5f53\u524d\u652f\u6301\u8fd4\u56de\u5927\u5385\u548c\u8fdb\u5165\u8d26\u53f7\u5b89\u5168\u5165\u53e3\uff0c\u540e\u7eed\u53ef\u63a5\u5bc6\u7801\u4fee\u6539\u3001\u7ed1\u5b9a\u90ae\u7bb1\u548c\u4f1a\u8bdd\u7ba1\u7406\u3002")
	_add_state_card("\u6570\u636e\u6765\u6e90", "\u672c\u9875\u4f18\u5148\u8bfb\u53d6\u767b\u5f55\u8fd4\u56de\u7684\u7528\u6237\u6570\u636e\uff0c\u5e76\u5bf9\u5e38\u89c1\u5b57\u6bb5\u522b\u540d\u505a\u4e86\u7edf\u4e00\u6620\u5c04\u3002")

func _add_info_row(title: String, value: String) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiTheme.modern_glass_card(18, 0.76))
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 14)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var title_label_local := Label.new()
	title_label_local.text = title
	title_label_local.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label_local.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
	var value_label := Label.new()
	value_label.text = value
	value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(title_label_local)
	row.add_child(value_label)
	margin.add_child(row)
	card.add_child(margin)
	tab_content_container.add_child(card)

func _add_state_card(title: String, body: String) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiTheme.modern_glass_card(18, 0.76))
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	var title_label_local := Label.new()
	title_label_local.text = title
	title_label_local.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
	var body_label := Label.new()
	body_label.text = body
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
	box.add_child(title_label_local)
	box.add_child(body_label)
	margin.add_child(box)
	card.add_child(margin)
	tab_content_container.add_child(card)

## Colours only. Every panel and button style comes from ProfileScene.tscn now,
## so the design lives in one place instead of two competing ones.
func _apply_theme() -> void:
	var theme_obj := Theme.new()
	theme_obj.set_color("font_color", "Button", UiTheme.Colors.TEXT_MAIN)
	theme_obj.set_color("font_color", "Label", UiTheme.Colors.TEXT_MAIN)
	self.theme = theme_obj
	title_label.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
	title_hint.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
	header_status.add_theme_color_override("font_color", UiTheme.Colors.ACCENT_CYAN)
	footer_label.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
	profile_tagline.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
	player_uid.add_theme_color_override("font_color", UiTheme.Colors.ACCENT_CYAN)
	var progress_bg := StyleBoxFlat.new()
	progress_bg.bg_color = Color(0.10, 0.08, 0.18, 0.9)
	progress_bg.set_corner_radius_all(8)
	level_progress.add_theme_stylebox_override("background", progress_bg)
	var progress_fill := StyleBoxFlat.new()
	progress_fill.bg_color = UiTheme.Colors.ACCENT_CYAN
	progress_fill.set_corner_radius_all(8)
	progress_fill.shadow_color = Color(
		UiTheme.Colors.ACCENT_CYAN.r, UiTheme.Colors.ACCENT_CYAN.g, UiTheme.Colors.ACCENT_CYAN.b, 0.45)
	progress_fill.shadow_size = 8
	level_progress.add_theme_stylebox_override("fill", progress_fill)


func _on_window_resized() -> void:
	var screen_size := get_viewport().get_visible_rect().size
	var margins := UiTheme.responsive_main_column_margins(screen_size)
	# responsive_main_column_margins can collapse to zero on a 1280-wide window,
	# which would let the cards touch the screen edge. Enforce a real gutter.
	var side := maxf(26.0, absf(float(margins["left"])))
	var pad_y := maxf(18.0, absf(float(margins["top"])))
	if is_instance_valid(_main_margin):
		_main_margin.add_theme_constant_override("margin_left", int(side))
		_main_margin.add_theme_constant_override("margin_right", int(side))
		_main_margin.add_theme_constant_override("margin_top", int(pad_y))
		_main_margin.add_theme_constant_override("margin_bottom", int(pad_y))
	main_container.offset_left = 0.0
	main_container.offset_top = 0.0
	main_container.offset_right = 0.0
	main_container.offset_bottom = 0.0
	main_container.custom_minimum_size = Vector2(320.0, 0.0)

	var s := UiTheme.responsive_ui_font_scale(screen_size)
	title_label.add_theme_font_size_override("font_size", int(28 * s))
	player_name.add_theme_font_size_override("font_size", int(26 * s))
	player_uid.add_theme_font_size_override("font_size", int(13 * s))
	profile_tagline.add_theme_font_size_override("font_size", int(13 * s))
	level_badge.add_theme_font_size_override("font_size", int(26 * s))
	exp_value.add_theme_font_size_override("font_size", int(22 * s))
	next_level_value.add_theme_font_size_override("font_size", int(22 * s))
	for value_label in [coins_value, signin_value, friends_value, vip_state_value]:
		value_label.add_theme_font_size_override("font_size", int(22 * s))
	for tab in [tab_profile, tab_achievements, tab_collections, tab_settings]:
		tab.add_theme_font_size_override("font_size", int(15 * s))

	var compact_layout := screen_size.x < 1080.0
	body_shell.vertical = compact_layout
	body_shell.add_theme_constant_override("separation", 14 if compact_layout else 18)
	if compact_layout:
		identity_card.custom_minimum_size = Vector2(0, 0)
		identity_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		identity_card.custom_minimum_size = Vector2(384, 0)
		identity_card.size_flags_horizontal = Control.SIZE_FILL
	detail_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_container.add_theme_constant_override("separation", 14 if compact_layout else 16)


func _setup_avatar_texture_node() -> void:
	if is_instance_valid(_avatar_texture_rect):
		return
	avatar_circle.clip_contents = true
	_avatar_texture_rect = TextureRect.new()
	_avatar_texture_rect.name = "AvatarTexture"
	_avatar_texture_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_avatar_texture_rect.offset_left = 2
	_avatar_texture_rect.offset_top = 2
	_avatar_texture_rect.offset_right = -2
	_avatar_texture_rect.offset_bottom = -2
	_avatar_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_avatar_texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_avatar_texture_rect.visible = false
	avatar_circle.add_child(_avatar_texture_rect)
	avatar_circle.move_child(_avatar_texture_rect, 0)

func _extract_avatar_url(user_dict: Dictionary) -> String:
	for key in ["avatar", "avatar_url", "head_img", "headimg", "portrait"]:
		var raw := str(user_dict.get(key, "")).strip_edges()
		if not raw.is_empty():
			return raw
	return ""

func _refresh_avatar_display() -> void:
	var raw_url := str(_player_data.get("avatar_url", "")).strip_edges()
	if raw_url.is_empty():
		_show_default_avatar()
		return
	var final_url := _resolve_avatar_url(raw_url)
	if final_url.is_empty():
		_show_default_avatar()
		return
	_request_avatar(final_url)

func _show_default_avatar() -> void:
	## 没有云端头像时显示当前职业立绘（取上半身做圆形头像），而不是干巴巴的首字母
	var tex: Texture2D = load(CharacterBuild.class_portrait_path())
	if tex != null and is_instance_valid(_avatar_texture_rect):
		var at := AtlasTexture.new()
		at.atlas = tex
		## 立绘是竖版（约 480x768），圆形头像取上部接近方形的区域（头部+肩）
		var side: float = minf(tex.get_width(), tex.get_height() * 0.62)
		at.region = Rect2(tex.get_width() * 0.5 - side * 0.5, 0, side, side)
		avatar_initial.visible = false
		_avatar_texture_rect.texture = at
		_avatar_texture_rect.visible = true
		return
	avatar_initial.visible = true
	if is_instance_valid(_avatar_texture_rect):
		_avatar_texture_rect.visible = false
		_avatar_texture_rect.texture = null

func _resolve_avatar_url(raw_url: String) -> String:
	var trimmed := raw_url.strip_edges()
	if trimmed.is_empty():
		return ""
	if trimmed.begins_with("http://") or trimmed.begins_with("https://"):
		return trimmed
	var api_base := UserStorage.get_api_base_url()
	if api_base.is_empty():
		return ""
	var origin := api_base
	if origin.ends_with("/api"):
		origin = origin.substr(0, origin.length() - 4)
	while origin.ends_with("/"):
		origin = origin.substr(0, origin.length() - 1)
	return origin + (trimmed if trimmed.begins_with("/") else "/" + trimmed)

func _request_avatar(url: String) -> void:
	_avatar_request_serial += 1
	var serial := _avatar_request_serial
	if is_instance_valid(_avatar_request):
		_avatar_request.queue_free()
	_avatar_request = HTTPRequest.new()
	add_child(_avatar_request)
	_avatar_request.request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray):
		if is_instance_valid(_avatar_request):
			_avatar_request.queue_free()
		_avatar_request = null
		if serial != _avatar_request_serial:
			return
		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			_show_default_avatar()
			return
		var image := Image.new()
		var err := image.load_jpg_from_buffer(body)
		if err != OK:
			err = image.load_png_from_buffer(body)
		if err != OK:
			err = image.load_webp_from_buffer(body)
		if err != OK:
			_show_default_avatar()
			return
		var texture := ImageTexture.create_from_image(image)
		if not is_instance_valid(_avatar_texture_rect):
			return
		_avatar_texture_rect.texture = texture
		_avatar_texture_rect.visible = true
		avatar_initial.visible = false
	)
	var req_err := _avatar_request.request(url)
	if req_err != OK:
		_show_default_avatar()

func _play_intro_animation() -> void:
	var header: PanelContainer = main_container.get_node("HeaderBar")
	header.modulate.a = 0.0
	identity_card.modulate.a = 0.0
	detail_column.modulate.a = 0.0
	var tween := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(header, "modulate:a", 1.0, 0.35)
	await get_tree().create_timer(0.12).timeout
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.set_parallel(true)
	tween.tween_property(identity_card, "modulate:a", 1.0, 0.42)
	tween.tween_property(detail_column, "modulate:a", 1.0, 0.48)

func _on_button_hover_enter(btn: Button) -> void:
	var scale_to := 1.03
	if btn == back_btn:
		scale_to = 1.0
	create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD).tween_property(btn, "scale", Vector2(scale_to, scale_to), 0.18)

func _on_button_hover_exit(btn: Button) -> void:
	create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD).tween_property(btn, "scale", Vector2.ONE, 0.18)

func _setup_interactions() -> void:
	_tab_content_scroll = get_node_or_null(
		"MainContainer/BodyShell/DetailColumn/TabSection/TabSectionMargin/TabSectionContent/TabContent/TabContentScroll"
	) as ScrollContainer
	avatar_circle.mouse_filter = Control.MOUSE_FILTER_STOP
	avatar_circle.mouse_entered.connect(_on_avatar_hover.bind(true))
	avatar_circle.mouse_exited.connect(_on_avatar_hover.bind(false))
	avatar_circle.gui_input.connect(_on_avatar_input)
	player_uid.mouse_filter = Control.MOUSE_FILTER_STOP
	player_uid.gui_input.connect(_on_uid_input)
	level_progress.tooltip_text = "经验 %s / %s" % [
		_format_number(int(level_progress.value)), _format_number(int(level_progress.max_value))
	]


func _on_avatar_hover(hovered: bool) -> void:
	var target := 1.06 if hovered else 1.0
	create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD).tween_property(
		avatar_circle, "scale", Vector2(target, target), 0.16
	)


func _on_avatar_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		UiTheme.pulse(avatar_circle, 1.12, UiTheme.AnimationDurations.FAST)
		_flash_status("头像保存后即可在冒陙中展示")


func _on_uid_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		DisplayServer.clipboard_set(str(_player_data.get("user_id", "")))
		_flash_status("已复制账号编号")


## Reuses the header status line for transient feedback instead of adding toast
## nodes to the scene, so the layout never shifts.
func _flash_status(message: String) -> void:
	if _uid_toast_tween != null and _uid_toast_tween.is_valid():
		_uid_toast_tween.kill()
	header_status.text = message
	header_status.add_theme_color_override("font_color", UiTheme.Colors.ACCENT_PINK)
	_uid_toast_tween = create_tween()
	_uid_toast_tween.tween_interval(1.4)
	_uid_toast_tween.tween_callback(func() -> void:
		header_status.text = "在线" if UserStorage.is_logged_in() else "离线"
		header_status.add_theme_color_override("font_color", UiTheme.Colors.ACCENT_CYAN)
	)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_go_back_to_hall()
		get_viewport().set_input_as_handled()


func _go_back_to_hall() -> void:
	GameAudio.ui_click()
	SceneTransition.transition_to("res://Scenes/screens/HallScene.tscn")


func _on_edit_profile() -> void:
	UiTheme.pulse(edit_profile_btn)
	MoeDialogBus.show_dialog("\u7f16\u8f91\u8d44\u6599", "\u5f53\u524d\u7248\u672c\u5148\u5b8c\u6210\u4fe1\u606f\u5c55\u793a\u6536\u655b\uff0c\u7f16\u8f91\u80fd\u529b\u4e0b\u4e00\u6b65\u7ee7\u7eed\u63a5\u5165\u3002")

func _on_security() -> void:
	UiTheme.pulse(security_btn)
	MoeDialogBus.show_dialog("\u8d26\u53f7\u5b89\u5168", "\u8d26\u53f7\u5b89\u5168\u5165\u53e3\u5df2\u7ecf\u9884\u7559\uff0c\u540e\u7eed\u53ef\u63a5\u5bc6\u7801\u4fee\u6539\u4e0e\u7ed1\u5b9a\u80fd\u529b\u3002")

func _build_avatar_initial(name_str: String) -> String:
	var trimmed := name_str.strip_edges()
	if trimmed.is_empty():
		return "M"
	return trimmed.substr(0, 1)

func _first_non_empty(data: Dictionary, keys: Array, fallback: String = "") -> String:
	for key in keys:
		var value := str(data.get(key, "")).strip_edges()
		if not value.is_empty():
			return value
	return fallback

func _first_int(data: Dictionary, keys: Array, fallback: int = 0) -> int:
	for key in keys:
		if data.has(key):
			return int(data.get(key, fallback))
	return fallback

func _resolve_vip_level(data: Dictionary) -> int:
	if data.has("vip_level"):
		return maxi(0, int(data.get("vip_level", 0)))
	if bool(data.get("is_vip", false)):
		return 1
	return 0

func _resolve_currency(data: Dictionary) -> int:
	if data.has("coins"):
		return int(data.get("coins", 0))
	if data.has("balance"):
		return int(round(float(data.get("balance", 0.0))))
	return 0

func _format_number(num: int) -> String:
	if num >= 1000000:
		return "%.1fm" % (num / 1000000.0)
	if num >= 10000:
		return "%.1fw" % (num / 10000.0)
	if num >= 1000:
		return "%.1fk" % (num / 1000.0)
	return str(num)

func _format_datetime_text(raw_value: String) -> String:
	var trimmed := raw_value.strip_edges()
	if trimmed.is_empty():
		return "\u5f85\u540c\u6b65"
	if trimmed.contains("T"):
		return trimmed.replace("T", " ").trim_suffix("Z")
	return trimmed
