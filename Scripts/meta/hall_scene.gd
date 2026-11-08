extends Control

const UiTheme := preload("res://Scripts/meta/ui_theme.gd")
const LOGIN_SCENE := preload("res://Scenes/screens/LoginScreen.tscn")
const WORLD_SCENE := "res://Scenes/world/WorldScene.tscn"
const WORLD_SCENE_3D := "res://Scenes/maps/world3d/World3D_Main.tscn"

@onready var player_name_label: Label = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/PanelContainer/HBoxContainer/PlayerName
@onready var online_time_label: Label = get_node_or_null("MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/PlayerTime") as Label
@onready var avatar_initial: Label = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/AvatarBtn/AvatarCircle/AvatarInitial
@onready var vip_badge: Label = get_node_or_null("MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/AvatarBtn/VIPBadge") as Label
@onready var recent_btn: Button = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/QuickAccess/RecentBtn
@onready var friends_btn: Button = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/QuickAccess/FriendsBtn
@onready var settings_btn: Button = $MainContainer/TopBar/TopBarMargin/TopBarHBox/TopActions/SettingsBtn
@onready var settings_overlay: Control = $SettingsOverlay
@onready var notice_btn: Button = get_node_or_null("MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/QuickAccess/NoticeBtn") as Button
@onready var brand_title: Label = $MainContainer/TopBar/TopBarMargin/TopBarHBox/TopBrand/BrandCopy/TopBrandName
@onready var brand_subtitle: Label = $MainContainer/TopBar/TopBarMargin/TopBarHBox/TopBrand/BrandCopy/TopBrandName2
@onready var hero_badge: PanelContainer = get_node_or_null("MainContainer/MainShell/Sidebar/HeroStrip/HeroBadge") as PanelContainer
@onready var hero_badge_label: Label = get_node_or_null("MainContainer/MainShell/Sidebar/HeroStrip/HeroBadge/HeroBadgeLabel") as Label
@onready var section_title: Label = get_node_or_null("MainContainer/MainShell/ContentStage/GameModesSection/SectionHeader/SectionTitle") as Label
@onready var section_hint: Label = get_node_or_null("MainContainer/MainShell/ContentStage/GameModesSection/SectionHeader/SectionHint") as Label
@onready var game_modes_grid: GridContainer = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid
@onready var offline_icon: TextureRect = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/ModeIcon
@onready var cloud_icon: TextureRect = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/ModeIcon
@onready var offline_title: Label = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/ModeTitle
@onready var offline_desc: Label = get_node_or_null("MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/ModeDesc") as Label
@onready var cloud_title: Label = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/ModeTitle
@onready var cloud_desc: Label = get_node_or_null("MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/ModeDesc") as Label
@onready var enter_world_btn: Button = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/EnterBtn
@onready var enter_world_3d_btn: Button = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/Enter3DBtn
@onready var cloud_world_btn: Button = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/CloudBtn
@onready var cloud_room_edit: LineEdit = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/RoomEdit
@onready var cloud_card_content: VBoxContainer = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent
@onready var profile_btn: Button = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/FeaturesSection/ProfileBtn
@onready var growth_btn: Button = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/FeaturesSection/GrowthBtn
@onready var login_btn: Button = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/FeaturesSection/LoginBtn
@onready var logout_btn: Button = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/FeaturesSection/LogoutBtn
@onready var copyright_label: Label = $MainContainer/MainShell/ContentStage/FooterSection/CopyrightLabel
@onready var main_container: VBoxContainer = $MainContainer
@onready var main_shell: HBoxContainer = $MainContainer/MainShell
@onready var sidebar: VBoxContainer = $MainContainer/MainShell/Sidebar
@onready var content_stage: VBoxContainer = $MainContainer/MainShell/ContentStage
@onready var hero_strip: HBoxContainer = $MainContainer/TopBar/TopBarMargin/TopBarHBox
@onready var player_info_bar: PanelContainer = $MainContainer/MainShell/Sidebar/LobbyNote
@onready var game_modes_section: VBoxContainer = $MainContainer/MainShell/ContentStage/GameModesSection
@onready var features_section: HBoxContainer = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/FeaturesSection
@onready var offline_mode_card: PanelContainer = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard
@onready var cloud_mode_card: PanelContainer = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard
@onready var avatar_btn: Button = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/AvatarBtn
@onready var avatar_circle: Panel = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/AvatarBtn/AvatarCircle
@onready var footer_section: HBoxContainer = $MainContainer/MainShell/ContentStage/FooterSection
@onready var lobby_note: PanelContainer = $MainContainer/MainShell/Sidebar/LobbyNote
@onready var lobby_note_eyebrow: Label = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/QuickAccess/NoteEyebrow
@onready var lobby_note_title: Label = get_node_or_null("MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/NoteTitle") as Label
@onready var lobby_note_body: Label = get_node_or_null("MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/NoteBody") as Label
@onready var character_build_overlay: Control = $CharacterBuildOverlay
@onready var bg_gradient: ColorRect = $BgGradient

const HALL_BUBBLE_QUEUE_LIMIT := 4
const STORY_BRIEF := "你将作为新晋旅者进入「萌域」，在大厅、试炼与大世界之间推进主线，并逐步解锁联机内容与成长系统。"
var _cloud_wait_timer: SceneTreeTimer
var _cloud_pending: bool = false
var _online_time_seconds: int = 0
var gradient_offset: float = 0.0
var _is_mobile: bool = false
var _login_overlay_layer: CanvasLayer
var _pending_cloud_room: String = ""
var _bubble_layer: CanvasLayer
var _bubble_queue: Array[Dictionary] = []
var _bubble_showing: bool = false
var _cloud_status_panel: PanelContainer
var _cloud_status_icon: Label
var _cloud_status_label: Label
var _cloud_status_bar: ProgressBar
var _cloud_status_loop: Tween
var _info_layer: CanvasLayer
var _info_dim: ColorRect
var _info_panel: PanelContainer
var _info_title_label: Label
var _info_body_label: RichTextLabel
var _avatar_texture_rect: TextureRect
var _avatar_request: HTTPRequest
var _avatar_request_serial: int = 0


func _ready() -> void:
	GameAudio.play_bgm_hall()
	_setup_bubble_layer()
	_setup_info_panel_layer()
	_setup_cloud_status_panel()
	_apply_theme()
	_setup_avatar_texture_node()
	_refresh_player_info()
	_consume_loop_completion_notice()
	_setup_button_connections()
	_apply_touch_friendly_buttons()
	_start_online_timer()
	
	get_tree().root.size_changed.connect(_on_window_resized)
	_on_window_resized()
	
	_play_intro_animation()
	SceneTransition.fade_in()


func _process(delta: float) -> void:
	gradient_offset += delta * 0.04
	if gradient_offset > 1.0:
		gradient_offset = 0.0
	var t := gradient_offset
	# 深紫到深蓝的缓动渐变，维持大厅的沉浸氛围。
	var col1 := _lerp_color(UiTheme.Colors.BG_GRAD_A, UiTheme.Colors.BG_GRAD_B, t)
	var col2 := _lerp_color(UiTheme.Colors.BG_GRAD_B, UiTheme.Colors.BG_GRAD_A, t)
	_set_gradient(col1, col2)

