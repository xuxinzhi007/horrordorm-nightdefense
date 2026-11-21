extends RefCounted
class_name WorldRegionGraph

## 区域图查询（纯函数）：区域表 / 已加载节点 / 几何矩形 / 邻接方向 / 混合标记。
## 原来这些查询散在 world_scene 里、每次都读场景字段，现在统一成
## 「把数据传进来、返回结果」的形式，方便复用与单测。
##
## 约定：entries 是场景的区域表（每条含 id / position），loaded 是
## {区域 id: {node: Node2D}}，都只读不写。

const CFG := preload("res://Scripts/world/world_scene_config.gd")


static func entry_by_id(entries: Array, id: String) -> Dictionary:
	for entry in entries:
		if str(entry.get("id", "")) == id:
			return entry
	return {}


static func loaded_node(loaded: Dictionary, id: String) -> Node2D:
	var row_any: Variant = loaded.get(id, {})
	if row_any is Dictionary:
		return (row_any as Dictionary).get("node") as Node2D
	return null


static func camera_frame_size(loaded: Dictionary, id: String) -> Vector2:
	var zone: Node2D = loaded_node(loaded, id)
	if is_instance_valid(zone):
		var meta: Node = zone.get_node_or_null("MapMeta")
		if is_instance_valid(meta):
			var meta_size: Variant = meta.get("camera_frame_size")
			if meta_size is Vector2 and (meta_size as Vector2).x > 1.0 and (meta_size as Vector2).y > 1.0:
				return meta_size as Vector2
	return CFG.REGION_MAP_SIZES.get(id, Vector2.ZERO)


static func play_rect(loaded: Dictionary, id: String, single_world_mode: bool) -> Rect2:
	if single_world_mode and id != "world_main":
		var zone_multi: Node2D = loaded_node(loaded, id)
		var frame_size: Vector2 = camera_frame_size(loaded, id)
		if is_instance_valid(zone_multi) and frame_size.x > 1.0 and frame_size.y > 1.0:
			return Rect2(zone_multi.global_position - frame_size * 0.5, frame_size)
	var zone: Node2D = loaded_node(loaded, id)
	if is_instance_valid(zone):
		var cs: CollisionShape2D = zone.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if is_instance_valid(cs) and cs.shape is RectangleShape2D:
			var sz: Vector2 = (cs.shape as RectangleShape2D).size
			var p0: Vector2 = cs.to_global(-sz * 0.5)
			var p1: Vector2 = cs.to_global(sz * 0.5)
			var top_left := Vector2(minf(p0.x, p1.x), minf(p0.y, p1.y))
			var bottom_right := Vector2(maxf(p0.x, p1.x), maxf(p0.y, p1.y))
			return Rect2(top_left, bottom_right - top_left)
	return Rect2()


static func has_spawn_root(loaded: Dictionary, id: String, root_name: String) -> bool:
	if id == "world_main":
		return false
	var zone: Node2D = loaded_node(loaded, id)
	if not is_instance_valid(zone):
		return false
	return is_instance_valid(zone.get_node_or_null(root_name))


static func rect_by_id(entries: Array, id: String) -> Rect2:
	var entry: Dictionary = entry_by_id(entries, id)
	if entry.is_empty():
		return Rect2()
	var center: Vector2 = entry.get("position", Vector2.ZERO)
	var size: Vector2 = CFG.REGION_MAP_SIZES.get(id, Vector2(320.0, 220.0))
	return Rect2(center - size * 0.5, size)


static func spawn_global(loaded: Dictionary, region_id: String, spawn_name: String) -> Vector2:
	if not loaded.has(region_id):
		return Vector2.INF
	var row_any: Variant = loaded.get(region_id, {})
	if not (row_any is Dictionary):
		return Vector2.INF
	var row: Dictionary = row_any as Dictionary
	var zone: Node2D = row.get("node") as Node2D
	if not is_instance_valid(zone):
		return Vector2.INF
	var marker: Marker2D = zone.get_node_or_null("EntrySpawns/%s" % spawn_name) as Marker2D
	if marker == null:
		return Vector2.INF
	return marker.global_position


