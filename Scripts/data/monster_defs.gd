extends RefCounted
class_name MonsterDefs

## 怪物数值表：世界刷怪 / 试炼刷怪 / 3D 入口三处共用同一份「怪种目录」。
## 场景资源用 preload 常量（保持与原来一致的加载时机），数值用表驱动，
## 调平衡时只改这里，不用再翻三份 if/elif。

# --- 2D 世界可用怪种 -------------------------------------------------------
const BRUTE_MONSTER_SCENE := preload("res://Scenes/actors/monsters/BruteMonster.tscn")
const DEMON_MONSTER_SCENE := preload("res://Scenes/actors/monsters/DemonMonster.tscn")
const SPITTER_MONSTER_SCENE := preload("res://Scenes/actors/monsters/SpitterMonster.tscn")
const MONSTER_SCENE := preload("res://Scenes/actors/monsters/Monster.tscn")
const GOBLIN_SCENE := preload("res://Scenes/actors/monsters/GoblinMonster.tscn")
const GOBLIN_MAGE_SCENE := preload("res://Scenes/actors/monsters/GoblinMage.tscn")
const GOBLIN_ARCHER_SCENE := preload("res://Scenes/actors/monsters/GoblinArcher.tscn")
const BAT_SCENE := preload("res://Scenes/actors/monsters/BatMonster.tscn")
const RAT_SCENE := preload("res://Scenes/actors/monsters/RatMonster.tscn")
const SLIME_GREEN_SCENE := preload("res://Scenes/actors/monsters/SlimeGreen.tscn")
const SLIME_RED_SCENE := preload("res://Scenes/actors/monsters/SlimeRed.tscn")
const SLIME_BROWN_SCENE := preload("res://Scenes/actors/monsters/SlimeBrown.tscn")
const SLIME_BLUE_SCENE := preload("res://Scenes/actors/monsters/SlimeBlue.tscn")

# --- 3D 入口 --------------------------------------------------------------
const SLIME_3D_SCENE := preload("res://Scenes/actors/monsters3d/Slime3D.tscn")


## 世界刷怪表。weight 之和必须为 1.0（对应原来的累计阈值）。
## hp   = hp_base + i * hp_step
## 奖励 = max(reward_floor, reward_base + (i % 4) * reward_step)
## 速度 = speed_base + (i % 3) * speed_step
## 等级 = level_base + (i % level_mod)
const WORLD_ROSTER: Array[Dictionary] = [
	{"id": "brute_boss", "weight": 0.08, "hp_base": 260, "hp_step": 20,
		"reward_base": 64, "reward_step": 10, "reward_floor": 0,
		"speed_base": 44.0, "speed_step": 0.0,
		"level_base": 18, "level_mod": 5,
		"display_name": "深渊统领", "is_boss": true},
	{"id": "brute", "weight": 0.06, "hp_base": 76, "hp_step": 9,
		"reward_base": 22, "reward_step": 4, "reward_floor": 16,
		"speed_base": 40.0, "speed_step": 5.0,
		"level_base": 10, "level_mod": 5},
	{"id": "goblin_mage", "weight": 0.06, "hp_base": 48, "hp_step": 7,
		"reward_base": 24, "reward_step": 4, "reward_floor": 16,
		"speed_base": 58.0, "speed_step": 6.0,
		"level_base": 9, "level_mod": 4},
	{"id": "goblin_archer", "weight": 0.08, "hp_base": 52, "hp_step": 7,
		"reward_base": 22, "reward_step": 4, "reward_floor": 14,
		"speed_base": 63.0, "speed_step": 7.0,
		"level_base": 8, "level_mod": 4},
	{"id": "goblin", "weight": 0.08, "hp_base": 56, "hp_step": 8,
		"reward_base": 20, "reward_step": 3, "reward_floor": 13,
		"speed_base": 62.0, "speed_step": 6.0,
		"level_base": 7, "level_mod": 4},
	{"id": "bat", "weight": 0.08, "hp_base": 34, "hp_step": 5,
		"reward_base": 15, "reward_step": 3, "reward_floor": 10,
		"speed_base": 70.0, "speed_step": 9.0,
		"level_base": 6, "level_mod": 3},
	{"id": "rat", "weight": 0.08, "hp_base": 30, "hp_step": 5,
		"reward_base": 13, "reward_step": 3, "reward_floor": 9,
		"speed_base": 62.0, "speed_step": 8.0,
		"level_base": 5, "level_mod": 3},
	{"id": "slime_red", "weight": 0.08, "hp_base": 42, "hp_step": 6,
		"reward_base": 12, "reward_step": 3, "reward_floor": 8,
		"speed_base": 56.0, "speed_step": 7.0,
		"level_base": 4, "level_mod": 3},
	{"id": "slime_blue", "weight": 0.08, "hp_base": 40, "hp_step": 6,
		"reward_base": 12, "reward_step": 3, "reward_floor": 8,
		"speed_base": 60.0, "speed_step": 8.0,
		"level_base": 4, "level_mod": 3},
	{"id": "slime_brown", "weight": 0.08, "hp_base": 46, "hp_step": 7,
		"reward_base": 12, "reward_step": 3, "reward_floor": 8,
		"speed_base": 50.0, "speed_step": 6.0,
		"level_base": 3, "level_mod": 3},
	{"id": "slime_green", "weight": 0.08, "hp_base": 38, "hp_step": 6,
		"reward_base": 11, "reward_step": 3, "reward_floor": 7,
		"speed_base": 54.0, "speed_step": 6.0,
		"level_base": 3, "level_mod": 3},
	{"id": "demon", "weight": 0.06, "hp_base": 45, "hp_step": 10,
		"reward_base": 18, "reward_step": 5, "reward_floor": 10,
		"speed_base": 58.0, "speed_step": 12.0,
		"level_base": 7, "level_mod": 4},
	{"id": "spitter", "weight": 0.06, "hp_base": 34, "hp_step": 6,
		"reward_base": 14, "reward_step": 3, "reward_floor": 9,
		"speed_base": 54.0, "speed_step": 7.0,
		"level_base": 6, "level_mod": 4},
	{"id": "slime", "weight": 0.04, "hp_base": 28, "hp_step": 6,
		"reward_base": 8, "reward_step": 3, "reward_floor": 5,
		"speed_base": 48.0, "speed_step": 8.0,
		"level_base": 3, "level_mod": 3},
]

