extends RefCounted
class_name WorldHud

## 世界 HUD 构件：顶栏布局 / 主题样式 / 连击面板 / 战斗血条 / 确认弹窗 / 战败面板。
##
## 只做「建节点 + 套样式 + 算布局」，不读玩法状态；数值刷新（连击、血量、提示文案）
## 仍由 world_scene 负责。节点引用由场景注入，弹窗挂在 host 上。

const TOPBAR_ICON_SIZE := 32
const UiTheme := preload("res://Scripts/meta/ui_theme.gd")
const ICON_BACK_PATH := "res://Assets/ui/icons/topbar_back.svg"
const ICON_EXIT_PATH := "res://Assets/ui/icons/topbar_exit.svg"
const ICON_GROWTH_PATH := "res://Assets/ui/icons/topbar_growth.svg"
const ICON_BACKPACK_PATH := "res://Assets/ui/backpack.webp"
const ICON_SHOP_PATH := "res://Assets/ui/icons/topbar_shop.svg"
const ICON_MAP_PATH := "res://Assets/ui/icons/topbar_map.svg"

var host: Node
var ui_root: CanvasLayer
var is_cloud: Callable = Callable()
## 需要回避的浮层矩形（例如左上角的聊天入口按钮），避免连击面板压上去
var avoid_rects: Callable = Callable()

## 顶栏与角落控件（场景的 @onready 节点）
var top_bar: Panel
var back_btn: Button
var exit_game_btn: Button
var growth_btn: Button
var backpack_btn: Button
var shop_btn: Button
var map_btn: Button
var codex_btn: Button
var nickname_label: Label
var online_label: Label
var hint_label: Label
var combat_label: Label
var hud_clock_label: Label
var radar_minimap: Control

## 运行中创建的节点
var region_label: Label
var combat_hp_bar: ProgressBar
var combat_hp_fill_style: StyleBoxFlat
var combo_hud: PanelContainer
var combo_grade_label: Label
var combo_count_label: Label
var combo_total_label: Label
var combo_bar: ProgressBar
var combo_break_label: Label


## 顶栏里的战斗血条（创建后由场景同步到自己的字段）
func build_combat_hp_bar() -> void:
	if not is_instance_valid(top_bar) or is_instance_valid(combat_hp_bar):
		return
	combat_hp_bar = ProgressBar.new()
	combat_hp_bar.name = "CombatHpBar"
	combat_hp_bar.show_percentage = false
	combat_hp_bar.min_value = 0.0
	combat_hp_bar.max_value = 100.0
	combat_hp_bar.value = 100.0
	combat_hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combat_hp_bar.z_index = 1
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.14, 0.10, 0.20, 0.88)
	bg.corner_radius_top_left = 8
	bg.corner_radius_top_right = 8
	bg.corner_radius_bottom_left = 8
	bg.corner_radius_bottom_right = 8
	bg.set_border_width_all(1)
	bg.border_color = Color(0.42, 0.30, 0.56, 0.8)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.97, 0.35, 0.45, 0.95)
	fill.corner_radius_top_left = 7
	fill.corner_radius_top_right = 7
	fill.corner_radius_bottom_left = 7
	fill.corner_radius_bottom_right = 7
	combat_hp_bar.add_theme_stylebox_override("background", bg)
	combat_hp_bar.add_theme_stylebox_override("fill", fill)
	combat_hp_fill_style = fill
	top_bar.add_child(combat_hp_bar)