func _lerp_color(col1: Color, col2: Color, t: float) -> Color:
	return Color(
		col1.r + (col2.r - col1.r) * t,
		col1.g + (col2.g - col1.g) * t,
		col1.b + (col2.b - col1.b) * t
	)


func _set_gradient(col_top: Color, col_bottom: Color) -> void:
	var shader_material = bg_gradient.material as ShaderMaterial
	if shader_material:
		shader_material.set_shader_parameter("color_top", col_top)
		shader_material.set_shader_parameter("color_bottom", col_bottom)


func _apply_touch_friendly_buttons() -> void:
	# 触屏模式下避免焦点抢占，并在按下时立即触发。
	for b: BaseButton in [
		enter_world_btn,
		enter_world_3d_btn,
		cloud_world_btn,
		profile_btn,
		growth_btn,
		login_btn,
		logout_btn,
		recent_btn,
		friends_btn,
		avatar_btn,
		settings_btn,
	]:
		if is_instance_valid(b):
			b.focus_mode = Control.FOCUS_NONE
			b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS


func _setup_button_connections() -> void:
	enter_world_btn.pressed.connect(_on_enter_offline_clicked)
	enter_world_3d_btn.pressed.connect(_on_enter_offline_3d_clicked)
	cloud_world_btn.pressed.connect(_on_cloud_world_clicked)
	profile_btn.pressed.connect(_on_profile_clicked)
	growth_btn.pressed.connect(_on_growth_clicked)
	login_btn.pressed.connect(_on_login_btn_clicked)
	logout_btn.pressed.connect(_on_logout_clicked)
	recent_btn.pressed.connect(_on_recent_clicked)
	friends_btn.pressed.connect(_on_friends_clicked)
	settings_btn.pressed.connect(_on_settings_clicked)
	if is_instance_valid(notice_btn):
		notice_btn.pressed.connect(_on_notice_clicked)
	
	_setup_button_hover_effect(enter_world_btn)
	_setup_button_hover_effect(enter_world_3d_btn)
	_setup_button_hover_effect(cloud_world_btn)
	_setup_button_hover_effect(profile_btn)
	_setup_button_hover_effect(growth_btn)
	_setup_button_hover_effect(login_btn)
	_setup_button_hover_effect(logout_btn)
	_setup_button_hover_effect(recent_btn)
	_setup_button_hover_effect(friends_btn)
	_setup_button_hover_effect(settings_btn)
	if is_instance_valid(notice_btn):
		_setup_button_hover_effect(notice_btn)


func _setup_button_hover_effect(btn: Button) -> void:
	if btn:
		btn.pivot_offset = btn.size * 0.5
		btn.mouse_entered.connect(func(): _on_button_hover_enter(btn))
		btn.mouse_exited.connect(func(): _on_button_hover_exit(btn))


func _on_button_hover_enter(btn: Button) -> void:
	var s := 1.03
	if btn == enter_world_btn or btn == cloud_world_btn:
		s = 1.01
	elif btn == recent_btn or btn == friends_btn or btn == notice_btn:
		# 快捷按钮面积较小，悬停时不再额外放大。
		s = 1.0
	var tween := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(btn, "scale", Vector2(s, s), 0.16)


func _on_button_hover_exit(btn: Button) -> void:
	var tween := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.2)


func _refresh_player_info() -> void:
	var name_str := "萌新旅者"
	var vip_level := 0
	var avatar_url := ""
	var user_dict := UserStorage.get_current_user()
	if not user_dict.is_empty():
		name_str = str(user_dict.get("username", name_str)).strip_edges()
		if name_str.is_empty():
			name_str = "萌新旅者"
		vip_level = int(user_dict.get("vip_level", 0))
		avatar_url = _extract_avatar_url_from_user(user_dict)

	player_name_label.text = name_str
	avatar_initial.text = name_str.substr(0, 1) if name_str.length() > 0 else "萌"
	_refresh_hall_avatar(avatar_url)
	brand_title.text = "Moe World"
	brand_subtitle.text = "轻社交 · 轻冒险 · 轻养成"
	recent_btn.text = "最近"
	recent_btn.tooltip_text = "查看最近的游玩记录"
	friends_btn.text = "好友"
	friends_btn.tooltip_text = "查看邀请与组队提示"
	if is_instance_valid(notice_btn):
		notice_btn.text = "公告"
		notice_btn.tooltip_text = "查看世界背景与版本说明"

	if vip_level > 0:
		if is_instance_valid(vip_badge):
			vip_badge.visible = true
			vip_badge.text = "VIP %d" % vip_level
	else:
		if is_instance_valid(vip_badge):
			vip_badge.visible = false

	_refresh_story_progress_ui()
	_update_auth_buttons()


func _quest_manager() -> Node:
	return get_node_or_null("/root/QuestManager")


func _refresh_story_progress_ui() -> void:
	var badge_text: String = "已登录" if _is_logged_in() else "游客模式"
	var progress_text := "先进入大世界，再回到试炼推进成长。"
	var world_title := "进入世界"
	var world_desc := "单机探索、战斗与采集的主入口。"
	var enter_label := "开始主线"
	var qm: Node = _quest_manager()
	if qm != null and qm.has_method("get_hall_progress_text"):
		var hall_progress: String = str(qm.call("get_hall_progress_text")).strip_edges()
		if not hall_progress.is_empty():
			progress_text = hall_progress
	if qm != null and qm.has_method("get_state"):
		var state: int = int(qm.call("get_state"))
		match state:
			1:
				badge_text = "主线进行中"
				world_desc = "继续当前单机主线，优先推进教学与探索。"
				enter_label = "继续主线"
			2:
				badge_text = "任务回收中"
				world_desc = "回到世界提交任务，并领取阶段性奖励。"
				enter_label = "提交任务"
			3:
				badge_text = "试炼已解锁"
				world_desc = "可进入试炼前置区域，准备更高难度挑战。"
				enter_label = "进入试炼"
			4:
				badge_text = "自由探索"
				world_desc = "主线完成后，可自由回到世界继续收集与养成。"
				enter_label = "继续探索"

	if is_instance_valid(hero_badge_label):
		hero_badge_label.text = badge_text
	if is_instance_valid(section_title):
		section_title.text = "大厅入口"
	if is_instance_valid(section_hint):
		section_hint.text = progress_text
	if is_instance_valid(offline_title):
		offline_title.text = world_title
	if is_instance_valid(offline_desc):
		offline_desc.text = world_desc
	if is_instance_valid(enter_world_btn):
		enter_world_btn.text = enter_label
	if is_instance_valid(lobby_note_eyebrow):
		lobby_note_eyebrow.text = "当前进度"
	if is_instance_valid(lobby_note_title):
		lobby_note_title.text = badge_text
	if is_instance_valid(lobby_note_body):
		lobby_note_body.text = world_desc


func _consume_loop_completion_notice() -> void:
	var qm: Node = _quest_manager()
	if qm == null or not qm.has_method("consume_hall_completion_notice"):
		return
	if not bool(qm.call("consume_hall_completion_notice")):
		return
	_show_hall_bubble(
		"阶段完成",
		"首轮主线与试炼已经完整跑通，现在可以继续返回大世界探索，或者留在大厅整理状态。",
		false,
		3.2,
		"success"
	)


func _is_logged_in() -> bool:
	return UserStorage.is_logged_in()


func _update_auth_buttons() -> void:
	var logged := _is_logged_in()
	login_btn.visible = not logged
	logout_btn.visible = logged


