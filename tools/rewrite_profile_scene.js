const fs = require('fs');
const path = require('path');

const profilePath = path.join(process.cwd(), 'Scripts/meta/profile_scene.gd');
const profile = String.raw`extends Control

const UiTheme := preload("res://Scripts/meta/ui_theme.gd")

@onready var back_btn: Button = $MainContainer/HeaderBar/HeaderContent/BackBtn
@onready var title_label: Label = $MainContainer/HeaderBar/HeaderContent/TitleBlock/TitleLabel
@onready var title_hint: Label = $MainContainer/HeaderBar/HeaderContent/TitleBlock/TitleHint
@onready var header_status: Label = $MainContainer/HeaderBar/HeaderContent/HeaderStatus
@onready var body_shell: HBoxContainer = $MainContainer/BodyShell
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


func _ready() -> void:
	_setup_avatar_texture_node()
	_apply_theme()
	_setup_buttons()
	_setup_tabs()
	_load_player_data()
	_select_tab("profile")
	get_tree().root.size_changed.connect(_on_window_resized)
	_on_window_resized()
	_play_intro_animation()
	SceneTransition.fade_in()


func _process(delta: float) -> void:
	_gradient_phase = wrapf(_gradient_phase + delta * 0.06, 0.0, 1.0)
	var top := Color(0.18, 0.10, 0.24).lerp(Color(0.24, 0.12, 0.30), _gradient_phase)
	var bottom := Color(0.05, 0.08, 0.16).lerp(Color(0.08, 0.12, 0.22), _gradient_phase)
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
	var username := _first_non_empty(user_dict, ["username", "nickname", "feishu_name", "wechat_nickname"], "????")
	var user_id := _first_non_empty(user_dict, ["moe_no", "display_user_id", "id"], "10001")
	var signature := _first_non_empty(user_dict, ["signature"], "???????????????????????")
	var email := _first_non_empty(user_dict, ["email", "feishu_email"], "???")
	var avatar_url := _extract_avatar_url(user_dict)
	var vip_level := _resolve_vip_level(user_dict)
	var level := _first_int(user_dict, ["level", "current_level"], 1)
	var exp_total := _first_int(user_dict, ["experience", "exp", "total_exp"], 0)
	var next_level_exp := _first_int(user_dict, ["next_level_exp"], 100)
	var coins := _resolve_currency(user_dict)
	var signin_days := _first_int(user_dict, ["signin_days", "checkin_days", "continuous_checkin_days"], -1)
	var friends_count := _first_int(user_dict, ["friends_count", "following_count", "follower_count"], 0)
	var created_at := _first_non_empty(user_dict, ["created_at", "CreatedAt", "reg_time"], "")
	var vip_state := "??"
	if user_dict.get("is_vip", false) or vip_level > 0:
		vip_state = "???"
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
	player_name.text = str(_player_data.get("username", "????"))
	player_uid.text = "?? #%s" % str(_player_data.get("user_id", "10001"))
	profile_tagline.text = str(_player_data.get("signature", ""))
	email_value.text = str(_player_data.get("email", "???"))
	join_value.text = str(_player_data.get("created_at", "???"))
	coins_value.text = _format_number(int(_player_data.get("coins", 0)))
	var signin_days := int(_player_data.get("signin_days", -1))
	signin_value.text = "???" if signin_days < 0 else ("%d ?" % signin_days)
	friends_value.text = "%d" % int(_player_data.get("friends_count", 0))
	vip_state_value.text = str(_player_data.get("vip_state", "??"))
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
	header_status.text = "??" if UserStorage.is_logged_in() else "??"


func _setup_buttons() -> void:
	back_btn.pressed.connect(_go_back_to_hall)
	back_hall_btn.pressed.connect(_go_back_to_hall)
	edit_profile_btn.pressed.connect(_on_edit_profile)
	security_btn.pressed.connect(_on_security)
	for btn in [back_btn, edit_profile_btn, security_btn, back_hall_btn]:
		btn.mouse_entered.connect(func(button := btn): _on_button_hover_enter(button))
		btn.mouse_exited.connect(func(button := btn): _on_button_hover_exit(button))


func _setup_tabs() -> void:
	tab_profile.pressed.connect(func(): _select_tab("profile"))
	tab_achievements.pressed.connect(func(): _select_tab("achievements"))
	tab_collections.pressed.connect(func(): _select_tab("collections"))
	tab_settings.pressed.connect(func(): _select_tab("settings"))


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


func _reset_tab_button_styles() -> void:
	for btn in [tab_profile, tab_achievements, tab_collections, tab_settings]:
		btn.remove_theme_color_override("font_color")
		btn.remove_theme_stylebox_override("normal")
		btn.remove_theme_stylebox_override("hover")
		btn.remove_theme_stylebox_override("pressed")
		btn.add_theme_stylebox_override("normal", UiTheme.modern_glass_card(18, 0.68))
		btn.add_theme_stylebox_override("hover", UiTheme.modern_glass_card(18, 0.78))
		btn.add_theme_stylebox_override("pressed", UiTheme.modern_glass_card(18, 0.82))
		btn.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)


func _mark_active_tab(btn: Button) -> void:
	btn.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
	btn.add_theme_stylebox_override("normal", UiTheme.modern_primary_button_normal(18))
	btn.add_theme_stylebox_override("hover", UiTheme.modern_primary_button_hover(18))
	btn.add_theme_stylebox_override("pressed", UiTheme.modern_primary_button_pressed(18))


func _clear_tab_content() -> void:
	for child in tab_content_container.get_children():
		child.queue_free()


func _show_profile_content() -> void:
	_clear_tab_content()
	_add_info_row("????", str(_player_data.get("username", "-")))
	_add_info_row("????", str(_player_data.get("user_id", "-")))
	_add_info_row("??", str(_player_data.get("email", "???")))
	_add_info_row("????", str(_player_data.get("signature", "???")))
	_add_info_row("????", str(_player_data.get("created_at", "???")))


func _show_growth_content() -> void:
	_clear_tab_content()
	_add_info_row("????", "Lv.%d" % int(_player_data.get("level", 1)))
	_add_info_row("????", _format_number(int(_player_data.get("exp_total", 0))))
	_add_info_row("????", _format_number(int(_player_data.get("next_level_exp", 100))))
	var signin_days := int(_player_data.get("signin_days", -1))
	_add_info_row("????", "???" if signin_days < 0 else ("%d ?" % signin_days))
	_add_info_row("????", str(_player_data.get("vip_state", "??")))


func _show_collection_content() -> void:
	_clear_tab_content()
	_add_state_card("????", "??????????????????????????????")
	_add_state_card("????", "???????? user collection / inventory ?????????????????")


func _show_settings_content() -> void:
	_clear_tab_content()
	_add_state_card("????", "?????????????????????????????????????")
	_add_state_card("????", "???????????????????????????????")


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


func _apply_theme() -> void:
	var theme_obj := Theme.new()
	theme_obj.set_stylebox("normal", "Button", UiTheme.modern_primary_button_normal(20))
	theme_obj.set_stylebox("hover", "Button", UiTheme.modern_primary_button_hover(20))
	theme_obj.set_stylebox("pressed", "Button", UiTheme.modern_primary_button_pressed(20))
	theme_obj.set_stylebox("panel", "PanelContainer", UiTheme.modern_glass_card(24, 0.92))
	theme_obj.set_color("font_color", "Button", UiTheme.Colors.TEXT_MAIN)
	theme_obj.set_color("font_color", "Label", UiTheme.Colors.TEXT_MAIN)
	self.theme = theme_obj

	title_label.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
	title_hint.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
	header_status.add_theme_color_override("font_color", UiTheme.Colors.ACCENT_CYAN)
	footer_label.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
	profile_tagline.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)

	var avatar_style := StyleBoxFlat.new()
	avatar_style.bg_color = Color(0.38, 0.22, 0.60, 0.95)
	avatar_style.corner_radius_top_left = 44
	avatar_style.corner_radius_top_right = 44
	avatar_style.corner_radius_bottom_left = 44
	avatar_style.corner_radius_bottom_right = 44
	avatar_style.shadow_color = Color(0.52, 0.35, 0.78, 0.35)
	avatar_style.shadow_size = 18
	avatar_style.shadow_offset = Vector2(0, 6)
	avatar_circle.add_theme_stylebox_override("panel", avatar_style)

	var progress_bg := StyleBoxFlat.new()
	progress_bg.bg_color = Color(0.16, 0.14, 0.28, 0.9)
	progress_bg.corner_radius_top_left = 10
	progress_bg.corner_radius_top_right = 10
	progress_bg.corner_radius_bottom_left = 10
	progress_bg.corner_radius_bottom_right = 10
	level_progress.add_theme_stylebox_override("background", progress_bg)
	var progress_fill := StyleBoxFlat.new()
	progress_fill.bg_color = Color(0.30, 0.82, 1.0, 0.95)
	progress_fill.corner_radius_top_left = 10
	progress_fill.corner_radius_top_right = 10
	progress_fill.corner_radius_bottom_left = 10
	progress_fill.corner_radius_bottom_right = 10
	level_progress.add_theme_stylebox_override("fill", progress_fill)

	for node_path in [
		"MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/ContactCard",
		"MainContainer/BodyShell/DetailColumn/GrowthCard/GrowthMargin/GrowthContent/GrowthMeta/ExpCard",
		"MainContainer/BodyShell/DetailColumn/GrowthCard/GrowthMargin/GrowthContent/GrowthMeta/NextLevelCard",
		"MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats/CoinsCard",
		"MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats/SignInCard",
		"MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats/FriendsCard",
		"MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats/VipStateCard"
	]:
		var card := get_node_or_null(node_path) as PanelContainer
		if is_instance_valid(card):
			card.add_theme_stylebox_override("panel", UiTheme.modern_glass_card(18, 0.78))


func _on_window_resized() -> void:
	var screen_size := get_viewport().get_visible_rect().size
	var container: VBoxContainer = $MainContainer
	var margins := UiTheme.responsive_main_column_margins(screen_size)
	container.offset_left = margins["left"]
	container.offset_right = margins["right"]
	container.offset_top = margins["top"]
	container.offset_bottom = margins["bottom"]
	var scale_factor := UiTheme.responsive_ui_font_scale(screen_size)
	title_label.add_theme_font_size_override("font_size", int(26 * scale_factor))
	player_name.add_theme_font_size_override("font_size", int(24 * scale_factor))
	player_uid.add_theme_font_size_override("font_size", int(15 * scale_factor))
	profile_tagline.add_theme_font_size_override("font_size", int(14 * scale_factor))
	level_badge.add_theme_font_size_override("font_size", int(22 * scale_factor))
	exp_value.add_theme_font_size_override("font_size", int(22 * scale_factor))
	next_level_value.add_theme_font_size_override("font_size", int(22 * scale_factor))
	coins_value.add_theme_font_size_override("font_size", int(20 * scale_factor))
	signin_value.add_theme_font_size_override("font_size", int(20 * scale_factor))
	friends_value.add_theme_font_size_override("font_size", int(20 * scale_factor))
	vip_state_value.add_theme_font_size_override("font_size", int(20 * scale_factor))
	if screen_size.x < 1080.0:
		body_shell.vertical = true
		identity_card.custom_minimum_size = Vector2(0, 0)
	else:
		body_shell.vertical = false
		identity_card.custom_minimum_size = Vector2(360, 0)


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
		var err := image.load_png_from_buffer(body)
		if err != OK:
			err = image.load_jpg_from_buffer(body)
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
	var header: PanelContainer = $MainContainer/HeaderBar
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


func _go_back_to_hall() -> void:
	GameAudio.ui_click()
	SceneTransition.transition_to("res://Scenes/ui/HallScene.tscn")


func _on_edit_profile() -> void:
	UiTheme.pulse(edit_profile_btn)
	MoeDialogBus.show_dialog("????", "??????????????????????????")


func _on_security() -> void:
	UiTheme.pulse(security_btn)
	MoeDialogBus.show_dialog("????", "?????????????????????????")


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
		return "???"
	if trimmed.contains("T"):
		return trimmed.replace("T", " ").trim_suffix("Z")
	return trimmed
`;
fs.writeFileSync(profilePath, profile, 'utf8');