## 左上连击面板（固定放在 TopBar 下方）
## 紧凑版：一行「COMBO 大字 + 右上等级/击败徽标」，进度条贴底，中断提示按需出现。
func build_combo_hud() -> void:
	if not is_instance_valid(ui_root) or is_instance_valid(combo_hud):
		return
	var hud := PanelContainer.new()
	hud.name = "ComboHud"
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_theme_stylebox_override("panel", UiTheme.modern_glass_card(14, 0.93))
	ui_root.add_child(hud)
	combo_hud = hud

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 10)
	hud.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	margin.add_child(vb)

	## 第一行：COMBO 前缀 + 大数字 + 右侧徽标（等级 / 击败总数）
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	vb.add_child(head)

	var prefix := Label.new()
	prefix.text = "COMBO"
	prefix.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	prefix.add_theme_font_size_override("font_size", 11)
	prefix.add_theme_color_override("font_color", Color8(150, 176, 205))
	head.add_child(prefix)

	var combo := Label.new()
	combo.text = "x0"
	combo.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	combo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	combo.add_theme_font_size_override("font_size", 34)
	combo.add_theme_color_override("font_color", Color8(240, 248, 255))
	head.add_child(combo)
	combo_count_label = combo

	var badge := VBoxContainer.new()
	badge.add_theme_constant_override("separation", 0)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(badge)

	var grade := Label.new()
	grade.text = "B"
	grade.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	grade.add_theme_font_size_override("font_size", 20)
	grade.add_theme_color_override("font_color", Color8(148, 210, 255))
	badge.add_child(grade)
	combo_grade_label = grade

	var total := Label.new()
	total.text = "击败 0"
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	total.add_theme_font_size_override("font_size", 11)
	total.add_theme_color_override("font_color", Color8(160, 176, 196))
	badge.add_child(total)
	combo_total_label = total

	## 进度条贴底：细条，剩余连击窗口
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0.0, 5.0)
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = 0.0
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.14, 0.25, 0.9)
	bg.corner_radius_top_left = 3
	bg.corner_radius_top_right = 3
	bg.corner_radius_bottom_left = 3
	bg.corner_radius_bottom_right = 3
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color8(105, 213, 255)
	fill.corner_radius_top_left = 3
	fill.corner_radius_top_right = 3
	fill.corner_radius_bottom_left = 3
	fill.corner_radius_bottom_right = 3
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	vb.add_child(bar)
	combo_bar = bar

	## 中断提示：平时不占高度（visible=false 时 VBox 不计入布局）
	var break_label := Label.new()
	break_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	break_label.text = "连击中断"
	break_label.visible = false
	break_label.modulate.a = 0.0
	break_label.add_theme_font_size_override("font_size", 13)
	break_label.add_theme_color_override("font_color", Color8(255, 140, 140))
	vb.add_child(break_label)
	combo_break_label = break_label


func layout_combo_hud() -> void:
	if not is_instance_valid(combo_hud) or not is_instance_valid(top_bar):
		return
	var vp: Vector2 = host.get_viewport().get_visible_rect().size
	## 紧凑版：比旧版矮，横向按比例收窄，避免压住画面中心
	var w: float = clampf(vp.x * 0.17, 200.0, 288.0)
	var h: float = clampf(vp.y * 0.10, 92.0, 118.0)
	var pad: float = clampf(vp.x * 0.014, 10.0, 24.0)
	var top_y: float = maxf(10.0, top_bar.offset_bottom + 12.0)
	## 若左上角有别的浮层（聊天入口按钮）正好压在这个位置，就整体下移到它下方
	if avoid_rects.is_valid():
		var blocked: Array = avoid_rects.call()
		for r_any in blocked:
			var r: Rect2 = r_any
			if r.size.x <= 0.0 or r.size.y <= 0.0:
				continue
			var self_rect := Rect2(Vector2(pad, top_y), Vector2(w, h))
			if self_rect.intersects(r):
				top_y = maxf(top_y, r.end.y + 8.0)
	## 固定放在左上（TopBar 下方），避开右上小地图/时钟区域。
	combo_hud.offset_left = pad
	combo_hud.offset_right = pad + w
	combo_hud.offset_top = top_y
	combo_hud.offset_bottom = top_y + h


