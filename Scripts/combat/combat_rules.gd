extends RefCounted
class_name CombatRules

## 纯函数战斗规则库：只做「选目标 / 判定命中」，不扣血、不播放特效、不碰 UI。
## 世界（2D）、试炼（2D）、3D 入口三处共用同一套几何判定，避免同一个技能维护三份循环。
## 所有入参都由调用方传入（半径、长度、宽度、范围），因此各场景可以保留自己的数值调参。


# ---------------------------------------------------------------------------
# 2D
# ---------------------------------------------------------------------------

## 从任意节点列表里筛出存活的战斗怪物；调用方传 group 结果或容器 children 都可以。
static func collect_monsters(nodes: Array) -> Array[MonsterEntity]:
	var out: Array[MonsterEntity] = []
	for n in nodes:
		if n is MonsterEntity and is_instance_valid(n):
			out.append(n as MonsterEntity)
	return out


## 圆形范围命中（弧光震荡、近战挥砍、法师 AOE 都是同一判定）。
static func circle_targets(center: Vector2, radius: float, monsters: Array[MonsterEntity]) -> Array[MonsterEntity]:
	var out: Array[MonsterEntity] = []
	var r2: float = radius * radius
	for m in monsters:
		if not is_instance_valid(m):
			continue
		if center.distance_squared_to(m.global_position) <= r2:
			out.append(m)
	return out


## 胶囊/矩形条命中：以 origin 为起点、dir 为朝向的贯穿之矛。
## 判定方式：把怪物投影到「矛的中心线」，纵向偏移 <= length/2、横向偏移 <= half_width。
static func lance_targets(
	origin: Vector2,
	dir: Vector2,
	length: float,
	half_width: float,
	monsters: Array[MonsterEntity]
) -> Array[MonsterEntity]:
	var out: Array[MonsterEntity] = []
	var axis: Vector2 = dir.normalized() if dir.length_squared() > 0.0 else Vector2.RIGHT
	var center: Vector2 = origin + axis * (length * 0.5)
	var side_axis: Vector2 = Vector2(-axis.y, axis.x)
	for m in monsters:
		if not is_instance_valid(m):
			continue
		var rel: Vector2 = m.global_position - center
		var proj: float = rel.dot(axis)
		var side: float = absf(rel.dot(side_axis))
		if absf(proj) <= length * 0.5 and side <= half_width:
			out.append(m)
	return out


## 最近目标：max_dist 以内距离最小者，没有则返回 null（弓箭/法师自动锁定共用）。
static func nearest(origin: Vector2, max_dist: float, monsters: Array[MonsterEntity]) -> MonsterEntity:
	var best: MonsterEntity = null
	var best_d2: float = max_dist * max_dist
	for m in monsters:
		if not is_instance_valid(m):
			continue
		var d2: float = origin.distance_squared_to(m.global_position)
		if d2 < best_d2:
			best_d2 = d2
			best = m
	return best


## 接触判定：用于「怪物撞到玩家」这一类近身体检。
static func contact_hit(player_pos: Vector2, monster_pos: Vector2, range_px: float) -> bool:
	return player_pos.distance_squared_to(monster_pos) <= range_px * range_px


# ---------------------------------------------------------------------------
# 3D（World3D_Main 使用）
# ---------------------------------------------------------------------------

static func collect_monsters_3d(nodes: Array) -> Array[MonsterEntity3D]:
	var out: Array[MonsterEntity3D] = []
	for n in nodes:
		if n is MonsterEntity3D and is_instance_valid(n):
			out.append(n as MonsterEntity3D)
	return out


static func sphere_targets_3d(center: Vector3, radius: float, monsters: Array[MonsterEntity3D]) -> Array[MonsterEntity3D]:
	var out: Array[MonsterEntity3D] = []
	var r2: float = radius * radius
	for m in monsters:
		if not is_instance_valid(m):
			continue
		if center.distance_squared_to(m.global_position) <= r2:
			out.append(m)
	return out


static func nearest_3d(origin: Vector3, max_dist: float, monsters: Array[MonsterEntity3D]) -> MonsterEntity3D:
	var best: MonsterEntity3D = null
	var best_d2: float = max_dist * max_dist
	for m in monsters:
		if not is_instance_valid(m):
			continue
		var d2: float = origin.distance_squared_to(m.global_position)
		if d2 < best_d2:
			best_d2 = d2
			best = m
	return best


static func contact_hit_3d(player_pos: Vector3, monster_pos: Vector3, range_m: float) -> bool:
	return player_pos.distance_squared_to(monster_pos) <= range_m * range_m
