extends RefCounted
class_name NpcRoster

## 世界广场 NPC 花名册（纯数据）。
## world_scene._spawn_npcs 原来是 150 行硬编码，现在只负责「按表摆人」。
## 每条字段：
##   id       锚点 id（供后面的 NPC 用 anchor + offset 相对定位）
##   marker   [根节点名, 标记名, 兜底坐标] —— 走场景里的 NpcSpawns 标记点
##   anchor   相对哪个已有 id 定位（空 = 用 marker）
##   offset   相对 anchor 的偏移
##   patrol   巡逻路径（相对出生点的偏移数组，空 = 不巡逻）
##   label / message / profile  —— 显示名、开场白、NPC 档案

const TEX_BLUE_MALE: Texture2D = preload("res://Assets/npc/npc_male_blue.webp")
const TEX_BROWN_MALE: Texture2D = preload("res://Assets/npc/npc_male_brown.webp")
const TEX_RED_MALE: Texture2D = preload("res://Assets/npc/npc_male_red.webp")
const TEX_STUDENT_MALE: Texture2D = preload("res://Assets/npc/npc_male_student.webp")
const TEX_ORANGE_FEMALE: Texture2D = preload("res://Assets/npc/npc_female_orange.webp")
const TEX_GUARD_MALE: Texture2D = preload("res://Assets/npc/npc_guard.webp")
const TEX_REDHAIR_FEMALE: Texture2D = preload("res://Assets/npc/npc_female_red.webp")
const TEX_YELLOW_MALE: Texture2D = preload("res://Assets/npc/npc_male_yellow.webp")


