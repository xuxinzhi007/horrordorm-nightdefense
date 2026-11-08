extends Node2D

## 近战挥击：序列帧刀光（4 帧展开）+ 拖尾 + 前冲位移 + 命中顿帧/闪白。
##
## 两种模式：
## 1) 序列帧（默认）：SlashAnim 播放 slash（轻击）/ slash_heavy（命中重击）
## 2) 单图回退：没有 SpriteFrames 时用 Glow + Core 双层贴图缩放旋转

const _FALLBACK_SLASH_PATH := "res://Assets/sprites/melee_slash.svg"

@export var slash_texture: Texture2D
@export var duration: float = 0.24
@export var hit_glow_color: Color = Color(1.0, 0.65, 0.88, 0.52)
@export var hit_core_modulate: Color = Color(1.0, 0.95, 1.0, 1.0)
@export var miss_glow_color: Color = Color(0.85, 0.92, 1.0, 0.28)
@export var miss_core_modulate: Color = Color(0.95, 0.98, 1.0, 0.62)
@export var scale_from: float = 1.2
@export var scale_to: float = 1.9
@export var hit_spin_deg: float = 14.0
@export var use_frame_animation: bool = true
@export var miss_anim_name: StringName = &"slash"
@export var hit_anim_name: StringName = &"slash_heavy"
@export var frame_anim_fps: float = 0.0
@export var frame_sprite_scale: float = 2.2

## 打击感（A 阶段新增）
@export var advance_distance: float = 46.0      ## 沿朝向前冲的距离
@export var hit_freeze_time: float = 0.05       ## 命中后刀光几乎停住的时长（视觉顿帧）
@export var hit_freeze_speed: float = 0.12      ## 顿帧期间的 speed_scale
@export var hit_flash_time: float = 0.07        ## 命中瞬间闪白时长
@export var trail_alpha: float = 0.28           ## 拖尾透明度（0 = 关闭）
@export var trail_lag: float = 14.0             ## 拖尾滞后的像素

@onready var _glow: Sprite2D = $Glow
@onready var _core: Sprite2D = $Core
@onready var _slash_anim: AnimatedSprite2D = $SlashAnim
@onready var _trail: Sprite2D = get_node_or_null("Trail") as Sprite2D


func _ready() -> void:
	_apply_slash_texture()
	_setup_mode()


func _apply_slash_texture() -> void:
	var tex: Texture2D = slash_texture
	if tex == null and ResourceLoader.exists(_FALLBACK_SLASH_PATH):
		var loaded := ResourceLoader.load(_FALLBACK_SLASH_PATH)
		if loaded is Texture2D:
			tex = loaded as Texture2D
	if tex != null:
		_glow.texture = tex
		_core.texture = tex
		if _trail != null and _trail.texture == null:
			_trail.texture = tex
	_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_core.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_glow.centered = true
	_core.centered = true


func _setup_mode() -> void:
	var can_use_anim: bool = use_frame_animation and _slash_anim != null and _slash_anim.sprite_frames != null
	if can_use_anim and _sprite_frames_has_frames():
		_glow.visible = false
		_core.visible = false
		_slash_anim.visible = true
		_slash_anim.centered = true
		_slash_anim.scale = Vector2.ONE * frame_sprite_scale
		_apply_speed_scale()
		## 从第 0 帧开始，避免场景里存成末帧时「预览 / 进游戏一帧就结束」
		if _slash_anim.sprite_frames.has_animation(miss_anim_name):
			_slash_anim.animation = miss_anim_name
			_slash_anim.frame = 0
			_slash_anim.frame_progress = 0.0
		if _trail != null and trail_alpha <= 0.0:
			_trail.visible = false
	else:
		_glow.visible = true
		_core.visible = true
		if _slash_anim:
			_slash_anim.visible = false
		if _trail != null:
			_trail.visible = false
		_glow.scale = Vector2.ONE * 1.18
		_core.scale = Vector2.ONE


## frame_anim_fps > 0 时覆盖图集自带速度；否则用 .tscn 里的 speed
func _apply_speed_scale() -> void:
	if _slash_anim == null or _slash_anim.sprite_frames == null:
		return
	if frame_anim_fps <= 0.0:
		_slash_anim.speed_scale = 1.0
		return
	var base: float = _slash_anim.sprite_frames.get_animation_speed(_slash_anim.animation)
	_slash_anim.speed_scale = frame_anim_fps / maxf(1.0, base)


func _sprite_frames_has_frames() -> bool:
	if _slash_anim == null or _slash_anim.sprite_frames == null:
		return false
	if not _slash_anim.sprite_frames.has_animation(miss_anim_name):
		return false
	return _slash_anim.sprite_frames.get_frame_count(miss_anim_name) > 0


func _has_anim(anim: StringName) -> bool:
	if _slash_anim == null or _slash_anim.sprite_frames == null:
		return false
	if not _slash_anim.sprite_frames.has_animation(anim):
		return false
	return _slash_anim.sprite_frames.get_frame_count(anim) > 0


