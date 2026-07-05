const fs = require("fs");
const path = require("path");

const repoRoot = process.cwd();
const scenePath = path.join(repoRoot, "Scenes", "ui", "HallScene.tscn");
const scriptPath = path.join(repoRoot, "Scripts", "meta", "hall_scene.gd");

const scene = `[gd_scene load_steps=9 format=3 uid="uid://ch44firyual82"]

[ext_resource type="Script" uid="uid://dxgfm0juqu686" path="res://Scripts/meta/hall_scene.gd" id="1_hall"]
[ext_resource type="Script" uid="uid://cdtrei8vkghvx" path="res://Scripts/meta/sakura_particles.gd" id="3_sakura"]
[ext_resource type="Shader" uid="uid://0vfu2h3dq0vo" path="res://Shaders/gradient_bg.gdshader" id="4_shader"]
[ext_resource type="Script" uid="uid://drw8rho0kh6sa" path="res://Scripts/meta/bubble_particles.gd" id="6_bubble"]
[ext_resource type="PackedScene" uid="uid://bg5qdsyflvfec" path="res://Scenes/ui/CharacterBuildPanel.tscn" id="7_build"]
[ext_resource type="Texture2D" uid="uid://dpf6akotjwih4" path="res://Assets/ui/icons/topbar_map.svg" id="8_mode_offline"]
[ext_resource type="Texture2D" uid="uid://cj74jh5ny3mme" path="res://Assets/ui/icons/topbar_growth.svg" id="9_mode_cloud"]

[sub_resource type="ShaderMaterial" id="ShaderMaterial_gradient"]
shader = ExtResource("4_shader")
shader_parameter/color_top = Color(1, 0.952941, 0.768627, 1)
shader_parameter/color_bottom = Color(1, 0.901961, 0.941176, 1)

[node name="HallScene" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
script = ExtResource("1_hall")

[node name="BgGradient" type="ColorRect" parent="."]
material = SubResource("ShaderMaterial_gradient")
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2

[node name="Vignette" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
color = Color(0.42, 0.18, 0.32, 0.07)

[node name="BubbleParticles" type="Node2D" parent="."]
script = ExtResource("6_bubble")

[node name="SakuraParticles" type="Node2D" parent="."]
script = ExtResource("3_sakura")

[node name="MainContainer" type="VBoxContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
offset_left = 24.0
offset_top = 24.0
offset_right = -24.0
offset_bottom = -24.0
grow_horizontal = 2
grow_vertical = 2
theme_override_constants/separation = 22

[node name="MainShell" type="HBoxContainer" parent="MainContainer"]
layout_mode = 2
size_flags_vertical = 3
theme_override_constants/separation = 24

[node name="Sidebar" type="VBoxContainer" parent="MainContainer/MainShell"]
custom_minimum_size = Vector2(320, 0)
layout_mode = 2
size_flags_vertical = 3
theme_override_constants/separation = 18

[node name="HeroStrip" type="HBoxContainer" parent="MainContainer/MainShell/Sidebar"]
layout_mode = 2
size_flags_vertical = 0
theme_override_constants/separation = 16

[node name="BrandBlock" type="VBoxContainer" parent="MainContainer/MainShell/Sidebar/HeroStrip"]
layout_mode = 2
size_flags_horizontal = 3
theme_override_constants/separation = 4

[node name="BrandTitle" type="Label" parent="MainContainer/MainShell/Sidebar/HeroStrip/BrandBlock"]
layout_mode = 2
theme_override_colors/font_color = Color(0.36, 0.22, 0.32, 1)
text = "萌社区"

[node name="BrandSubtitle" type="Label" parent="MainContainer/MainShell/Sidebar/HeroStrip/BrandBlock"]
layout_mode = 2
theme_override_colors/font_color = Color(0.48, 0.38, 0.45, 1)
text = "世界大厅"

[node name="HeroSpacer" type="Control" parent="MainContainer/MainShell/Sidebar/HeroStrip"]
layout_mode = 2
size_flags_horizontal = 3

[node name="HeroBadge" type="PanelContainer" parent="MainContainer/MainShell/Sidebar/HeroStrip"]
layout_mode = 2
size_flags_horizontal = 0

[node name="HeroBadgeLabel" type="Label" parent="MainContainer/MainShell/Sidebar/HeroStrip/HeroBadge"]
layout_mode = 2
text = "欢迎回来"
horizontal_alignment = 1
vertical_alignment = 1

[node name="PlayerInfoBar" type="PanelContainer" parent="MainContainer/MainShell/Sidebar"]
layout_mode = 2
size_flags_vertical = 0

[node name="PlayerInfoContent" type="HBoxContainer" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar"]
layout_mode = 2
theme_override_constants/separation = 16

[node name="AvatarBtn" type="Button" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent"]
custom_minimum_size = Vector2(64, 64)
layout_mode = 2

[node name="AvatarCircle" type="Panel" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/AvatarBtn"]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -28.0
offset_top = -28.0
offset_right = 28.0
offset_bottom = 28.0
grow_horizontal = 2
grow_vertical = 2

[node name="AvatarInitial" type="Label" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/AvatarBtn/AvatarCircle"]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -14.0
offset_top = -18.0
offset_right = 14.0
offset_bottom = 18.0
grow_horizontal = 2
grow_vertical = 2
text = "萌"
horizontal_alignment = 1
vertical_alignment = 1

[node name="VIPBadge" type="Label" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/AvatarBtn"]
layout_mode = 0
offset_left = 44.0
offset_top = 42.0
offset_right = 84.0
offset_bottom = 62.0
text = "VIP"

[node name="PlayerDetails" type="VBoxContainer" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent"]
layout_mode = 2
size_flags_horizontal = 3
theme_override_constants/separation = 4

[node name="PlayerName" type="Label" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/PlayerDetails"]
layout_mode = 2
text = "萌酱"

[node name="OnlineTime" type="Label" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/PlayerDetails"]
layout_mode = 2
text = "在线: 0分钟"

[node name="Spacer" type="Control" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent"]
layout_mode = 2
size_flags_horizontal = 3

[node name="QuickAccess" type="HBoxContainer" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent"]
layout_mode = 2
size_flags_horizontal = 0
theme_override_constants/separation = 10

[node name="RecentBtn" type="Button" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/QuickAccess"]
custom_minimum_size = Vector2(48, 48)
layout_mode = 2
text = "最近"

[node name="FriendsBtn" type="Button" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/QuickAccess"]
custom_minimum_size = Vector2(48, 48)
layout_mode = 2
text = "好友"

[node name="NoticeBtn" type="Button" parent="MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/QuickAccess"]
custom_minimum_size = Vector2(48, 48)
layout_mode = 2
text = "公告"

[node name="LobbyNote" type="PanelContainer" parent="MainContainer/MainShell/Sidebar"]
layout_mode = 2
size_flags_vertical = 3

[node name="NoteMargin" type="MarginContainer" parent="MainContainer/MainShell/Sidebar/LobbyNote"]
layout_mode = 2
theme_override_constants/margin_left = 16
theme_override_constants/margin_top = 16
theme_override_constants/margin_right = 16
theme_override_constants/margin_bottom = 16

[node name="NoteVBox" type="VBoxContainer" parent="MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin"]
layout_mode = 2
theme_override_constants/separation = 8

[node name="NoteEyebrow" type="Label" parent="MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox"]
layout_mode = 2
text = "LOBBY OVERVIEW"

[node name="NoteTitle" type="Label" parent="MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox"]
layout_mode = 2
text = "从大厅开始当前玩法闭环"
autowrap_mode = 3

[node name="NoteBody" type="Label" parent="MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox"]
layout_mode = 2
text = "先进入大世界探索，再回到试炼挑战。这里保留核心入口，让大厅的信息和操作更清晰。"
autowrap_mode = 3

[node name="FeaturesSection" type="HBoxContainer" parent="MainContainer/MainShell/Sidebar"]
layout_mode = 2
size_flags_horizontal = 3
size_flags_vertical = 0
theme_override_constants/separation = 12

[node name="ProfileBtn" type="Button" parent="MainContainer/MainShell/Sidebar/FeaturesSection"]
layout_mode = 2
size_flags_horizontal = 3
text = "个人中心"

[node name="GrowthBtn" type="Button" parent="MainContainer/MainShell/Sidebar/FeaturesSection"]
layout_mode = 2
size_flags_horizontal = 3
text = "成长"

[node name="LoginBtn" type="Button" parent="MainContainer/MainShell/Sidebar/FeaturesSection"]
layout_mode = 2
size_flags_horizontal = 3
text = "账号登录"

[node name="LogoutBtn" type="Button" parent="MainContainer/MainShell/Sidebar/FeaturesSection"]
layout_mode = 2
size_flags_horizontal = 3
text = "退出登录"

[node name="ContentStage" type="VBoxContainer" parent="MainContainer/MainShell"]
layout_mode = 2
size_flags_horizontal = 3
size_flags_vertical = 3
theme_override_constants/separation = 18

[node name="GameModesSection" type="VBoxContainer" parent="MainContainer/MainShell/ContentStage"]
layout_mode = 2
size_flags_vertical = 3
theme_override_constants/separation = 18

[node name="SectionHeader" type="VBoxContainer" parent="MainContainer/MainShell/ContentStage/GameModesSection"]
layout_mode = 2
size_flags_vertical = 0
theme_override_constants/separation = 4

[node name="SectionTitle" type="Label" parent="MainContainer/MainShell/ContentStage/GameModesSection/SectionHeader"]
layout_mode = 2
text = "选择游玩方式"
horizontal_alignment = 1

[node name="SectionHint" type="Label" parent="MainContainer/MainShell/ContentStage/GameModesSection/SectionHeader"]
layout_mode = 2
theme_override_colors/font_color = Color(0.5, 0.4, 0.46, 1)
text = "单机随时冒险，联机与好友同房间探索"
horizontal_alignment = 1

[node name="GameModesGrid" type="GridContainer" parent="MainContainer/MainShell/ContentStage/GameModesSection"]
layout_mode = 2
size_flags_vertical = 3
theme_override_constants/h_separation = 24
theme_override_constants/v_separation = 24
columns = 2

[node name="OfflineModeCard" type="PanelContainer" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid"]
layout_mode = 2
size_flags_horizontal = 3
size_flags_vertical = 3

[node name="InnerVBox" type="VBoxContainer" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard"]
layout_mode = 2
theme_override_constants/separation = 0

[node name="AccentBar" type="ColorRect" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox"]
custom_minimum_size = Vector2(0, 5)
layout_mode = 2
size_flags_vertical = 0
color = Color(0.98, 0.45, 0.62, 1)

[node name="OfflineCardContent" type="VBoxContainer" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox"]
layout_mode = 2
size_flags_vertical = 3
theme_override_constants/separation = 10
alignment = 1

[node name="ModeIcon" type="TextureRect" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent"]
custom_minimum_size = Vector2(72, 72)
layout_mode = 2
size_flags_vertical = 3
texture = ExtResource("8_mode_offline")
expand_mode = 1
stretch_mode = 5

[node name="ModeTitle" type="Label" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent"]
layout_mode = 2
text = "单机模式"
horizontal_alignment = 1

[node name="ModeDesc" type="Label" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent"]
layout_mode = 2
text = "探索、战斗与升级，随时可以继续当前进度。"
horizontal_alignment = 1
autowrap_mode = 3

[node name="EnterBtn" type="Button" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent"]
layout_mode = 2
text = "进入世界"

[node name="Enter3DBtn" type="Button" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent"]
layout_mode = 2
text = "进入 3D 世界（实验）"

[node name="CloudModeCard" type="PanelContainer" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid"]
layout_mode = 2
size_flags_horizontal = 3
size_flags_vertical = 3

[node name="InnerVBox" type="VBoxContainer" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard"]
layout_mode = 2
theme_override_constants/separation = 0

[node name="AccentBar" type="ColorRect" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox"]
custom_minimum_size = Vector2(0, 5)
layout_mode = 2
size_flags_vertical = 0
color = Color(0.45, 0.72, 1, 1)

[node name="CloudCardContent" type="VBoxContainer" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox"]
layout_mode = 2
size_flags_vertical = 3
theme_override_constants/separation = 10
alignment = 1

[node name="ModeIcon" type="TextureRect" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent"]
custom_minimum_size = Vector2(72, 72)
layout_mode = 2
size_flags_vertical = 3
texture = ExtResource("9_mode_cloud")
expand_mode = 1
stretch_mode = 5

[node name="ModeTitle" type="Label" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent"]
layout_mode = 2
text = "联机模式"
horizontal_alignment = 1

[node name="ModeDesc" type="Label" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent"]
layout_mode = 2
text = "输入同一个房间名，就可以与好友一起进入云端世界。"
horizontal_alignment = 1
autowrap_mode = 3

[node name="RoomEdit" type="LineEdit" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent"]
layout_mode = 2
text = "default"
placeholder_text = "房间名（字母数字下划线）"

[node name="CloudBtn" type="Button" parent="MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent"]
layout_mode = 2
text = "连接云端"

[node name="FooterSection" type="HBoxContainer" parent="MainContainer/MainShell/ContentStage"]
layout_mode = 2
size_flags_vertical = 0

[node name="CopyrightLabel" type="Label" parent="MainContainer/MainShell/ContentStage/FooterSection"]
layout_mode = 2
size_flags_horizontal = 3
theme_override_colors/font_color = Color(0.55, 0.45, 0.52, 0.85)
text = "© 2026 moe world"
horizontal_alignment = 1

[node name="CharacterBuildOverlay" parent="." instance=ExtResource("7_build")]
z_index = 95
layout_mode = 1
`;