## 试炼刷怪表。hp / 速度 / 奖励都按波次 wave 线性成长，速度有上限（避免后期追不上）。
const TRIAL_ROSTER: Array[Dictionary] = [
	{"id": "brute", "weight": 0.15, "hp_base": 54, "hp_wave": 16,
		"speed_base": 38.0, "speed_wave": 2.4, "speed_cap": 30.0,
		"reward_base": 9, "reward_wave": 3, "reward_floor": 7,
		"level_base": 8},
	{"id": "demon", "weight": 0.21, "hp_base": 34, "hp_wave": 12,
		"speed_base": 56.0, "speed_wave": 3.2, "speed_cap": 38.0,
		"reward_base": 6, "reward_wave": 2, "reward_floor": 5,
		"level_base": 6},
	{"id": "spitter", "weight": 0.22, "hp_base": 26, "hp_wave": 9,
		"speed_base": 50.0, "speed_wave": 2.6, "speed_cap": 32.0,
		"reward_base": 6, "reward_wave": 2, "reward_floor": 5,
		"level_base": 5},
	{"id": "slime", "weight": 0.42, "hp_base": 18, "hp_wave": 10,
		"speed_base": 46.0, "speed_wave": 3.5, "speed_cap": 40.0,
		"reward_base": 4, "reward_wave": 2, "reward_floor": 3,
		"level_base": 2},
]


## id → 场景资源。表里只存 id，避免 const 字典引用 preload 常量时被判为非恒定表达式。
static func scene_for(id: String) -> PackedScene:
	match id:
		"brute", "brute_boss":
			return BRUTE_MONSTER_SCENE
		"demon":
			return DEMON_MONSTER_SCENE
		"spitter":
			return SPITTER_MONSTER_SCENE
		"slime":
			return MONSTER_SCENE
		"goblin":
			return GOBLIN_SCENE
		"goblin_mage":
			return GOBLIN_MAGE_SCENE
		"goblin_archer":
			return GOBLIN_ARCHER_SCENE
		"bat":
			return BAT_SCENE
		"rat":
			return RAT_SCENE
		"slime_green":
			return SLIME_GREEN_SCENE
		"slime_red":
			return SLIME_RED_SCENE
		"slime_brown":
			return SLIME_BROWN_SCENE
		"slime_blue":
			return SLIME_BLUE_SCENE
	return null


## 世界刷怪：按 roll ∈ [0,1) 选怪种，再按 batch 序号 i 算出数值。
## 返回 {scene, id, max_hp, reward, speed, level, display_name, is_boss}
static func world_spawn(roll: float, i: int) -> Dictionary:
	var entry: Dictionary = _pick(WORLD_ROSTER, roll)
	var id: String = str(entry["id"])
	return {
		"scene": scene_for(id),
		"id": id,
		"max_hp": int(entry["hp_base"]) + i * int(entry["hp_step"]),
		"reward": maxi(int(entry["reward_floor"]), int(entry["reward_base"]) + (i % 4) * int(entry["reward_step"])),
		"speed": float(entry["speed_base"]) + float(i % 3) * float(entry["speed_step"]),
		"level": int(entry["level_base"]) + (i % int(entry["level_mod"])),
		"display_name": str(entry.get("display_name", "")),
		"is_boss": bool(entry.get("is_boss", false)),
	}


## 试炼刷怪：按 roll 选怪种，再按波次 wave 算数值。
## 返回 {scene, id, max_hp, reward, speed, level}
static func trial_spawn(roll: float, wave: int) -> Dictionary:
	var entry: Dictionary = _pick(TRIAL_ROSTER, roll)
	var id: String = str(entry["id"])
	return {
		"scene": scene_for(id),
		"id": id,
		"max_hp": int(entry["hp_base"]) + wave * int(entry["hp_wave"]),
		"reward": maxi(int(entry["reward_floor"]), int(entry["reward_base"]) + wave * int(entry["reward_wave"])),
		"speed": float(entry["speed_base"]) + minf(float(entry["speed_cap"]), float(wave) * float(entry["speed_wave"])),
		"level": int(entry["level_base"]) + wave,
	}


static func _pick(roster: Array[Dictionary], roll: float) -> Dictionary:
	var acc: float = 0.0
	for entry in roster:
		acc += float(entry["weight"])
		if roll < acc:
			return entry
	return roster[roster.size() - 1]