## 与序列帧时长相匹配，避免 0.24s 就 queue_free 把动画切掉
func _slash_frame_anim_duration(anim: StringName) -> float:
	if _slash_anim == null or _slash_anim.sprite_frames == null:
		return duration
	if not _slash_anim.sprite_frames.has_animation(anim):
		return duration
	var sf: SpriteFrames = _slash_anim.sprite_frames
	var n: int = sf.get_frame_count(anim)
	if n <= 0:
		return duration
	var base_fps: float = sf.get_animation_speed(anim) * _slash_anim.speed_scale
	if base_fps < 0.01:
		return duration
	var total := 0.0
	if sf.has_method("get_frame_duration"):
		for i in n:
			total += float(sf.get_frame_duration(anim, i)) / base_fps
	else:
		total = float(n) / base_fps
	return maxf(duration, total)


## WorldScene 调用：origin 为玩家位置，facing_rad 为面朝角（弧度），did_hit 是否命中。
func play_melee(origin: Vector2, facing_rad: float, did_hit: bool) -> void:
	global_position = origin
	rotation = facing_rad + PI * 0.5
	scale = Vector2.ONE * scale_from
	modulate.a = 1.0
	_setup_mode()

	var use_frames: bool = use_frame_animation and _slash_anim.visible
	var twlen: float = duration

	if use_frames:
		var anim: StringName = hit_anim_name if (did_hit and _has_anim(hit_anim_name)) else miss_anim_name
		_slash_anim.rotation = 0.0
		_slash_anim.modulate = hit_core_modulate if did_hit else miss_core_modulate
		_slash_anim.animation = anim
		_slash_anim.frame = 0
		_slash_anim.frame_progress = 0.0
		_apply_speed_scale()
		_slash_anim.play(anim)
		twlen = _slash_frame_anim_duration(anim)
		_setup_trail()
	else:
		_glow.rotation = 0.0
		_core.rotation = 0.0
		if did_hit:
			_glow.modulate = hit_glow_color
			_core.modulate = hit_core_modulate
		else:
			_glow.modulate = miss_glow_color
			_core.modulate = miss_core_modulate

	var tw := create_tween().set_parallel(true).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(self, "modulate:a", 0.0, twlen)
	tw.tween_property(self, "scale", Vector2.ONE * scale_to, twlen)
	## 沿朝向冲出去一段，比原地放大更像挥刀轨迹
	if advance_distance > 0.5:
		var dash: Vector2 = Vector2.from_angle(facing_rad) * advance_distance
		tw.tween_property(self, "position", position + dash, twlen * 0.8) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	if did_hit and not use_frames:
		var spin := deg_to_rad(hit_spin_deg)
		tw.tween_property(_core, "rotation", spin, twlen * 0.85).from(deg_to_rad(-6.0))
		tw.tween_property(_glow, "rotation", spin * 0.55, twlen * 0.9).from(0.0)
	if did_hit and use_frames:
		_apply_hit_feedback()

	await tw.finished
	queue_free()


## 命中反馈：闪白 + 极短顿帧（只降低本特效的播放速度，不动 Engine.time_scale）
func _apply_hit_feedback() -> void:
	if hit_flash_time > 0.0:
		var flash := create_tween()
		flash.tween_property(_slash_anim, "modulate", hit_core_modulate, hit_flash_time) \
			.from(Color(2.2, 2.2, 2.2, 1.0)) \
			.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	if hit_freeze_time > 0.0:
		var normal_speed: float = _slash_anim.speed_scale
		_slash_anim.speed_scale = normal_speed * hit_freeze_speed
		var timer := get_tree().create_timer(hit_freeze_time, true, false, true)
		timer.timeout.connect(func() -> void:
			if is_instance_valid(_slash_anim):
				_slash_anim.speed_scale = normal_speed
		)


## 拖尾：复制当前帧纹理到 Trail，落后一点、淡一点
func _setup_trail() -> void:
	if _trail == null or trail_alpha <= 0.0:
		return
	_trail.visible = true
	_trail.modulate.a = trail_alpha
	var dir: Vector2 = Vector2.from_angle(rotation - PI * 0.5).normalized()
	_trail.offset = -dir * trail_lag
	_sync_trail()
	if not _slash_anim.frame_changed.is_connected(_sync_trail):
		_slash_anim.frame_changed.connect(_sync_trail)


func _sync_trail() -> void:
	if _trail == null or not is_instance_valid(_slash_anim):
		return
	var sf: SpriteFrames = _slash_anim.sprite_frames
	if sf == null:
		return
	var tex: Texture2D = sf.get_frame_texture(_slash_anim.animation, _slash_anim.frame)
	if tex != null:
		_trail.texture = tex
		_trail.scale = _slash_anim.scale * 0.96
		_trail.flip_h = _slash_anim.flip_h
		_trail.rotation = _slash_anim.rotation
