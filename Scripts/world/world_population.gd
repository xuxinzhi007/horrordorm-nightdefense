extends RefCounted
class_name WorldPopulation

## 世界「摆东西」模块：装饰物散布 / 随机落点 / 掉落物生成。
## 从 world_scene.gd 抽出来的部分（原 _spawn_deco_sprites / _pick_deco_pos_separated /
## _random_world_pos* / _spawn_loot_drops）。
##
## 依赖用属性 + Callable 注入，不反向持有场景节点引用：
##   decorations_root / loot_drops_root —— 挂载容器
##   get_player        —— 返回本机玩家（可能还没生成，返回 null 也行）
##   get_regions       —— 返回当前已加载区域表（Dictionary，键=区域 id）
##   is_cloud          —— 云端模式下不生成掉落物

const CFG := preload("res://Scripts/world/world_scene_config.gd")

## 怪物掉落表：概率 / 数量 / 散落范围集中在这里，调爆率只改这张表。
## scene: "material" → LootPickupMaterial， "currency" → LootPickupCurrency
const LOOT_TABLE: Array = [
	## 凝胶：每次必掉 1～2 个
	{"scene": "material", "id": "slime_gel", "name": "凝胶", "chance": 1.0, "a_min": 1, "a_max": 1, "sx": 28.0, "sy": 20.0, "dy_min": -28.0, "dy_max": 14.0},
	## 树脂 35%
	{"scene": "material", "id": "forest_resin", "name": "树脂", "chance": 0.35, "a_min": 1, "a_max": 1, "sx": 22.0, "sy": 18.0, "dy_min": -22.0, "dy_max": 12.0},
	## 骨片 18%
	{"scene": "material", "id": "ancient_bone", "name": "骨片", "chance": 0.18, "a_min": 1, "a_max": 1, "sx": 18.0, "sy": 20.0, "dy_min": -18.0, "dy_max": 8.0},
	## 金币 42%，1～4 枚
	{"scene": "currency", "id": "coin", "name": "金币", "chance": 0.42, "a_min": 1, "a_max": 4, "sx": 24.0, "sy": 22.0, "dy_min": -22.0, "dy_max": 10.0},
	## 经验球 50%，bonus_xp 按 reward_xp 换算
	{"scene": "material", "id": "", "name": "", "chance": 0.5, "a_min": 0, "a_max": 0, "sx": 18.0, "sy": 18.0, "dy_min": -32.0, "dy_max": -8.0, "xp_orb": true},
]

## 世界固定建筑/传送门的禁区列表：(中心坐标, 排除半径)
const FIXED_EXCLUSIONS: Array = [
	## NPC 房屋（含视觉占地）
	[Vector2(1119.0, 404.0), 160.0],
	## Tree1
	[Vector2(420.0, 185.0), 80.0],
	## Tree2
	[Vector2(900.0, 320.0), 80.0],
	## 传送门
	[Vector2(728.0, 308.0), 110.0],
	## 玩家出生点
	[Vector2(420.0, 520.0), 200.0],
]

const MATERIAL_SCENE: PackedScene = preload("res://Scenes/decor/drops/LootPickupMaterial.tscn")
const CURRENCY_SCENE: PackedScene = preload("res://Scenes/decor/drops/LootPickupCurrency.tscn")

var decorations_root: Node2D
var loot_drops_root: Node2D
var get_player: Callable = Callable()
var get_regions: Callable = Callable()
var is_cloud: Callable = Callable()

## 水塘/草坑等大件：互相保持间距，减少叠成一团
var separation_anchors: Array[Vector2] = []


func clear_separation_anchors() -> void:
	separation_anchors.clear()


func spawn_deco(
	texture: Texture2D,
	min_count: int,
	max_count: int,
	scale_min: Vector2,
	scale_max: Vector2,
	z: int,
	offset_y_min: float,
	offset_y_max: float,
	stratify: bool = false,
	min_separation: float = 0.0,
	floor_level: bool = false,
	collision_radius_frac: float = 0.0
) -> void:
	if texture == null or not is_instance_valid(decorations_root):
		return
	var n: int = randi_range(min_count, max_count)
	for _i in n:
		var pos: Vector2
		if min_separation > 0.0:
			pos = pick_deco_pos_separated(min_separation, stratify)
		elif stratify:
			## 小件散布：最多尝试 30 次，跳过固定禁区
			var ok := false
			for _t in 30:
				pos = random_world_pos_stratified()
				if not is_deco_pos_near_fixed(pos):
					ok = true
					break
			if not ok:
				pos = random_world_pos()
		else:
			pos = random_world_pos()
		var s := Sprite2D.new()
		s.texture = texture
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.centered = true
		s.z_as_relative = false
		s.position = pos
		s.scale = Vector2(
			randf_range(scale_min.x, scale_max.x),
			randf_range(scale_min.y, scale_max.y)
		)
		s.offset = Vector2(0.0, randf_range(offset_y_min, offset_y_max))
		if floor_level:
			## 地面凹陷类（草坑/坑洞）：固定 z，永远在角色底层，视觉像地面纹理
			s.z_index = z
		else:
			## 立体装饰 / 水体（石头/花/草/水塘）：以底部边缘 y 做深度排序
			## 底部 = pos.y + 纹理半高 * scale_y；玩家走到底部以南才会在前面
			var bottom_y := pos.y + texture.get_height() * s.scale.y * 0.5
			s.z_index = int(floor(bottom_y)) + z
		s.add_to_group("world_deco_auto")
		decorations_root.add_child(s)
		## 水塘需要碰撞体，玩家无法直接走进水里
		if collision_radius_frac > 0.0:
			var body := StaticBody2D.new()
			body.collision_layer = 1
			body.collision_mask = 0
			body.z_index = -999
			body.position = pos
			var cshape := CollisionShape2D.new()
			var circle := CircleShape2D.new()
			circle.radius = texture.get_width() * s.scale.x * collision_radius_frac
			cshape.shape = circle
			body.add_child(cshape)
			decorations_root.add_child(body)


