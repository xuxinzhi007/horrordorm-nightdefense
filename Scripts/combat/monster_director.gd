extends RefCounted
class_name MonsterDirector

## 怪物 AI 统一驱动：由大世界 / 试炼的 _process 每帧调用一次，
## 遍历怪物容器里的 MonsterEntity 逐个 tick，代替「每只怪各自挂 _process」。
## 好处：怪物数量上升时不会线性增加引擎的节点处理回调，顺序也可控（按容器子节点顺序）。


static func tick_children(parent: Node, delta: float) -> void:
	if not is_instance_valid(parent):
		return
	for c in parent.get_children():
		if c is MonsterEntity:
			(c as MonsterEntity).tick(delta)


## 需要遍历 group（例如怪物不在单一容器里）时使用，调用方自己传 group 结果。
static func tick_list(monsters: Array, delta: float) -> void:
	for m in monsters:
		if m is MonsterEntity and is_instance_valid(m):
			(m as MonsterEntity).tick(delta)