func _start_online_timer() -> void:
	var login_unix: int = UserStorage.get_session_login_unix()
	if login_unix <= 0:
		login_unix = int(Time.get_unix_time_from_system())
		UserStorage.set_session_login_unix(login_unix)
	_online_time_seconds = maxi(0, int(Time.get_unix_time_from_system()) - login_unix)
	var init_minutes := int(floor(float(_online_time_seconds) / 60.0))
	if is_instance_valid(online_time_label):
		online_time_label.text = "在线: %d 分钟" % init_minutes
	var timer := Timer.new()
	timer.wait_time = 1.0
	timer.autostart = false
	timer.one_shot = false
	timer.timeout.connect(func():
		var current_unix := int(Time.get_unix_time_from_system())
		_online_time_seconds = maxi(0, current_unix - login_unix)
		var minutes := int(floor(float(_online_time_seconds) / 60.0))
		if is_instance_valid(online_time_label):
			online_time_label.text = "在线: %d 分钟" % minutes
	)
	add_child(timer)
	timer.start()


func _apply_theme() -> void:
	var theme_obj := Theme.new()

	## 鍏ㄥ眬 Button / LineEdit / Label 棰滆壊
	theme_obj.set_stylebox("normal",  "Button", UiTheme.modern_primary_button_normal(18))
	theme_obj.set_stylebox("hover",   "Button", UiTheme.modern_primary_button_hover(18))
	theme_obj.set_stylebox("pressed", "Button", UiTheme.modern_primary_button_pressed(18))
	theme_obj.set_stylebox("normal",  "LineEdit", UiTheme.modern_line_edit_normal(14))
	theme_obj.set_stylebox("focus",   "LineEdit", UiTheme.modern_line_edit_focus(14))
	theme_obj.set_color("font_color", "Button",  UiTheme.Colors.TEXT_LIGHT)
	theme_obj.set_color("font_color", "Label",   UiTheme.Colors.TEXT_MAIN)
	theme_obj.set_color("font_color", "LineEdit", UiTheme.Colors.TEXT_MAIN)
	theme_obj.set_color("placeholder_font_color", "LineEdit", UiTheme.Colors.TEXT_MUTED)
	self.theme = theme_obj

	# 玩家信息卡
	var _player_bar: PanelContainer = player_info_bar

	# 游戏模式卡片：单机
	var offline_card: PanelContainer = offline_mode_card
	var off_style := UiTheme.modern_glass_card(24, 0.88)
	off_style.border_color = Color(0.616, 0.306, 0.867, 0.8)
	off_style.border_width_left = 2
	off_style.border_width_top = 2
	off_style.border_width_right = 2
	off_style.border_width_bottom = 2
	offline_card.add_theme_stylebox_override("panel", off_style)
	offline_card.clip_contents = true

	# 游戏模式卡片：联机
	var cloud_card: PanelContainer = cloud_mode_card
	var cloud_style := UiTheme.modern_glass_card(24, 0.88)
	cloud_style.border_color = Color(0.0, 0.831, 1.0, 0.8)
	cloud_style.border_width_left = 2
	cloud_style.border_width_top = 2
	cloud_style.border_width_right = 2
	cloud_style.border_width_bottom = 2
	cloud_card.add_theme_stylebox_override("panel", cloud_style)
	cloud_card.clip_contents = true

	# 状态徽章
	var badge_style := StyleBoxFlat.new()
	badge_style.border_color = Color(0.616, 0.306, 0.867, 0.7)
	badge_style.set_border_width_all(1)
	badge_style.corner_radius_top_left = 14
	badge_style.corner_radius_top_right = 14
	badge_style.corner_radius_bottom_left = 14
	badge_style.corner_radius_bottom_right = 14
	badge_style.content_margin_left = 14
	badge_style.content_margin_top = 8
	badge_style.content_margin_right = 14
	badge_style.content_margin_bottom = 8

	if is_instance_valid(lobby_note):
		var note_style := UiTheme.modern_glass_card(24, 0.92)
		note_style.border_color = Color(0.96, 0.55, 0.71, 0.45)
		note_style.set_border_width_all(1)
		lobby_note.add_theme_stylebox_override("panel", note_style)

	if is_instance_valid(lobby_note_eyebrow):
		lobby_note_eyebrow.add_theme_color_override("font_color", Color(0.86, 0.46, 0.63, 0.95))
		lobby_note_eyebrow.add_theme_font_size_override("font_size", 12)
	if is_instance_valid(lobby_note_title):
		lobby_note_title.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
		lobby_note_title.add_theme_font_size_override("font_size", 24)
	if is_instance_valid(lobby_note_body):
		lobby_note_body.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
		lobby_note_body.add_theme_font_size_override("font_size", 15)

	## 单机 CTA 按钮 - 浅色胶囊，贴近像素卡效果
	var cta_primary := StyleBoxFlat.new()
	cta_primary.bg_color = Color(0.97, 0.92, 0.96, 0.98)
	cta_primary.border_color = Color(0.42, 0.14, 0.30, 0.88)
	cta_primary.set_border_width_all(3)
	cta_primary.corner_radius_top_left = 18
	cta_primary.corner_radius_top_right = 18
	cta_primary.corner_radius_bottom_left = 18
	cta_primary.corner_radius_bottom_right = 18
	cta_primary.content_margin_left = 20
	cta_primary.content_margin_top = 12
	cta_primary.content_margin_right = 20
	cta_primary.content_margin_bottom = 12
	cta_primary.shadow_color = Color(1.0, 0.48, 0.72, 0.25)
	cta_primary.shadow_size = 10
	cta_primary.shadow_offset = Vector2(0, 4)
	var cta_h := cta_primary.duplicate() as StyleBoxFlat
	cta_h.bg_color = Color(1.0, 0.96, 0.99, 1.0)
	var cta_p := cta_primary.duplicate() as StyleBoxFlat
	cta_p.bg_color = Color(0.90, 0.84, 0.88, 1.0)
	enter_world_btn.add_theme_stylebox_override("normal", cta_primary)
	enter_world_btn.add_theme_stylebox_override("hover", cta_h)
	enter_world_btn.add_theme_stylebox_override("pressed", cta_p)
	enter_world_btn.add_theme_color_override("font_color", Color(0.28, 0.08, 0.22, 1.0))
	enter_world_btn.add_theme_color_override("font_hover_color", Color(0.24, 0.05, 0.18, 1.0))
	enter_world_btn.add_theme_color_override("font_pressed_color", Color(0.24, 0.05, 0.18, 1.0))
	var cta_3d := StyleBoxFlat.new()
	cta_3d.bg_color = Color(0.35, 0.11, 0.26, 0.20)
	cta_3d.border_color = Color(1.0, 0.76, 0.90, 0.26)
	cta_3d.set_border_width_all(2)
	cta_3d.corner_radius_top_left = 14
	cta_3d.corner_radius_top_right = 14
	cta_3d.corner_radius_bottom_left = 14
	cta_3d.corner_radius_bottom_right = 14
	cta_3d.content_margin_left = 16
	cta_3d.content_margin_top = 8
	cta_3d.content_margin_right = 16
	cta_3d.content_margin_bottom = 8
	var cta_3d_h := cta_3d.duplicate() as StyleBoxFlat
	cta_3d_h.bg_color = Color(0.44, 0.15, 0.34, 0.34)
	var cta_3d_p := cta_3d.duplicate() as StyleBoxFlat
	cta_3d_p.bg_color = Color(0.26, 0.08, 0.20, 0.42)
	enter_world_3d_btn.add_theme_stylebox_override("normal", cta_3d)
	enter_world_3d_btn.add_theme_stylebox_override("hover", cta_3d_h)
	enter_world_3d_btn.add_theme_stylebox_override("pressed", cta_3d_p)
	enter_world_3d_btn.add_theme_color_override("font_color", Color(0.98, 0.90, 0.96, 0.95))
	enter_world_3d_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.99, 1.0))
	enter_world_3d_btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.96, 0.99, 1.0))

	## 鑱旀満鎸夐挳 鈥?闈掕壊
	var cta_cloud := StyleBoxFlat.new()
	cta_cloud.bg_color = Color(0.0, 0.510, 0.780, 1.0)
	cta_cloud.corner_radius_top_left = 16
	cta_cloud.corner_radius_top_right = 16
	cta_cloud.corner_radius_bottom_left = 16
	cta_cloud.corner_radius_bottom_right = 16
	cta_cloud.content_margin_left = 18
	cta_cloud.content_margin_top = 12
	cta_cloud.content_margin_right = 18
	cta_cloud.content_margin_bottom = 12
	cta_cloud.shadow_color = Color(0.0, 0.831, 1.0, 0.28)
	cta_cloud.shadow_size = 12
	cta_cloud.shadow_offset = Vector2(0, 4)
	var cta_cloud_h := cta_cloud.duplicate()
	(cta_cloud_h as StyleBoxFlat).bg_color = Color(0.0, 0.650, 0.950, 1.0)
	var cta_cloud_p := cta_cloud.duplicate()
	(cta_cloud_p as StyleBoxFlat).bg_color = Color(0.0, 0.380, 0.620, 1.0)
	cloud_world_btn.add_theme_stylebox_override("normal", cta_cloud)
	cloud_world_btn.add_theme_stylebox_override("hover", cta_cloud_h)
	cloud_world_btn.add_theme_stylebox_override("pressed", cta_cloud_p)
	cloud_world_btn.add_theme_color_override("font_color", Color.WHITE)
	# 大厅头像圆框沿用紫色调，并与个人中心保持一致的展示逻辑。
	if is_instance_valid(avatar_circle):
		var avatar_style := StyleBoxFlat.new()
		avatar_style.bg_color = Color(0.616, 0.306, 0.867, 1.0)
		avatar_style.corner_radius_top_left = 28
		avatar_style.corner_radius_top_right = 28
		avatar_style.corner_radius_bottom_left = 28
		avatar_style.corner_radius_bottom_right = 28
		avatar_style.shadow_color = Color(0.616, 0.306, 0.867, 0.35)
		avatar_style.shadow_size = 12
		avatar_style.shadow_offset = Vector2(0, 3)
		avatar_circle.add_theme_stylebox_override("panel", avatar_style)

	## 蹇嵎閿寜閽紙鍔ㄦ€併€佸ソ鍙嬨€佹秷鎭級
	var quick_btn_style := StyleBoxFlat.new()
	quick_btn_style.bg_color = Color(0.25, 0.18, 0.40, 0.85)
	quick_btn_style.border_color = Color(0.616, 0.306, 0.867, 0.5)
	quick_btn_style.set_border_width_all(1)
	quick_btn_style.corner_radius_top_left = 14
	quick_btn_style.corner_radius_top_right = 14
	quick_btn_style.corner_radius_bottom_left = 14
	quick_btn_style.corner_radius_bottom_right = 14
	quick_btn_style.content_margin_left = 8
	quick_btn_style.content_margin_right = 8
	quick_btn_style.content_margin_top = 8
	quick_btn_style.content_margin_bottom = 8
	var quick_btn_hover := quick_btn_style.duplicate()
	(quick_btn_hover as StyleBoxFlat).bg_color = Color(0.33, 0.24, 0.50, 0.92)
	var quick_btn_pressed := quick_btn_style.duplicate()
	(quick_btn_pressed as StyleBoxFlat).bg_color = Color(0.20, 0.14, 0.34, 0.96)
	if is_instance_valid(recent_btn):
		recent_btn.add_theme_stylebox_override("normal", quick_btn_style)
		recent_btn.add_theme_stylebox_override("hover", quick_btn_hover.duplicate())
		recent_btn.add_theme_stylebox_override("pressed", quick_btn_pressed.duplicate())
		recent_btn.add_theme_stylebox_override("focus", quick_btn_hover.duplicate())
		recent_btn.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
		recent_btn.add_theme_color_override("font_hover_color", UiTheme.Colors.TEXT_MAIN)
		recent_btn.add_theme_color_override("font_pressed_color", UiTheme.Colors.TEXT_MAIN)
	if is_instance_valid(friends_btn):
		friends_btn.add_theme_stylebox_override("normal", quick_btn_style.duplicate())
		friends_btn.add_theme_stylebox_override("hover", quick_btn_hover.duplicate())
		friends_btn.add_theme_stylebox_override("pressed", quick_btn_pressed.duplicate())
		friends_btn.add_theme_stylebox_override("focus", quick_btn_hover.duplicate())
		friends_btn.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
		friends_btn.add_theme_color_override("font_hover_color", UiTheme.Colors.TEXT_MAIN)
		friends_btn.add_theme_color_override("font_pressed_color", UiTheme.Colors.TEXT_MAIN)
	if is_instance_valid(notice_btn):
		notice_btn.add_theme_stylebox_override("normal", quick_btn_style.duplicate())
		notice_btn.add_theme_stylebox_override("hover", quick_btn_hover.duplicate())
		notice_btn.add_theme_stylebox_override("pressed", quick_btn_pressed.duplicate())
		notice_btn.add_theme_stylebox_override("focus", quick_btn_hover.duplicate())
		notice_btn.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
		notice_btn.add_theme_color_override("font_hover_color", UiTheme.Colors.TEXT_MAIN)
		notice_btn.add_theme_color_override("font_pressed_color", UiTheme.Colors.TEXT_MAIN)

	## 鍝佺墝鏍囬 / 寰界珷 Label 棰滆壊
	if is_instance_valid(brand_title):
		brand_title.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
	if is_instance_valid(brand_subtitle):
		brand_subtitle.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
	if is_instance_valid(hero_badge_label):
		hero_badge_label.add_theme_color_override("font_color", UiTheme.Colors.ACCENT_PINK)


