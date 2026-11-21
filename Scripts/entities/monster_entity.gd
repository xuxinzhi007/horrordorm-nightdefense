extends Node2D
class_name MonsterEntity

## 战斗怪物的公共契约。
## 普通/恶魔/喷吐/巨兽四个变体脚本都继承本类，并各自实现下面这些方法。
## 调用方（world_scene / survivor_arena）只依赖这里的类型签名，
## 不再用 has_method("...") 探测能力——签名缺失会在解析阶段直接报错。
##
## 注意：只有战斗怪物继承本类。中立生物（neutral_creature）不在 world_monster 组，
## 也不参与受击流程，保持独立。

## 设置追击目标（玩家节点）。
func set_aggro_target(_target: Node2D) -> void:
	pass


## 当前是否允许对玩家造成接触伤害。
func can_damage_player_on_contact() -> bool:
	return false


## 是否处于冲刺攻击（冲刺时不重复判定接触伤害）。
func is_charge_attacking() -> bool:
	return false


## 朝指定方向播放攻击动作。
func play_attack_anim(_toward_dir: Vector2) -> void:
	pass


## 承受一次伤害。
func take_damage(_amount: int) -> void:
	pass


## 让头顶血条可见若干秒。
func reveal_hp_bar(_seconds: float = 2.4) -> void:
	pass


## 由场景的统一 MonsterDirector 每帧调用（怪物自己不再挂 _process）。
## 子类把原来的 _process 改名成 tick 即可，逻辑不用改。
func tick(_delta: float) -> void:
	pass