## 顶栏主题 + 文案字号 + 图标（云端房间文案由场景另行设置）
func style_top_bar() -> void:
	if not is_instance_valid(top_bar):
		return
	## 顶栏面板 — 深色半透明 + 底部圆角
	top_bar.add_theme_stylebox_override("panel", UiTheme.modern_hud_bar_bottom_round())

	var theme_obj := Theme.new()
	theme_obj.set_stylebox("normal", "Button", UiTheme.modern_primary_button_normal(20))
	theme_obj.set_stylebox("hover", "Button", UiTheme.modern_primary_button_hover(20))
	theme_obj.set_stylebox("pressed", "Button", UiTheme.modern_primary_button_pressed(20))
	theme_obj.set_color("font_color", "Button", UiTheme.Colors.TEXT_LIGHT)
	theme_obj.set_color("font_color", "Label", UiTheme.Colors.TEXT_MAIN)
	top_bar.theme = theme_obj

	nickname_label.add_theme_font_size_override("font_size", 20)
	nickname_label.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)

	online_label.add_theme_font_size_override("font_size", 18)
	online_label.add_theme_color_override("font_color", UiTheme.Colors.XP_GREEN)

	hint_label.add_theme_font_size_override("font_size", 13)
	hint_label.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
	ensure_region_label()

	style_header_action_btn(growth_btn)
	style_header_action_btn(backpack_btn)
	style_header_action_btn(shop_btn)
	style_header_action_btn(map_btn)
	style_header_action_btn(back_btn)
	style_header_action_btn(exit_game_btn)
	apply_header_icon_button(back_btn, ICON_BACK_PATH, "返回大厅")
	apply_header_icon_button(exit_game_btn, ICON_EXIT_PATH, "退出游戏")
	apply_header_icon_button(growth_btn, ICON_GROWTH_PATH, "成长")
	apply_header_icon_button(backpack_btn, ICON_BACKPACK_PATH, "背包")
	apply_header_icon_button(shop_btn, ICON_SHOP_PATH, "商店")
	apply_header_icon_button(map_btn, ICON_MAP_PATH, "地图")


## 顶栏中的区域名标签（只建一次，文案由场景刷新）
func ensure_region_label() -> Label:
	if is_instance_valid(region_label):
		return region_label
	if not is_instance_valid(top_bar):
		return null
	region_label = Label.new()
	region_label.name = "RegionLabel"
	region_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	region_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	region_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	region_label.add_theme_font_size_override("font_size", 14)
	region_label.add_theme_color_override("font_color", Color8(255, 235, 170))
	region_label.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.14, 0.86))
	region_label.add_theme_constant_override("outline_size", 2)
	top_bar.add_child(region_label)
	return region_label


func style_header_action_btn(b: Button) -> void:
	if not is_instance_valid(b):
		return
	var d := 14
	b.add_theme_color_override("font_color", UiTheme.Colors.TEXT_LIGHT)
	b.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.1, 0.6))
	b.add_theme_constant_override("outline_size", 2)
	b.add_theme_stylebox_override("normal", compact_pill_button_style(Color(0.32, 0.18, 0.52, 0.82), d))
	b.add_theme_stylebox_override("hover", compact_pill_button_style(Color(0.50, 0.30, 0.72, 0.92), d))
	b.add_theme_stylebox_override("pressed", compact_pill_button_style(Color(0.20, 0.10, 0.36, 0.90), d))