func _on_window_resized() -> void:
	var screen_size: Vector2 = get_viewport().get_visible_rect().size
	_is_mobile = screen_size.x < 640
	
	var sidebar_w: float = clampf(screen_size.x * 0.24, 236.0, 336.0)
	if _is_mobile:
		sidebar_w = 228.0
	if is_instance_valid(sidebar):
		sidebar.custom_minimum_size = Vector2(sidebar_w, 0.0)
	if is_instance_valid(main_shell):
		main_shell.add_theme_constant_override("separation", 14 if _is_mobile else 24)
	var stage_w: float = screen_size.x - sidebar_w - 120.0
	game_modes_grid.columns = 1 if stage_w < 760.0 else 2
	
	var font_scale: float = UiTheme.responsive_ui_font_scale(screen_size)
	var title_size = int(24 * font_scale)
	var body_size := int(16 * font_scale)
	var mode_icon_size := int(clampf(56.0 * font_scale, 48.0, 84.0))
	offline_icon.custom_minimum_size = Vector2(mode_icon_size, mode_icon_size)
	cloud_icon.custom_minimum_size = Vector2(mode_icon_size, mode_icon_size)
	copyright_label.add_theme_font_size_override("font_size", body_size)
	var caption_size = int(14 * font_scale)
	
	player_name_label.add_theme_font_size_override("font_size", title_size)
	if is_instance_valid(online_time_label):
		online_time_label.add_theme_font_size_override("font_size", caption_size)
	
	if is_instance_valid(section_title):
		section_title.add_theme_font_size_override("font_size", int(22 * font_scale))
	if is_instance_valid(section_hint):
		section_hint.add_theme_font_size_override("font_size", int(14 * font_scale))
	if is_instance_valid(brand_title):
		brand_title.add_theme_font_size_override("font_size", int(34 * font_scale))
	if is_instance_valid(brand_subtitle):
		brand_subtitle.add_theme_font_size_override("font_size", int(15 * font_scale))
	if is_instance_valid(hero_badge_label):
		hero_badge_label.add_theme_font_size_override("font_size", int(14 * font_scale))
	
	if is_instance_valid(offline_title):
		offline_title.add_theme_font_size_override("font_size", int(19 * font_scale))
	if is_instance_valid(offline_desc):
		offline_desc.add_theme_font_size_override("font_size", int(14 * font_scale))
	if is_instance_valid(cloud_title):
		cloud_title.add_theme_font_size_override("font_size", int(19 * font_scale))
	if is_instance_valid(cloud_desc):
		cloud_desc.add_theme_font_size_override("font_size", int(14 * font_scale))
	enter_world_btn.add_theme_font_size_override("font_size", int(17 * font_scale))
	enter_world_3d_btn.add_theme_font_size_override("font_size", int(16 * font_scale))
	cloud_world_btn.add_theme_font_size_override("font_size", int(17 * font_scale))
	profile_btn.add_theme_font_size_override("font_size", int(16 * font_scale))
	growth_btn.add_theme_font_size_override("font_size", int(16 * font_scale))
	login_btn.add_theme_font_size_override("font_size", int(16 * font_scale))
	logout_btn.add_theme_font_size_override("font_size", int(16 * font_scale))
	recent_btn.add_theme_font_size_override("font_size", int(14 * font_scale))
	friends_btn.add_theme_font_size_override("font_size", int(14 * font_scale))
	if is_instance_valid(notice_btn):
		notice_btn.add_theme_font_size_override("font_size", int(14 * font_scale))
	var quick_btn_w := int(76 if _is_mobile else 84)
	recent_btn.custom_minimum_size = Vector2(quick_btn_w, 48)
	friends_btn.custom_minimum_size = Vector2(quick_btn_w, 48)
	if is_instance_valid(notice_btn):
		notice_btn.custom_minimum_size = Vector2(quick_btn_w, 48)
	if is_instance_valid(_cloud_status_label):
		_cloud_status_label.add_theme_font_size_override("font_size", int(13 * font_scale))
	if is_instance_valid(_cloud_status_icon):
		_cloud_status_icon.add_theme_font_size_override("font_size", int(15 * font_scale))
	
	var container: VBoxContainer = main_container
	var game_modes_sec: VBoxContainer = game_modes_section
	var offline_card: PanelContainer = offline_mode_card
	var cloud_card: PanelContainer = cloud_mode_card
	
	var m: Dictionary = UiTheme.responsive_main_column_margins(screen_size)
	container.offset_left = m["left"]
	container.offset_right = m["right"]
	container.offset_top = m["top"]
	container.offset_bottom = m["bottom"]
	
	var main_sep: int = 18 if screen_size.x < 640 else (22 if screen_size.x < 1100 else 26)
	container.add_theme_constant_override("separation", main_sep)
	var sec_sep: int = 12 if screen_size.x < 640 else (16 if screen_size.x < 1100 else 20)
	game_modes_sec.add_theme_constant_override("separation", sec_sep)
	if is_instance_valid(hero_strip):
		hero_strip.add_theme_constant_override("separation", 12 if _is_mobile else 20)
	if is_instance_valid(features_section):
		features_section.add_theme_constant_override("separation", 6 if _is_mobile else 8)
	var grid_h: int = 16 if screen_size.x < 640 else 24
	var grid_v: int = 16 if screen_size.x < 640 else 24
	game_modes_grid.add_theme_constant_override("h_separation", grid_h)
	game_modes_grid.add_theme_constant_override("v_separation", grid_v)
	
	if game_modes_grid.columns == 2 and stage_w >= 780.0:
		var card_min_h: float = clampf(screen_size.y * 0.23, 210.0, 400.0)
		offline_card.custom_minimum_size = Vector2(0, card_min_h)
		cloud_card.custom_minimum_size = Vector2(0, card_min_h)
	else:
		offline_card.custom_minimum_size = Vector2.ZERO
		cloud_card.custom_minimum_size = Vector2.ZERO
	if is_instance_valid(player_info_bar):
		player_info_bar.custom_minimum_size = Vector2(0.0, 88.0 if _is_mobile else 96.0)
	cloud_card.z_index = 3
	offline_card.z_index = 2
	_layout_info_panel()