func is_deco_pos_near_fixed(pos: Vector2) -> bool:
	for e in FIXED_EXCLUSIONS:
		if pos.distance_to(e[0] as Vector2) < (e[1] as float):
			return true
	return false


func deco_excluded_center() -> Vector2:
	var p: Node2D = get_player.call() as Node2D
	if is_instance_valid(p):
		return p.global_position
	return CFG.WORLD_OFFLINE_SPAWN


func pick_deco_pos_separated(sep: float, stratify: bool) -> Vector2:
	var excl := deco_excluded_center()
	var pos: Vector2
	for _t in 55:
		if stratify:
			pos = random_world_pos_stratified()
		else:
			pos = random_world_pos()
		if pos.distance_to(excl) < CFG.DECO_SPAWN_EXCLUDE_RADIUS:
			continue
		if is_deco_pos_near_fixed(pos):
			continue
		var ok: bool = true
		for a: Vector2 in separation_anchors:
			if pos.distance_to(a) < sep:
				ok = false
				break
		if ok:
			separation_anchors.append(pos)
			return pos
	## 兜底：仍不靠近出生点
	for _t2 in 20:
		pos = random_world_pos()
		if pos.distance_to(excl) >= CFG.DECO_SPAWN_EXCLUDE_RADIUS * 0.5 and not is_deco_pos_near_fixed(pos):
			separation_anchors.append(pos)
			return pos
	separation_anchors.append(random_world_pos())
	return separation_anchors[separation_anchors.size() - 1]


func random_world_pos() -> Vector2:
	var zone_pos: Vector2 = random_loaded_region_pos()
	if zone_pos.x != INF and zone_pos.y != INF:
		return zone_pos
	var r := CFG.WORLD_SPAWN_RECT
	return Vector2(
		randf_range(r.position.x, r.position.x + r.size.x),
		randf_range(r.position.y, r.position.y + r.size.y)
	)


func random_world_pos_stratified() -> Vector2:
	var zone_pos: Vector2 = random_loaded_region_pos()
	if zone_pos.x != INF and zone_pos.y != INF:
		return zone_pos
	var r := CFG.WORLD_SPAWN_RECT
	var cw: float = r.size.x / float(CFG.DECO_STRATIFY_COLS)
	var ch: float = r.size.y / float(CFG.DECO_STRATIFY_ROWS)
	var cx: int = randi() % CFG.DECO_STRATIFY_COLS
	var cy: int = randi() % CFG.DECO_STRATIFY_ROWS
	return Vector2(
		r.position.x + (float(cx) + randf()) * cw,
		r.position.y + (float(cy) + randf()) * ch
	)


func random_loaded_region_pos() -> Vector2:
	var regions: Dictionary = get_regions.call() as Dictionary
	if regions.is_empty():
		return Vector2(INF, INF)
	var candidates: Array[Vector2] = []
	for key in regions.keys():
		var row: Dictionary = regions[key] as Dictionary
		var node: Node2D = row.get("node") as Node2D
		if not is_instance_valid(node):
			continue
		var cs: CollisionShape2D = node.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if not is_instance_valid(cs):
			continue
		if not (cs.shape is RectangleShape2D):
			continue
		var rect_shape: RectangleShape2D = cs.shape as RectangleShape2D
		var half: Vector2 = rect_shape.size * 0.5
		var local: Vector2 = cs.position + Vector2(randf_range(-half.x, half.x), randf_range(-half.y, half.y))
		candidates.append(node.to_global(local))
	if candidates.is_empty():
		return Vector2(INF, INF)
	return candidates[randi() % candidates.size()]


func spawn_loot_drops(at: Vector2, reward_xp: int) -> void:
	if bool(is_cloud.call()):
		return
	if not is_instance_valid(loot_drops_root):
		return
	for row_any in LOOT_TABLE:
		var row: Dictionary = row_any
		var chance: float = float(row.get("chance", 1.0))
		var count: int = 1
		if chance >= 1.0:
			## 必掉项：数量 1～2（原来写死 1 + randi() % 2）
			count = 1 + randi() % 2
		else:
			if randf() >= chance:
				continue
		for _i in count:
			var pick_scene: PackedScene = CURRENCY_SCENE if str(row.get("scene", "material")) == "currency" else MATERIAL_SCENE
			var inst: Node2D = pick_scene.instantiate() as Node2D
			loot_drops_root.add_child(inst)
			var sx: float = float(row.get("sx", 20.0))
			var dy_min: float = float(row.get("dy_min", -20.0))
			var dy_max: float = float(row.get("dy_max", 10.0))
			inst.global_position = at + Vector2(randf_range(-sx, sx), randf_range(dy_min, dy_max))
			inst.set("item_id", str(row.get("id", "")))
			inst.set("display_name", str(row.get("name", "")))
			var a_min: int = int(row.get("a_min", 1))
			var a_max: int = int(row.get("a_max", 1))
			var amount: int = 0
			if a_max > a_min:
				amount = a_min + randi() % (a_max - a_min + 1)
			else:
				amount = a_min
			inst.set("amount", amount)
			if bool(row.get("xp_orb", false)):
				var bonus: int = clampi(2 + int(floor(float(reward_xp) / 10.0)), 2, 12)
				inst.set("bonus_xp", bonus)
			else:
				inst.set("bonus_xp", 0)