static func entries() -> Array:
	return [
		{
			"id": "shop_peach",
			"marker": ["NpcSpawns", "ShopSpawn", Vector2(380, 220)],
			"patrol": PackedVector2Array([
				Vector2(-85, -62), Vector2(85, -62), Vector2(85, 62), Vector2(-85, 62)
			]),
			"label": "店员小桃",
			"message": "欢迎光临～今天推荐的是草莓牛奶蛋糕哦！",
			"profile": {
				"key": "shop_peach",
				"personality": "热情外向",
				"portrait": TEX_ORANGE_FEMALE,
				"dialog_pool": PackedStringArray([
					"欢迎欢迎！今天补给打折，记得看看背包。",
					"你看起来很有潜力，要不要试试新武器？",
					"冒险前先整备，才不会手忙脚乱哦。"
				])
			}
		},
		{
			"id": "traveler_miffy",
			"marker": ["NpcSpawns", "TravelerSpawn", Vector2(860, 300)],
			"patrol": PackedVector2Array([
				Vector2(0, 0), Vector2(150, 0), Vector2(150, 120), Vector2(-150, 120), Vector2(-150, 0)
			]),
			"label": "旅人米菲",
			"message": "世界好大呀……你也来散步吗？",
			"profile": {
				"key": "traveler_miffy",
				"personality": "好奇探索",
				"portrait": TEX_REDHAIR_FEMALE,
				"dialog_pool": PackedStringArray([
					"我在找传说中的风铃谷，听说那边怪物很少。",
					"地图边缘别乱冲，先确认补给再出发。",
					"如果你遇到奇怪脚印，记得回来告诉我。"
				])
			}
		},
		{
			"id": "guide_lulu",
			"marker": ["NpcSpawns", "GuideSpawn", Vector2(520, 480)],
			"patrol": PackedVector2Array([
				Vector2(-68, -18), Vector2(72, -20), Vector2(86, 58), Vector2(-38, 70)
			]),
			"label": "向导露露",
			"message": "靠近 NPC 后点右下角「对话」或键盘 E。云端联机时头顶会显示各自身份昵称。",
			"profile": {
				"key": "guide_lulu",
				"personality": "耐心教学",
				"portrait": TEX_BLUE_MALE,
				"dialog_pool": PackedStringArray([
					"新手建议：先熟悉闪避，再练技能连招。",
					"地图打开后可以查看当前区域生物数量。",
					"远程职业开自动索敌会更稳，但手动瞄准上限更高。"
				])
			}
		},
		{
			"id": "sheriff_ron",
			"anchor": "guide_lulu",
			"offset": Vector2(-210, -80),
			"patrol": PackedVector2Array([
				Vector2(-46, -34), Vector2(46, -34), Vector2(46, 34), Vector2(-46, 34)
			]),
			"label": "治安官罗恩",
			"message": "最近野外怪物活动频繁，外出注意安全。",
			"profile": {
				"key": "sheriff_ron",
				"personality": "严谨负责",
				"portrait": TEX_GUARD_MALE,
				"dialog_pool": PackedStringArray([
					"治安公告：遇到成群怪物请优先拉开距离。",
					"我会记录巡逻路线，你负责清理突发威胁。",
					"夜晚能见度差，建议别单独深入野外。"
				])
			}
		},
		{
			"id": "apprentice_evan",
			"anchor": "traveler_miffy",
			"offset": Vector2(120, -110),
			"patrol": PackedVector2Array([
				Vector2(-40, -28), Vector2(40, -28), Vector2(40, 28), Vector2(-40, 28)
			]),
			"label": "学徒艾文",
			"message": "我在练习弓箭，你要不要一起试试？",
			"profile": {
				"key": "apprentice_evan",
				"personality": "认真内向",
				"portrait": TEX_STUDENT_MALE,
				"dialog_pool": PackedStringArray([
					"老师说，稳定比花哨更重要。",
					"我总会在紧张时射偏……你有诀窍吗？",
					"等我练成了，也想去试炼场挑战。"
				])
			}
		},
		{
			"id": "hunter_bray",
			"anchor": "shop_peach",
			"offset": Vector2(190, -120),
			"patrol": PackedVector2Array([
				Vector2(-52, -24), Vector2(52, -24), Vector2(52, 24), Vector2(-52, 24)
			]),
			"label": "猎手布雷",
			"message": "风向不错，今天应该能追到好猎物。",
			"profile": {
				"key": "hunter_bray",
				"personality": "冷静果断",
				"portrait": TEX_BROWN_MALE,
				"dialog_pool": PackedStringArray([
					"别急着冲，先看怪物走位再出手。",
					"弓箭要留节奏，贪输出容易被反打。",
					"你要是去南郊，顺便帮我留意大型足迹。"
				])
			}
		},
		{
			"id": "bard_selene",
			"anchor": "guide_lulu",
			"offset": Vector2(220, 70),
			"patrol": PackedVector2Array([
				Vector2(-34, -26), Vector2(34, -26), Vector2(34, 26), Vector2(-34, 26)
			]),
			"label": "吟游诗人赛琳",
			"message": "故事和战斗一样，都需要节奏。",
			"profile": {
				"key": "bard_selene",
				"personality": "浪漫开朗",
				"portrait": TEX_YELLOW_MALE,
				"dialog_pool": PackedStringArray([
					"听说你刚打出漂亮连击？这值得写进歌里。",
					"每次归来都多一点成长，这就是冒险的意义。",
					"当你迷茫时，先回广场听听风声。"
				])
			}
		},
		{
			"id": "scout_lake",
			"anchor": "traveler_miffy",
			"offset": Vector2(-170, -90),
			"patrol": PackedVector2Array([
				Vector2(-36, -26), Vector2(36, -26), Vector2(36, 26), Vector2(-36, 26)
			]),
			"label": "侦察员莱克",
			"message": "我刚从南边回来，那边路况还算安全。",
			"profile": {
				"key": "scout_lake",
				"personality": "谨慎机敏",
				"portrait": TEX_RED_MALE,
				"dialog_pool": PackedStringArray([
					"远处怪群移动很快，别被包夹。",
					"你如果要赶路，优先清掉侧翼威胁。",
					"我会继续侦察，晚点给你新情报。"
				])
			}
		}
	]