func _play_intro_animation() -> void:
	var hero_strip_ctrl: Control = hero_strip
	var player_info: PanelContainer = player_info_bar
	var game_modes: VBoxContainer = game_modes_section
	var features: HBoxContainer = features_section
	
	if is_instance_valid(hero_strip_ctrl):
		hero_strip_ctrl.modulate.a = 0.0
		hero_strip_ctrl.position.y -= 18
	if is_instance_valid(player_info):
		player_info.modulate.a = 0.0
		player_info.position.y -= 26
	if is_instance_valid(game_modes):
		game_modes.modulate.a = 0.0
		game_modes.position.y += 14
	if is_instance_valid(features):
		features.modulate.a = 0.0
	
	var tw0 := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	if is_instance_valid(hero_strip_ctrl):
		tw0.tween_property(hero_strip_ctrl, "modulate:a", 1.0, 0.42)
		tw0.parallel().tween_property(hero_strip_ctrl, "position:y", hero_strip_ctrl.position.y + 18, 0.42)
	
	await get_tree().create_timer(0.08).timeout
	
	var tween := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(player_info, "modulate:a", 1.0, 0.48)
	tween.parallel().tween_property(player_info, "position:y", player_info.position.y + 26, 0.48)
	
	await get_tree().create_timer(0.16).timeout
	
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(game_modes, "modulate:a", 1.0, 0.52)
	tween.parallel().tween_property(game_modes, "position:y", game_modes.position.y - 14, 0.52)
	
	await get_tree().create_timer(0.12).timeout
	
	tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(features, "modulate:a", 1.0, 0.45)


func _on_enter_offline_clicked() -> void:
	GameAudio.ui_confirm()
	WorldNetwork.leave_session()
	SceneTransition.transition_to(WORLD_SCENE)


func _on_enter_offline_3d_clicked() -> void:
	GameAudio.ui_confirm()
	WorldNetwork.leave_session()
	SceneTransition.transition_to(WORLD_SCENE_3D)


func _on_cloud_world_clicked() -> void:
	GameAudio.ui_confirm()
	var room := cloud_room_edit.text.strip_edges()
	_begin_cloud_connection(room)