## 按方向挑最近的邻接区域（取该方向上坐标偏移最大的那个）
static func neighbor_in_direction(entries: Array, id: String, dir: String) -> String:
	var src_entry: Dictionary = entry_by_id(entries, id)
	if src_entry.is_empty():
		return ""
	var src_center: Vector2 = src_entry.get("position", Vector2.ZERO)
	var ns: Variant = CFG.REGION_NEIGHBORS.get(id, [])
	if not (ns is Array):
		return ""
	var best_id: String = ""
	var best_score: float = -INF
	for nid_any in ns as Array:
		var nid: String = str(nid_any)
		var dst_entry: Dictionary = entry_by_id(entries, nid)
		if dst_entry.is_empty():
			continue
		var delta: Vector2 = dst_entry.get("position", Vector2.ZERO) - src_center
		var score: float = -INF
		if dir == "left":
			score = -delta.x if delta.x < 0.0 else -INF
		elif dir == "right":
			score = delta.x if delta.x > 0.0 else -INF
		elif dir == "top":
			score = -delta.y if delta.y < 0.0 else -INF
		elif dir == "bottom":
			score = delta.y if delta.y > 0.0 else -INF
		if score > best_score:
			best_score = score
			best_id = nid
	return best_id


## 四向是否有相邻区域（世界边缘视觉/雾效用它决定哪一侧要画接缝）
static func blend_flags(entries: Array, id: String) -> Dictionary:
	var out := {"left": false, "right": false, "top": false, "bottom": false}
	var src: Dictionary = entry_by_id(entries, id)
	if src.is_empty():
		return out
	var center: Vector2 = src.get("position", Vector2.ZERO)
	var ns: Variant = CFG.REGION_NEIGHBORS.get(id, [])
	if not (ns is Array):
		return out
	for nid_any in ns as Array:
		var nid: String = str(nid_any)
		var dst: Dictionary = entry_by_id(entries, nid)
		if dst.is_empty():
			continue
		var dc: Vector2 = dst.get("position", Vector2.ZERO) - center
		if absf(dc.x) >= absf(dc.y):
			if dc.x > 0.0:
				out["right"] = true
			else:
				out["left"] = true
		else:
			if dc.y > 0.0:
				out["bottom"] = true
			else:
				out["top"] = true
	return out


static func nearest_entry(entries: Array, ppos: Vector2) -> Dictionary:
	var nearest: Dictionary = {}
	var best: float = INF
	for entry in entries:
		var center: Vector2 = entry["position"]
		var d2: float = center.distance_squared_to(ppos)
		if d2 < best:
			best = d2
			nearest = entry
	return nearest


## 玩家当前落在哪个区域：优先保持当前区域，其次按矩形命中，最后取最近。
static func resolve_current_id(entries: Array, current_id: String, ppos: Vector2, strict_single_active: bool) -> String:
	if strict_single_active:
		if not current_id.is_empty():
			var current_rect: Rect2 = rect_by_id(entries, current_id)
			if current_rect.size.x > 0.0 and current_rect.has_point(ppos):
				return current_id
		for entry in entries:
			var id: String = str(entry.get("id", ""))
			var rr: Rect2 = rect_by_id(entries, id)
			if rr.size.x > 0.0 and rr.has_point(ppos):
				return id
		var nearest_strict: Dictionary = nearest_entry(entries, ppos)
		var nearest_id: String = str(nearest_strict.get("id", ""))
		if not nearest_id.is_empty():
			return nearest_id
		return current_id if not current_id.is_empty() else "plaza"
	if not current_id.is_empty():
		var keep_rect: Rect2 = rect_by_id(entries, current_id)
		if keep_rect.size.x > 0.0 and keep_rect.has_point(ppos):
			return current_id
	for entry in entries:
		var id: String = str(entry.get("id", ""))
		var rr: Rect2 = rect_by_id(entries, id)
		if rr.size.x > 0.0 and rr.has_point(ppos):
			return id
	var nearest: Dictionary = nearest_entry(entries, ppos)
	return str(nearest.get("id", ""))
