# Moe World 项目治理规则

适用范围：本规则适用于 `D:\godot_data\moe_world` 全仓库，目标是约束 Godot 4.6 项目的结构演进、降低继续堆脚本和拼 UI 的风险。

## 1. 基础原则

- 引擎标准统一按 Godot `4.6` 执行；文档、注释、需求单不得继续写 `4.4`。
- 优先做“收口”和“拆分”，不做无边界功能堆叠。
- 新功能默认先找现有模块归属，找不到才新增模块；禁止直接塞进巨型脚本。
- UI 布局优先放 `.tscn`，脚本只负责行为、绑定、状态同步。
- 静态配置优先使用 `Resource`、`ConfigFile` 或独立配置脚本，不把运行态数据散落在场景脚本里。

## 2. 当前高风险文件

以下文件视为“限制扩写文件”，原则上只允许拆分、收口、修 bug，不允许继续堆新职责：

- `Scripts/world/world_scene.gd`
- `Scripts/survivor/survivor_arena.gd`
- `Scripts/meta/hall_scene.gd`
- `Scripts/player/player.gd`
- `Scripts/ui/character_build_panel.gd`

规则：

- 单次需求若要修改以上文件，必须优先判断能否抽到子控制器、组件或独立 UI 场景。
- 当文件超过 `800` 行，默认进入拆分候选。
- 当文件超过 `1200` 行，新增功能必须给出拆分落点。

## 3. 目录治理

推荐脚本目录：

```text
Scripts/
  autoload/
  features/
    auth/
    hall/
    world/
    survivor/
    inventory/
    character_build/
    chat/
  entities/
    player/
    npc/
    monsters/
    projectiles/
    pickups/
  shared/
    ui/
    fx/
    components/
    utils/
  data/
    configs/
    resources/
    loaders/
```

目录规则：

- `autoload/` 只放稳定全局服务，不放具体场景业务。
- `features/` 放玩法流程和场景控制器。
- `entities/` 放玩家、怪物、NPC、投射物、掉落物行为。
- `shared/` 放复用 UI、FX、组件、工具。
- `data/` 放配置、资源定义、加载器。

## 4. 场景治理

- `Scenes/ui/` 只放正式 UI 场景和 Overlay。
- `Scenes/maps/` 只放地图入口和区域场景。
- `Scenes/actors/` 只放实体入口场景。
- `Scenes/fx/`、`Scenes/projectiles/`、`Scenes/decor/` 继续保持分类入口。
- 根目录 `Scenes/` 不再新增新的业务场景；历史遗留仅兼容，后续逐步迁移。

场景脚本规则：

- 一个场景根脚本只负责生命周期、装配和子模块协调。
- 不在场景根脚本里长期维护大段 UI 创建代码。
- 动态实例化只用于临时对象，例如飘字、弹道、短生命周期 FX。

## 5. UI 规则

- 所有正式面板统一采用 `Dim + PanelContainer + Header + Content + Footer` 结构。
- 不允许在多个 UI 脚本里重复写同一套按钮样式、颜色样式、圆角样式。
- 共享视觉样式统一收口到 `Scripts/meta/ui_theme.gd`，后续再逐步迁到 `Scripts/shared/ui/`。
- 玩家头顶血条、名字、经验条这类 UI，优先抽为独立子场景，不长期写死在实体脚本中。
- 试炼 HUD、世界 HUD、大厅 HUD 分离，不再由场景脚本直接 `new()` 大量控件拼装。

## 6. 状态与数据规则

- `ProjectSettings` 不作为业务运行态总线长期使用。
- 会话状态收口到 `UserStorage` 内存字段和 `user://` 持久化文件。
- 地图、怪物、NPC、掉落、职业技能参数，逐步迁移为 `Resource` 驱动。
- 网络同步、战斗数值、UI 展示状态分层管理，不允许互相直接穿透读写。

## 7. 开发流程规则

新增需求时按下面顺序执行：

1. 先判断归属：`autoload / feature / entity / shared / data / scene`
2. 再判断是否需要复用已有模块
3. 再决定是否新增脚本或场景
4. 最后才进入实现

提交前至少自检以下事项：

- 是否把新逻辑继续堆进了限制扩写文件
- 是否新增了重复 UI 样式代码
- 是否把配置硬编码进主场景脚本
- 是否破坏现有场景入口路径
- 是否引入新的全局耦合

## 8. 近期重构优先级

P0：

- 统一文档中的 Godot 版本描述为 `4.6`
- 停止继续扩写 `world_scene.gd`、`survivor_arena.gd`、`hall_scene.gd`
- 收口 `ProjectSettings` 里的运行态会话读写

P1：

- 拆 `world_scene.gd` 为战斗、刷怪、区域、HUD、云同步控制器
- 把试炼 HUD 从 `survivor_arena.gd` 抽成独立场景
- 把玩家头顶 UI 从 `player.gd` 抽成独立子场景

P2：

- 建立怪物、地图、掉落、职业技能的 `Resource` 配置
- 统一共享 FX / UI / 组件目录
- 清理 legacy 场景入口

## 9. 例外规则

以下情况可以暂时违反结构规则，但必须在说明中写明原因：

- 阻断型线上 bug 修复
- 导出前的兼容性热修
- 为保证当前存档/路径兼容而做的过渡逻辑

但即使是例外，也不能新增新的“超级脚本”。