func compact_pill_button_style(bg: Color, r: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.corner_radius_top_left = r
	s.corner_radius_top_right = r
	s.corner_radius_bottom_left = r
	s.corner_radius_bottom_right = r
	s.content_margin_left = 6
	s.content_margin_top = 6
	s.content_margin_right = 6
	s.content_margin_bottom = 6
	return s


func apply_header_icon_button(btn: Button, icon_path: String, fallback_text: String) -> void:
	if not is_instance_valid(btn):
		return
	var tex: Texture2D = scaled_ui_icon(load_texture_safe(icon_path), TOPBAR_ICON_SIZE)
	if tex != null:
		btn.icon = tex
		btn.expand_icon = false
		btn.text = ""
	else:
		btn.icon = null
		btn.text = fallback_text


func load_texture_safe(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	if res is Texture2D:
		return res as Texture2D
	return null


func scaled_ui_icon(src: Texture2D, target_px: int) -> Texture2D:
	if src == null:
		return null
	var img: Image = src.get_image()
	if img == null:
		return src
	var w: int = img.get_width()
	var h: int = img.get_height()
	if w <= 0 or h <= 0:
		return src
	if w == target_px and h == target_px:
		return src
	img.resize(target_px, target_px, Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)


## 顶栏一行式布局：按钮左排、昵称右排、中间塞战斗/在线/区域/提示
func layout_top_bar(vp: Vector2) -> void:
	var W: float = vp.x
	if W < 8.0 or not is_instance_valid(top_bar):
		return
	var bar_h: float = clampf(52.0 + W * 0.011, 50.0, 78.0)
	top_bar.offset_bottom = bar_h
	var pad: float = clampf(8.0 + W * 0.008, 6.0, 22.0)
	var g: float = maxf(4.0, W * 0.004)
	var btn_h: float = clampf(bar_h - 16.0, 38.0, 60.0)
	var y0: float = (bar_h - btn_h) * 0.5
	var btn_w: float = clampf(114.0 * minf(W / 1280.0, 1.0), 82.0, 140.0)
	var tool_w: float = clampf(46.0 + W * 0.010, 44.0, 66.0)
	var compact := W < 1080.0
	var ultra_compact := W < 820.0
	var cloud: bool = bool(is_cloud.call())
	if is_instance_valid(exit_game_btn):
		exit_game_btn.visible = W >= 860.0 or not cloud
	if is_instance_valid(online_label):
		online_label.visible = W >= 760.0
	if is_instance_valid(nickname_label):
		nickname_label.visible = W >= 900.0
	if is_instance_valid(hint_label):
		hint_label.visible = W >= 1160.0 and not ultra_compact
	if is_instance_valid(region_label):
		region_label.visible = W >= 1040.0
	var x: float = pad
	if back_btn.visible:
		place(back_btn, x, y0, btn_w, btn_h)
		x = back_btn.offset_right + g
	if exit_game_btn.visible:
		place(exit_game_btn, x, y0, btn_w, btn_h)
		x = exit_game_btn.offset_right + g
	var bag_w: float = tool_w
	if growth_btn.visible:
		place(growth_btn, x, y0, bag_w, btn_h)
		x = growth_btn.offset_right + g
	if backpack_btn.visible:
		place(backpack_btn, x, y0, bag_w, btn_h)
		x = backpack_btn.offset_right + g
	if shop_btn.visible:
		place(shop_btn, x, y0, bag_w, btn_h)
		x = shop_btn.offset_right + g
	if map_btn.visible:
		place(map_btn, x, y0, bag_w, btn_h)
		x = map_btn.offset_right + g
	if is_instance_valid(codex_btn):
		codex_btn.visible = not cloud
		if codex_btn.visible:
			place(codex_btn, x, y0, bag_w, btn_h)
			x = codex_btn.offset_right + g
	var nick_w: float = clampf(88.0 + W * 0.045, 70.0, 180.0)
	nickname_label.offset_top = y0 + 2.0
	nickname_label.offset_bottom = bar_h - (y0 + 2.0)
	nickname_label.offset_right = W - pad
	nickname_label.offset_left = nickname_label.offset_right - nick_w
	var mid_end: float = nickname_label.offset_left - g
	var combat_w: float = clampf(W * 0.11, 92.0, 180.0)
	combat_label.offset_left = x
	combat_label.offset_right = x + combat_w
	combat_label.offset_top = y0 + 2.0
	combat_label.offset_bottom = bar_h - (y0 + 2.0)
	if is_instance_valid(combat_hp_bar):
		combat_hp_bar.offset_left = combat_label.offset_left
		combat_hp_bar.offset_right = combat_label.offset_right
		combat_hp_bar.offset_top = combat_label.offset_bottom - 10.0
		combat_hp_bar.offset_bottom = combat_label.offset_bottom - 2.0
	x = combat_label.offset_right + g
	var on_w: float = clampf(W * 0.085, 72.0, 132.0)
	online_label.offset_left = x
	online_label.offset_right = x + on_w
	online_label.offset_top = y0 + 2.0
	online_label.offset_bottom = bar_h - (y0 + 2.0)
	x = online_label.offset_right + g
	if is_instance_valid(region_label):
		var region_w: float = clampf(W * 0.10, 92.0, 160.0)
		region_label.offset_left = x
		region_label.offset_right = x + region_w
		region_label.offset_top = y0 + 2.0
		region_label.offset_bottom = bar_h - (y0 + 2.0)
		x = region_label.offset_right + g
	hint_label.offset_left = x
	hint_label.offset_right = maxf(x + 48.0, mid_end)
	hint_label.offset_top = y0 + 4.0
	hint_label.offset_bottom = bar_h - (y0 + 4.0)
	hint_label.visible = hint_label.visible and hint_label.offset_right - hint_label.offset_left >= 56.0
	var fs: float = UiTheme.responsive_ui_font_scale(vp)
	combat_label.add_theme_font_size_override("font_size", int(17 * fs))
	online_label.add_theme_font_size_override("font_size", int(16 * fs))
	if is_instance_valid(region_label):
		region_label.add_theme_font_size_override("font_size", int(14 * fs))
	hint_label.add_theme_font_size_override("font_size", int(12 * fs))
	nickname_label.add_theme_font_size_override("font_size", int((17 if compact else 18) * fs))
	back_btn.add_theme_font_size_override("font_size", int(16 * fs))
	exit_game_btn.add_theme_font_size_override("font_size", int(16 * fs))
	growth_btn.add_theme_font_size_override("font_size", int(14 * fs))
	backpack_btn.add_theme_font_size_override("font_size", int(14 * fs))
	shop_btn.add_theme_font_size_override("font_size", int(14 * fs))
	map_btn.add_theme_font_size_override("font_size", int(14 * fs))
	if is_instance_valid(codex_btn):
		codex_btn.add_theme_font_size_override("font_size", int(14 * fs))
	layout_corner_widgets(vp, bar_h, pad)
	layout_combo_hud()


## 右上角的时钟 + 雷达小地图
func layout_corner_widgets(vp: Vector2, bar_h: float, pad: float) -> void:
	var fs: float = UiTheme.responsive_ui_font_scale(vp)
	var right_pad: float = clampf(pad + 4.0, 12.0, 28.0)
	var stack_gap: float = clampf(vp.x * 0.005, 8.0, 16.0)
	var radar_size: float = clampf(minf(vp.x, vp.y) * 0.18, 104.0, 168.0)
	if vp.x < 560.0:
		radar_size = clampf(minf(vp.x, vp.y) * 0.22, 96.0, 128.0)
	var clock_h: float = clampf(24.0 + fs * 6.0, 24.0, 34.0)
	var clock_w: float = maxf(radar_size, clampf(vp.x * 0.18, 172.0, 280.0))
	var stack_top: float = bar_h + stack_gap
	if is_instance_valid(hud_clock_label):
		hud_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		hud_clock_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hud_clock_label.offset_left = -right_pad - clock_w
		hud_clock_label.offset_right = -right_pad
		hud_clock_label.offset_top = stack_top
		hud_clock_label.offset_bottom = stack_top + clock_h
		hud_clock_label.add_theme_font_size_override("font_size", int(13 * fs))
	if is_instance_valid(radar_minimap):
		radar_minimap.offset_left = -right_pad - radar_size
		radar_minimap.offset_right = -right_pad
		radar_minimap.offset_top = stack_top + clock_h + stack_gap
		radar_minimap.offset_bottom = radar_minimap.offset_top + radar_size


func place(c: Control, x: float, y: float, w: float, h: float) -> void:
	c.offset_left = x
	c.offset_top = y
	c.offset_right = x + w
	c.offset_bottom = y + h


## 通用确认弹窗（退出/返回大厅等），按钮回调由调用方给
func show_exit_confirm(title: String, body: String, confirm_callback: Callable, cancel_callback: Callable = Callable()) -> void:
	GameAudio.ui_click()
	var cl := CanvasLayer.new()
	cl.layer = 80
	host.add_child(cl)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.52)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	cl.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.13, 0.09, 0.20, 0.97)
	ps.corner_radius_top_left = 20
	ps.corner_radius_top_right = 20
	ps.corner_radius_bottom_left = 20
	ps.corner_radius_bottom_right = 20
	ps.border_color = Color(0.50, 0.30, 0.72, 0.85)
	ps.set_border_width_all(2)
	ps.content_margin_left = 32
	ps.content_margin_right = 32
	ps.content_margin_top = 28
	ps.content_margin_bottom = 28
	panel.add_theme_stylebox_override("panel", ps)
	panel.custom_minimum_size = Vector2(320, 0)
	cl.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)

	var title_lbl := Label.new()
	title_lbl.text = title
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 20)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.96))
	vbox.add_child(title_lbl)

	var body_lbl := Label.new()
	body_lbl.text = body
	body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_lbl.add_theme_font_size_override("font_size", 15)
	body_lbl.add_theme_color_override("font_color", Color(0.85, 0.80, 0.90, 0.90))
	vbox.add_child(body_lbl)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)

	var cancel_btn := Button.new()
	cancel_btn.text = "取消"
	cancel_btn.custom_minimum_size = Vector2(110, 44)
	cancel_btn.focus_mode = Control.FOCUS_NONE
	var cs := StyleBoxFlat.new()
	cs.bg_color = Color(0.28, 0.22, 0.38, 0.90)
	cs.corner_radius_top_left = 14
	cs.corner_radius_top_right = 14
	cs.corner_radius_bottom_left = 14
	cs.corner_radius_bottom_right = 14
	cancel_btn.add_theme_stylebox_override("normal", cs)
	cancel_btn.add_theme_stylebox_override("hover", cs)
	cancel_btn.add_theme_stylebox_override("pressed", cs)
	cancel_btn.add_theme_color_override("font_color", Color.WHITE)
	cancel_btn.add_theme_font_size_override("font_size", 16)
	hbox.add_child(cancel_btn)

	var ok_btn := Button.new()
	ok_btn.text = "确定"
	ok_btn.custom_minimum_size = Vector2(110, 44)
	ok_btn.focus_mode = Control.FOCUS_NONE
	var os := StyleBoxFlat.new()
	os.bg_color = Color(0.72, 0.22, 0.30, 0.95)
	os.corner_radius_top_left = 14
	os.corner_radius_top_right = 14
	os.corner_radius_bottom_left = 14
	os.corner_radius_bottom_right = 14
	ok_btn.add_theme_stylebox_override("normal", os)
	ok_btn.add_theme_stylebox_override("hover", os)
	ok_btn.add_theme_stylebox_override("pressed", os)
	ok_btn.add_theme_color_override("font_color", Color.WHITE)
	ok_btn.add_theme_font_size_override("font_size", 16)
	hbox.add_child(ok_btn)

	cancel_btn.pressed.connect(func() -> void:
		GameAudio.ui_click()
		cl.queue_free()
		if cancel_callback.is_valid():
			cancel_callback.call()
	)
	ok_btn.pressed.connect(func() -> void:
		GameAudio.ui_confirm()
		cl.queue_free()
		confirm_callback.call()
	)