fs.writeFileSync(scenePath, scene, "utf8");

let script = fs.readFileSync(scriptPath, "utf8");

const oldOnReady = `@onready var player_name_label: Label = $MainContainer/PlayerInfoBar/PlayerInfoContent/PlayerDetails/PlayerName
@onready var online_time_label: Label = $MainContainer/PlayerInfoBar/PlayerInfoContent/PlayerDetails/OnlineTime
@onready var avatar_initial: Label = $MainContainer/PlayerInfoBar/PlayerInfoContent/AvatarBtn/AvatarCircle/AvatarInitial
@onready var vip_badge: Label = $MainContainer/PlayerInfoBar/PlayerInfoContent/AvatarBtn/VIPBadge
@onready var recent_btn: Button = $MainContainer/PlayerInfoBar/PlayerInfoContent/QuickAccess/RecentBtn
@onready var friends_btn: Button = $MainContainer/PlayerInfoBar/PlayerInfoContent/QuickAccess/FriendsBtn
@onready var notice_btn: Button = $MainContainer/PlayerInfoBar/PlayerInfoContent/QuickAccess/NoticeBtn
@onready var brand_title: Label = $MainContainer/HeroStrip/BrandBlock/BrandTitle
@onready var brand_subtitle: Label = $MainContainer/HeroStrip/BrandBlock/BrandSubtitle
@onready var hero_badge: PanelContainer = $MainContainer/HeroStrip/HeroBadge
@onready var hero_badge_label: Label = $MainContainer/HeroStrip/HeroBadge/HeroBadgeLabel
@onready var section_title: Label = $MainContainer/GameModesSection/SectionHeader/SectionTitle
@onready var section_hint: Label = $MainContainer/GameModesSection/SectionHeader/SectionHint
@onready var game_modes_grid: GridContainer = $MainContainer/GameModesSection/GameModesGrid
@onready var offline_icon: TextureRect = $MainContainer/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/ModeIcon
@onready var cloud_icon: TextureRect = $MainContainer/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/ModeIcon
@onready var offline_title: Label = $MainContainer/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/ModeTitle
@onready var offline_desc: Label = $MainContainer/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/ModeDesc
@onready var cloud_title: Label = $MainContainer/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/ModeTitle
@onready var cloud_desc: Label = $MainContainer/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/ModeDesc
@onready var enter_world_btn: Button = $MainContainer/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/EnterBtn
@onready var enter_world_3d_btn: Button = $MainContainer/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/Enter3DBtn
@onready var cloud_world_btn: Button = $MainContainer/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/CloudBtn
@onready var cloud_room_edit: LineEdit = $MainContainer/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/RoomEdit
@onready var cloud_card_content: VBoxContainer = $MainContainer/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent
@onready var profile_btn: Button = $MainContainer/FeaturesSection/ProfileBtn
@onready var growth_btn: Button = $MainContainer/FeaturesSection/GrowthBtn
@onready var login_btn: Button = $MainContainer/FeaturesSection/LoginBtn
@onready var logout_btn: Button = $MainContainer/FeaturesSection/LogoutBtn
@onready var copyright_label: Label = $MainContainer/FooterSection/CopyrightLabel
@onready var main_container: VBoxContainer = $MainContainer
@onready var hero_strip: HBoxContainer = $MainContainer/HeroStrip
@onready var player_info_bar: PanelContainer = $MainContainer/PlayerInfoBar
@onready var game_modes_section: VBoxContainer = $MainContainer/GameModesSection
@onready var features_section: HBoxContainer = $MainContainer/FeaturesSection
@onready var offline_mode_card: PanelContainer = $MainContainer/GameModesSection/GameModesGrid/OfflineModeCard
@onready var cloud_mode_card: PanelContainer = $MainContainer/GameModesSection/GameModesGrid/CloudModeCard
@onready var avatar_btn: Button = $MainContainer/PlayerInfoBar/PlayerInfoContent/AvatarBtn
@onready var avatar_circle: Panel = $MainContainer/PlayerInfoBar/PlayerInfoContent/AvatarBtn/AvatarCircle
@onready var footer_section: HBoxContainer = $MainContainer/FooterSection
@onready var character_build_overlay: Control = $CharacterBuildOverlay
@onready var bg_gradient: ColorRect = $BgGradient`;