func _begin_cloud_connection(room: String) -> void:
	var rid := room.strip_edges()
	if rid.is_empty():
		rid = "default"
	_set_cloud_status("连接中：%s" % rid, "progress", true)
	if WorldNetwork.cloud_ready.is_connected(_on_cloud_ready):
		WorldNetwork.cloud_ready.disconnect(_on_cloud_ready)
	if WorldNetwork.cloud_connection_failed.is_connected(_on_cloud_failed):
		WorldNetwork.cloud_connection_failed.disconnect(_on_cloud_failed)
	WorldNetwork.cloud_ready.connect(_on_cloud_ready, CONNECT_ONE_SHOT)
	WorldNetwork.cloud_connection_failed.connect(_on_cloud_failed, CONNECT_ONE_SHOT)
	var err: int = WorldNetwork.start_cloud(rid)
	if err != OK:
		if WorldNetwork.cloud_ready.is_connected(_on_cloud_ready):
			WorldNetwork.cloud_ready.disconnect(_on_cloud_ready)
		if WorldNetwork.cloud_connection_failed.is_connected(_on_cloud_failed):
			WorldNetwork.cloud_connection_failed.disconnect(_on_cloud_failed)
		_cloud_pending = false
		WorldNetwork.leave_session()
		if err == ERR_UNAUTHORIZED:
			_set_cloud_status("登录已失效，请重新登录。", "warn", false)
			_open_login_overlay(rid)
		else:
			MoeDialogBus.show_dialog("无法连接", "请确认已登录、后端服务可用，并检查房间名是否合法。错误码 %d。" % err)
			_set_cloud_status("连接参数无效", "error", false)
		return
	_cloud_pending = true
	_cloud_wait_timer = get_tree().create_timer(15.0)
	_cloud_wait_timer.timeout.connect(_on_cloud_timeout, CONNECT_ONE_SHOT)


func _on_login_btn_clicked() -> void:
	UiTheme.pulse(login_btn)
	_open_login_overlay("")


func _open_login_overlay(pending_cloud_room: String) -> void:
	if _login_overlay_layer != null and is_instance_valid(_login_overlay_layer):
		return
	_pending_cloud_room = pending_cloud_room.strip_edges()
	var layer := CanvasLayer.new()
	layer.layer = 120
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.5)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(dim)
	var login_inst: Control = LOGIN_SCENE.instantiate()
	login_inst.overlay_mode = true
	login_inst.set_anchors_preset(Control.PRESET_FULL_RECT)
	login_inst.login_success.connect(_on_overlay_login_success, CONNECT_ONE_SHOT)
	login_inst.overlay_closed.connect(_on_login_overlay_closed, CONNECT_ONE_SHOT)
	layer.add_child(login_inst)
	add_child(layer)
	_login_overlay_layer = layer


func _login_overlay_dispose() -> void:
	if _login_overlay_layer != null and is_instance_valid(_login_overlay_layer):
		_login_overlay_layer.queue_free()
	_login_overlay_layer = null


func _on_login_overlay_closed() -> void:
	_pending_cloud_room = ""
	_login_overlay_dispose()


func _on_overlay_login_success() -> void:
	var retry_room := _pending_cloud_room
	_pending_cloud_room = ""
	_login_overlay_dispose()
	_refresh_player_info()
	if not retry_room.is_empty():
		_begin_cloud_connection(retry_room)

func _on_cloud_ready() -> void:
	if not _cloud_pending:
		return
	_cloud_pending = false
	_set_cloud_status("连接成功，准备进入世界。", "success", false)
	if WorldNetwork.cloud_connection_failed.is_connected(_on_cloud_failed):
		WorldNetwork.cloud_connection_failed.disconnect(_on_cloud_failed)
	SceneTransition.transition_to(WORLD_SCENE)


func _on_cloud_failed() -> void:
	if not _cloud_pending:
		return
	_cloud_pending = false
	_set_cloud_status("云端连接失败", "error", false)
	_show_hall_bubble("连接失败", "云端连接失败，请检查网络与后端服务后重试。", false, 2.0, "error")
	if WorldNetwork.cloud_ready.is_connected(_on_cloud_ready):
		WorldNetwork.cloud_ready.disconnect(_on_cloud_ready)
	if WorldNetwork.cloud_connection_failed.is_connected(_on_cloud_failed):
		WorldNetwork.cloud_connection_failed.disconnect(_on_cloud_failed)
	WorldNetwork.leave_session()
	MoeDialogBus.show_dialog("云端连接失败", "无法建立 WebSocket 连接。请确认后端已正确开放 /ws/world，并且反向代理支持 WebSocket 升级。")


func _on_cloud_timeout() -> void:
	if not _cloud_pending:
		return
	_cloud_pending = false
	_set_cloud_status("连接超时，请稍后重试。", "warn", false)
	_show_hall_bubble("连接超时", "长时间未收到服务端欢迎包，请检查网络、Token 与后端状态。", false, 2.0, "warn")
	if WorldNetwork.cloud_ready.is_connected(_on_cloud_ready):
		WorldNetwork.cloud_ready.disconnect(_on_cloud_ready)
	if WorldNetwork.cloud_connection_failed.is_connected(_on_cloud_failed):
		WorldNetwork.cloud_connection_failed.disconnect(_on_cloud_failed)
	WorldNetwork.leave_session()
	MoeDialogBus.show_dialog("云端超时", "长时间未收到服务端欢迎包，请检查网络、Token 与后端服务。")
func _on_recent_clicked() -> void:
	UiTheme.pulse(recent_btn)
	var uname := _saved_username()
	if uname.is_empty():
		uname = "萌新旅者"
	var room := cloud_room_edit.text.strip_edges()
	if room.is_empty():
		room = "default"
	var mins: int = int(floor(float(_online_time_seconds) / 60.0))
	_open_info_panel(
		"最近访问",
		"玩家：%s\n本次在线：%d 分钟\n推荐联机房间：%s\n最近路线：大厅 / 大世界 / 试炼" % [uname, mins, room],
	)


func _on_friends_clicked() -> void:
	UiTheme.pulse(friends_btn)
	var invite := _build_invite_code()
	_open_info_panel(
		"好友与组队",
		"邀请码：%s\n和好友输入同一个联机房间名即可会合。\n示例：输入 party_%s 后一起进入云端世界。" % [invite, invite],
	)


func _on_settings_clicked() -> void:
	UiTheme.pulse(settings_btn)
	GameAudio.ui_click()
	if is_instance_valid(settings_overlay) and settings_overlay.has_method("open_panel"):
		settings_overlay.call("open_panel")


func _on_notice_clicked() -> void:
	UiTheme.pulse(notice_btn)
	_open_info_panel(
		"世界观与版本公告",
		"【世界背景】\n%s\n\n【当前版本重点】\n- 优先完成大厅、个人中心与主线入口的首轮优化\n- 云端联机入口保留调试状态，便于联调后端数据\n- 成长面板继续作为后续迭代重点" % STORY_BRIEF,
	)


func _on_profile_clicked() -> void:
	UiTheme.pulse(profile_btn)
	GameAudio.ui_click()
	SceneTransition.transition_to("res://Scenes/screens/ProfileScene.tscn")


