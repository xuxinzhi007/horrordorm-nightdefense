# Moe World 架构收拢方案

## 目标

把当前“多地图拼接 + 功能并行堆叠”的工程，收拢为一条可验证的单地图 MVP，再按模块逐步扩展。

## 当前基线

- 正式运行入口：`Scenes/ui/HallScene.tscn`
- 当前玩法地图：`Scenes/WorldScene.tscn` / `world_main`
- 暂停扩展：`east_market`、`south_trail`、`coming_soon`、`plaza`
- 旧区域场景先保留，不在未完成引用审计前直接删除

## 开发顺序

### 1. 架构

- 根场景只负责生命周期和模块编排。
- 新行为放入 `Scripts/features/`、`Scripts/entities/`、`Scripts/shared/` 或 `Scripts/data/`。
- 不继续扩写 `world_scene.gd`、`survivor_arena.gd`、`hall_scene.gd`。
- 保持 `CharacterBuild`、`PlayerInventory`、`QuestManager` 的全局服务边界。

### 2. 设计

只设计一张地图的出生点、NPC 区、战斗区、商店区和试炼入口，先明确玩家五分钟内的目标路径。

### 3. 研发

先用现有资源完成“进入世界 → 接任务 → 战斗 → 拾取 → 领奖 → 进入试炼”的灰盒闭环。

### 4. 测试

先做场景切换、任务状态、背包奖励、死亡恢复、重复进出和 PC/移动端输入回归，再扩展内容。

### 5. 美术

玩法和布局验收后，再替换地面、NPC、怪物、建筑、特效和 UI 资源，避免重复返工。

## 第一轮收拢结果

- 默认关闭历史区域出口。
- 全屏地图默认只表达当前 `world_main`，不再展示未实现的相邻区域关系。
- 历史地图保留为候选扩展，不影响当前单地图流程。

## 下一步验收

1. 大厅进入 `WorldScene` 后只能在 `world_main` 活动。
2. 地图边缘不会切换到历史区域。
3. NPC、怪物、掉落、商店和试炼入口不受影响。
4. 打开地图时只显示当前地图信息。
5. 反复进出世界无新增报错或重复信号。