const newOnReady = `@onready var player_name_label: Label = $MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/PlayerDetails/PlayerName
@onready var online_time_label: Label = $MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/PlayerDetails/OnlineTime
@onready var avatar_initial: Label = $MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/AvatarBtn/AvatarCircle/AvatarInitial
@onready var vip_badge: Label = $MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/AvatarBtn/VIPBadge
@onready var recent_btn: Button = $MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/QuickAccess/RecentBtn
@onready var friends_btn: Button = $MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/QuickAccess/FriendsBtn
@onready var notice_btn: Button = $MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/QuickAccess/NoticeBtn
@onready var brand_title: Label = $MainContainer/MainShell/Sidebar/HeroStrip/BrandBlock/BrandTitle
@onready var brand_subtitle: Label = $MainContainer/MainShell/Sidebar/HeroStrip/BrandBlock/BrandSubtitle
@onready var hero_badge: PanelContainer = $MainContainer/MainShell/Sidebar/HeroStrip/HeroBadge
@onready var hero_badge_label: Label = $MainContainer/MainShell/Sidebar/HeroStrip/HeroBadge/HeroBadgeLabel
@onready var section_title: Label = $MainContainer/MainShell/ContentStage/GameModesSection/SectionHeader/SectionTitle
@onready var section_hint: Label = $MainContainer/MainShell/ContentStage/GameModesSection/SectionHeader/SectionHint
@onready var game_modes_grid: GridContainer = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid
@onready var offline_icon: TextureRect = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/ModeIcon
@onready var cloud_icon: TextureRect = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/ModeIcon
@onready var offline_title: Label = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/ModeTitle
@onready var offline_desc: Label = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/ModeDesc
@onready var cloud_title: Label = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/ModeTitle
@onready var cloud_desc: Label = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/ModeDesc
@onready var enter_world_btn: Button = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/EnterBtn
@onready var enter_world_3d_btn: Button = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard/InnerVBox/OfflineCardContent/Enter3DBtn
@onready var cloud_world_btn: Button = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/CloudBtn
@onready var cloud_room_edit: LineEdit = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent/RoomEdit
@onready var cloud_card_content: VBoxContainer = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard/InnerVBox/CloudCardContent
@onready var profile_btn: Button = $MainContainer/MainShell/Sidebar/FeaturesSection/ProfileBtn
@onready var growth_btn: Button = $MainContainer/MainShell/Sidebar/FeaturesSection/GrowthBtn
@onready var login_btn: Button = $MainContainer/MainShell/Sidebar/FeaturesSection/LoginBtn
@onready var logout_btn: Button = $MainContainer/MainShell/Sidebar/FeaturesSection/LogoutBtn
@onready var copyright_label: Label = $MainContainer/MainShell/ContentStage/FooterSection/CopyrightLabel
@onready var main_container: VBoxContainer = $MainContainer
@onready var main_shell: HBoxContainer = $MainContainer/MainShell
@onready var sidebar: VBoxContainer = $MainContainer/MainShell/Sidebar
@onready var content_stage: VBoxContainer = $MainContainer/MainShell/ContentStage
@onready var hero_strip: HBoxContainer = $MainContainer/MainShell/Sidebar/HeroStrip
@onready var player_info_bar: PanelContainer = $MainContainer/MainShell/Sidebar/PlayerInfoBar
@onready var game_modes_section: VBoxContainer = $MainContainer/MainShell/ContentStage/GameModesSection
@onready var features_section: HBoxContainer = $MainContainer/MainShell/Sidebar/FeaturesSection
@onready var offline_mode_card: PanelContainer = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/OfflineModeCard
@onready var cloud_mode_card: PanelContainer = $MainContainer/MainShell/ContentStage/GameModesSection/GameModesGrid/CloudModeCard
@onready var avatar_btn: Button = $MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/AvatarBtn
@onready var avatar_circle: Panel = $MainContainer/MainShell/Sidebar/PlayerInfoBar/PlayerInfoContent/AvatarBtn/AvatarCircle
@onready var footer_section: HBoxContainer = $MainContainer/MainShell/ContentStage/FooterSection
@onready var lobby_note: PanelContainer = $MainContainer/MainShell/Sidebar/LobbyNote
@onready var lobby_note_eyebrow: Label = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/NoteEyebrow
@onready var lobby_note_title: Label = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/NoteTitle
@onready var lobby_note_body: Label = $MainContainer/MainShell/Sidebar/LobbyNote/NoteMargin/NoteVBox/NoteBody
@onready var character_build_overlay: Control = $CharacterBuildOverlay
@onready var bg_gradient: ColorRect = $BgGradient`;