func _on_growth_clicked() -> void:
	UiTheme.pulse(growth_btn)
	GameAudio.ui_click()
	if character_build_overlay.has_method("open_panel"):
		character_build_overlay.open_panel()


func _on_logout_clicked() -> void:
	if is_instance_valid(online_time_label):
		online_time_label.text = "在线: 0 分钟"
	WorldNetwork.leave_session()
	UserStorage.clear_runtime_session()
	UserStorage.clear_session_file()
	_online_time_seconds = 0
	_refresh_player_info()


func _saved_username() -> String:
	return str(UserStorage.get_current_user().get("username", "")).strip_edges()


func _build_invite_code() -> String:
	var user := UserStorage.get_current_user()
	if user.is_empty():
		return "MOE777"
	var uid := str(user.get("id", "")).strip_edges()
	if uid.is_empty():
		uid = str(user.get("moe_no", "")).strip_edges()
	if uid.is_empty():
		uid = "777"
	return "MOE%s" % uid


func _setup_avatar_texture_node() -> void:
	if is_instance_valid(_avatar_texture_rect):
		return
	if not is_instance_valid(avatar_circle):
		return
	avatar_circle.clip_contents = true
	_avatar_texture_rect = TextureRect.new()
	_avatar_texture_rect.name = "AvatarTexture"
	_avatar_texture_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_avatar_texture_rect.offset_left = 2
	_avatar_texture_rect.offset_top = 2
	_avatar_texture_rect.offset_right = -2
	_avatar_texture_rect.offset_bottom = -2
	# 大厅头像与个人中心保持一致：完整显示，不裁切。
	_avatar_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_avatar_texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_avatar_texture_rect.visible = false
	avatar_circle.add_child(_avatar_texture_rect)
	avatar_circle.move_child(_avatar_texture_rect, 0)


func _extract_avatar_url_from_user(user_dict: Dictionary) -> String:
	for key in ["avatar", "avatar_url", "head_img", "headimg", "portrait"]:
		var raw := str(user_dict.get(key, "")).strip_edges()
		if not raw.is_empty():
			return raw
	return ""


func _refresh_hall_avatar(raw_url: String) -> void:
	var final_url := _resolve_avatar_url(raw_url)
	if final_url.is_empty():
		_show_hall_default_avatar()
		return
	_request_hall_avatar(final_url)


func _show_hall_default_avatar() -> void:
	## 与个人中心一致：无云端头像时显示当前职业立绘（取上半身做圆形头像）
	var tex: Texture2D = load(CharacterBuild.class_portrait_path())
	if tex != null and is_instance_valid(_avatar_texture_rect):
		var at := AtlasTexture.new()
		at.atlas = tex
		var side: float = minf(tex.get_width(), tex.get_height() * 0.62)
		at.region = Rect2(tex.get_width() * 0.5 - side * 0.5, 0, side, side)
		if is_instance_valid(avatar_initial):
			avatar_initial.visible = false
		_avatar_texture_rect.texture = at
		_avatar_texture_rect.visible = true
		return
	if is_instance_valid(avatar_initial):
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
	if trimmed.begins_with("/"):
		return origin + trimmed
	return origin + "/" + trimmed


func _request_hall_avatar(url: String) -> void:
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
			_show_hall_default_avatar()
			return
		var image := Image.new()
		# 先尝试 JPG，再回退到 PNG 和 WEBP，避免头像格式不一致导致失败。
		var err := image.load_jpg_from_buffer(body)
		if err != OK:
			err = image.load_png_from_buffer(body)
		if err != OK:
			err = image.load_webp_from_buffer(body)
		if err != OK:
			_show_hall_default_avatar()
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
		_show_hall_default_avatar()


func _setup_bubble_layer() -> void:
	if is_instance_valid(_bubble_layer):
		return
	_bubble_layer = CanvasLayer.new()
	_bubble_layer.layer = 90
	add_child(_bubble_layer)


func _setup_info_panel_layer() -> void:
	if is_instance_valid(_info_layer):
		return
	_info_layer = CanvasLayer.new()
	_info_layer.layer = 110
	add_child(_info_layer)
	_info_dim = ColorRect.new()
	_info_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_info_dim.color = Color(0.02, 0.02, 0.05, 0.50)
	_info_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_info_dim.visible = false
	_info_dim.gui_input.connect(_on_info_dim_gui_input)
	_info_layer.add_child(_info_dim)
	_info_panel = PanelContainer.new()
	_info_panel.name = "HallInfoPanel"
	_info_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_info_panel.visible = false
	_info_panel.add_theme_stylebox_override("panel", UiTheme.modern_glass_card(22, 0.94))
	_info_layer.add_child(_info_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 16)
	_info_panel.add_child(margin)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vb.add_child(header)
	_info_title_label = Label.new()
	_info_title_label.text = "淇℃伅"
	_info_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info_title_label.add_theme_font_size_override("font_size", 24)
	_info_title_label.add_theme_color_override("font_color", Color(0.98, 0.94, 1.0, 1.0))
	header.add_child(_info_title_label)
	var close_btn := Button.new()
	close_btn.text = "鍏抽棴"
	close_btn.custom_minimum_size = Vector2(92, 38)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(_hide_info_panel)
	header.add_child(close_btn)
	vb.add_child(HSeparator.new())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	_info_body_label = RichTextLabel.new()
	_info_body_label.bbcode_enabled = false
	_info_body_label.fit_content = false
	_info_body_label.scroll_active = false
	_info_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_body_label.add_theme_font_size_override("normal_font_size", 16)
	_info_body_label.add_theme_color_override("default_color", Color(0.90, 0.86, 0.96, 0.97))
	scroll.add_child(_info_body_label)
	_layout_info_panel()


func _layout_info_panel() -> void:
	if not is_instance_valid(_info_panel):
		return
	var screen_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_w: float = clampf(screen_size.x * (0.88 if _is_mobile else 0.58), 340.0, 820.0)
	var panel_h: float = clampf(screen_size.y * (0.72 if _is_mobile else 0.62), 260.0, 560.0)
	_info_panel.set_anchors_preset(Control.PRESET_CENTER)
	_info_panel.offset_left = -panel_w * 0.5
	_info_panel.offset_right = panel_w * 0.5
	_info_panel.offset_top = -panel_h * 0.5
	_info_panel.offset_bottom = panel_h * 0.5


func _open_info_panel(title: String, content: String) -> void:
	if not is_instance_valid(_info_panel):
		_setup_info_panel_layer()
	_info_title_label.text = title
	_info_body_label.text = content
	_info_dim.visible = true
	_info_panel.visible = true


func _hide_info_panel() -> void:
	if is_instance_valid(_info_dim):
		_info_dim.visible = false
	if is_instance_valid(_info_panel):
		_info_panel.visible = false


func _on_info_dim_gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		_hide_info_panel()


func _show_hall_bubble(title: String, message: String, show_progress: bool = false, hold_sec: float = 2.8, bubble_type: String = "info") -> void:
	if _bubble_queue.size() >= HALL_BUBBLE_QUEUE_LIMIT:
		_bubble_queue.pop_front()
	_bubble_queue.append({
		"title": title,
		"message": message,
		"show_progress": show_progress,
		"hold_sec": hold_sec,
		"type": bubble_type
	})
	_try_show_next_bubble()