## 倒地结算面板：返回新建的 CanvasLayer，由场景保存以便恢复时销毁
func show_defeat_panel(recover_cb: Callable, hall_cb: Callable) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 110
	host.add_child(layer)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.035, 0.043, 0.051, 0.74)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(dim)
	var panel := PanelContainer.new()
	var viewport_width := host.get_viewport().get_visible_rect().size.x
	panel.custom_minimum_size = Vector2(clampf(viewport_width * 0.86, 320.0, 460.0), 0.0)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	panel.add_theme_stylebox_override("panel", UiTheme.defeat_modal_card())
	layer.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	panel.add_child(vb)
	var title := Label.new()
	title.text = "你倒下了"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color8(244, 240, 232, 255))
	vb.add_child(title)
	var desc := Label.new()
	desc.text = "本次探索已中断，选择接下来的行动。"
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 16)
	desc.add_theme_color_override("font_color", Color8(170, 179, 186, 255))
	vb.add_child(desc)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(hb)
	var recover_btn := Button.new()
	recover_btn.text = "原地恢复"
	recover_btn.custom_minimum_size = Vector2(136.0, 44.0)
	recover_btn.focus_mode = Control.FOCUS_NONE
	recover_btn.add_theme_stylebox_override("normal", UiTheme.defeat_primary_button())
	recover_btn.add_theme_stylebox_override("hover", UiTheme.defeat_primary_button(8))
	recover_btn.add_theme_color_override("font_color", Color8(244, 248, 246, 255))
	recover_btn.pressed.connect(recover_cb, CONNECT_ONE_SHOT)
	hb.add_child(recover_btn)
	var hall_btn := Button.new()
	hall_btn.text = "返回大厅"
	hall_btn.custom_minimum_size = Vector2(136.0, 44.0)
	hall_btn.focus_mode = Control.FOCUS_NONE
	hall_btn.add_theme_stylebox_override("normal", UiTheme.defeat_secondary_button())
	hall_btn.add_theme_stylebox_override("hover", UiTheme.defeat_secondary_button(8))
	hall_btn.add_theme_color_override("font_color", Color8(225, 230, 233, 255))
	hall_btn.pressed.connect(hall_cb, CONNECT_ONE_SHOT)
	hb.add_child(hall_btn)
	return layer