script = script.replace(oldOnReady, newOnReady);
script = script.replace(
  `var _main_shell: HBoxContainer
var _left_sidebar: VBoxContainer
var _right_stage: VBoxContainer
var _left_top_group: VBoxContainer
var _left_bottom_group: VBoxContainer
var _stage_layout_ready: bool = false
`,
  ""
);
script = script.replace("\t_setup_stage_layout()\n", "");
script = script.replace(/func _setup_stage_layout\(\) -> void:[\s\S]*?func _apply_touch_friendly_buttons\(\) -> void:/, "func _apply_touch_friendly_buttons() -> void:");
script = script.replace(
  `if is_instance_valid(_left_sidebar):
\t\t_left_sidebar.custom_minimum_size = Vector2(sidebar_w, 0.0)
\tif is_instance_valid(_main_shell):
\t\t_main_shell.add_theme_constant_override("separation", 14 if _is_mobile else 24)`,
  `if is_instance_valid(sidebar):
\t\tsidebar.custom_minimum_size = Vector2(sidebar_w, 0.0)
\tif is_instance_valid(main_shell):
\t\tmain_shell.add_theme_constant_override("separation", 14 if _is_mobile else 24)`
);
script = script.replace(
  `if is_instance_valid(hero_badge):
\t\thero_badge.add_theme_stylebox_override("panel", badge_style)`,
  `if is_instance_valid(hero_badge):
\t\thero_badge.add_theme_stylebox_override("panel", badge_style)

\tif is_instance_valid(lobby_note):
\t\tvar note_style := UiTheme.modern_glass_card(24, 0.92)
\t\tnote_style.border_color = Color(0.96, 0.55, 0.71, 0.45)
\t\tnote_style.set_border_width_all(1)
\t\tlobby_note.add_theme_stylebox_override("panel", note_style)

\tif is_instance_valid(lobby_note_eyebrow):
\t\tlobby_note_eyebrow.add_theme_color_override("font_color", Color(0.86, 0.46, 0.63, 0.95))
\t\tlobby_note_eyebrow.add_theme_font_size_override("font_size", 12)
\tif is_instance_valid(lobby_note_title):
\t\tlobby_note_title.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MAIN)
\t\tlobby_note_title.add_theme_font_size_override("font_size", 24)
\tif is_instance_valid(lobby_note_body):
\t\tlobby_note_body.add_theme_color_override("font_color", UiTheme.Colors.TEXT_MUTED)
\t\tlobby_note_body.add_theme_font_size_override("font_size", 15)`
);
script = script.replace(
  `if is_instance_valid(enter_world_btn):
\t\tenter_world_btn.text = enter_label`,
  `if is_instance_valid(enter_world_btn):
\t\tenter_world_btn.text = enter_label
\tif is_instance_valid(lobby_note_title):
\t\tlobby_note_title.text = badge_text
\tif is_instance_valid(lobby_note_body):
\t\tlobby_note_body.text = world_desc`
);

fs.writeFileSync(scriptPath, script, "utf8");
console.log("Hall scene and script updated.");