func _try_show_next_bubble() -> void:
	if _bubble_showing or _bubble_queue.is_empty():
		return
	_bubble_showing = true
	var item: Dictionary = _bubble_queue.pop_front()
	if not is_instance_valid(_bubble_layer):
		_setup_bubble_layer()
	var bubble := PanelContainer.new()
	bubble.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bubble.offset_left = -420.0
	bubble.offset_top = 94.0
	bubble.offset_right = -20.0
	bubble.offset_bottom = 260.0
	bubble.modulate.a = 0.0
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var typ := str(item.get("type", "info"))
	var style := UiTheme.modern_glass_card(18, 0.96)
	style.border_color = _bubble_accent_color(typ)
	style.set_border_width_all(2)
	bubble.add_theme_stylebox_override("panel", style)
	_bubble_layer.add_child(bubble)
	bubble.z_index = 220
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_child(vb)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(header)
	var icon := Label.new()
	icon.text = _bubble_type_icon(typ)
	icon.add_theme_font_size_override("font_size", 18)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(icon)
	var t := Label.new()
	t.text = str(item.get("title", "閫氱煡"))
	t.add_theme_font_size_override("font_size", 20)
	t.add_theme_color_override("font_color", Color(0.98, 0.95, 1.0, 1.0))
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(t)
	var m := Label.new()
	m.text = str(item.get("message", ""))
	m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	m.add_theme_font_size_override("font_size", 14)
	m.add_theme_color_override("font_color", Color(0.88, 0.84, 0.95, 0.96))
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(m)
	if bool(item.get("show_progress", false)):
		var pb := ProgressBar.new()
		pb.min_value = 0.0
		pb.max_value = 100.0
		pb.value = 20.0
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(360.0, 12.0)
		pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(pb)
		var tw_pb := create_tween().set_loops()
		tw_pb.tween_property(pb, "value", 86.0, 0.55)
		tw_pb.tween_property(pb, "value", 34.0, 0.55)
		pb.set_meta("loop_tw", tw_pb)
	var tw := create_tween()
	tw.tween_property(bubble, "offset_top", 84.0, 0.18).from(116.0)
	tw.parallel().tween_property(bubble, "modulate:a", 1.0, 0.18)
	tw.tween_interval(float(item.get("hold_sec", 2.8)))
	tw.tween_property(bubble, "modulate:a", 0.0, 0.22)
	tw.tween_callback(func() -> void:
		if is_instance_valid(bubble):
			for c in bubble.get_children():
				if c is VBoxContainer:
					for cc in (c as VBoxContainer).get_children():
						if cc is ProgressBar and cc.has_meta("loop_tw"):
							var loop_tw: Variant = cc.get_meta("loop_tw")
							if loop_tw is Tween and (loop_tw as Tween).is_valid():
								(loop_tw as Tween).kill()
			bubble.queue_free()
		_bubble_showing = false
		_try_show_next_bubble()
	)


func _bubble_type_icon(t: String) -> String:
	match t:
		"success":
			return "+"
		"warn":
			return "!"
		"error":
			return "x"
		"social":
			return "@"
		"notice":
			return "*"
		"progress":
			return ">"
		_:
			return "i"


func _bubble_accent_color(t: String) -> Color:
	match t:
		"success":
			return Color(0.31, 0.85, 0.60, 0.88)
		"warn":
			return Color(0.98, 0.74, 0.34, 0.88)
		"error":
			return Color(0.98, 0.42, 0.42, 0.9)
		"social":
			return Color(0.40, 0.72, 1.0, 0.88)
		"notice":
			return Color(0.85, 0.58, 1.0, 0.88)
		"progress":
			return Color(0.39, 0.84, 1.0, 0.88)
		"idle":
			return Color(0.66, 0.74, 0.92, 0.82)
		_:
			return Color(0.63, 0.37, 0.88, 0.84)


func _setup_cloud_status_panel() -> void:
	if not is_instance_valid(cloud_card_content):
		return
	if is_instance_valid(_cloud_status_panel):
		return
	_cloud_status_panel = PanelContainer.new()
	_cloud_status_panel.name = "CloudStatusPanel"
	_cloud_status_panel.custom_minimum_size = Vector2(0.0, 50.0)
	_cloud_status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.11, 0.21, 0.70)
	style.border_color = Color(0.40, 0.72, 1.0, 0.42)
	style.set_border_width_all(1)
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_left = 14
	style.corner_radius_bottom_right = 14
	style.content_margin_left = 10
	style.content_margin_top = 8
	style.content_margin_right = 10
	style.content_margin_bottom = 8
	_cloud_status_panel.add_theme_stylebox_override("panel", style)
	cloud_card_content.add_child(_cloud_status_panel)
	cloud_card_content.move_child(_cloud_status_panel, maxi(0, cloud_card_content.get_child_count() - 2))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(header)
	_cloud_status_icon = Label.new()
	_cloud_status_icon.text = _cloud_status_icon_text("idle")
	_cloud_status_icon.add_theme_font_size_override("font_size", 15)
	_cloud_status_icon.add_theme_color_override("font_color", Color(0.75, 0.84, 0.98, 0.94))
	_cloud_status_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_cloud_status_icon)
	_cloud_status_label = Label.new()
	_cloud_status_label.text = "待连接：输入房间即可联机。"
	_cloud_status_label.add_theme_font_size_override("font_size", 13)
	_cloud_status_label.add_theme_color_override("font_color", Color(0.88, 0.93, 1.0, 0.94))
	_cloud_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cloud_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_cloud_status_label)
	_cloud_status_bar = ProgressBar.new()
	_cloud_status_bar.min_value = 0.0
	_cloud_status_bar.max_value = 100.0
	_cloud_status_bar.value = 0.0
	_cloud_status_bar.show_percentage = false
	_cloud_status_bar.custom_minimum_size = Vector2(0.0, 8.0)
	_cloud_status_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_cloud_status_bar)
	_cloud_status_panel.add_child(box)
	_set_cloud_status("待连接：输入房间即可联机。", "idle", false)


func _set_cloud_status(status: String, state: String, show_progress: bool) -> void:
	if not is_instance_valid(_cloud_status_panel):
		return
	if is_instance_valid(_cloud_status_label):
		_cloud_status_label.text = status
	if is_instance_valid(_cloud_status_icon):
		_cloud_status_icon.text = _cloud_status_icon_text(state)
		_cloud_status_icon.add_theme_color_override("font_color", _bubble_accent_color(state))
	var sb := _cloud_status_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.border_color = _bubble_accent_color(state).lerp(Color(1, 1, 1, 0.2), 0.28)
	if is_instance_valid(_cloud_status_bar):
		_cloud_status_bar.visible = show_progress
		if show_progress:
			_cloud_status_bar.value = 16.0
			if is_instance_valid(_cloud_status_loop):
				_cloud_status_loop.kill()
			_cloud_status_loop = create_tween().set_loops()
			_cloud_status_loop.tween_property(_cloud_status_bar, "value", 84.0, 0.52)
			_cloud_status_loop.tween_property(_cloud_status_bar, "value", 28.0, 0.52)
		else:
			if is_instance_valid(_cloud_status_loop):
				_cloud_status_loop.kill()
			_cloud_status_loop = null
			_cloud_status_bar.value = 0.0


func _cloud_status_icon_text(state: String) -> String:
	match state:
		"success":
			return "+"
		"warn":
			return "!"
		"error":
			return "x"
		"progress":
			return ">"
		"idle":
			return "."
		_:
			return "-"
