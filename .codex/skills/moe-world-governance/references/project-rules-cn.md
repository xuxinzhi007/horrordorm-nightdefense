# Moe World 项目规则摘要

## 目标

- 约束 Godot 4.6 项目的结构继续恶化
- 避免继续堆大脚本、大场景根逻辑和重复 UI
- 把后续开发导向模块化、可迭代重构

## 必守规则

- 不继续扩写 `world_scene.gd`、`survivor_arena.gd`、`hall_scene.gd` 等巨型脚本
- UI 布局以 `.tscn` 为主，脚本只负责行为
- 运行态状态不长期依赖 `ProjectSettings`
- 地图、怪物、掉落、技能等参数逐步外置为配置或 `Resource`
- 根目录 `Scenes/` 不再新增新的正式业务场景

## 目录建议

```text
Scripts/
  autoload/
  features/
  entities/
  shared/
  data/
```

## 推荐重构顺序

1. 收口文档和版本标准到 Godot 4.6
2. 停止给巨型脚本继续加功能
3. 拆 `world_scene.gd`
4. 抽离试炼 HUD
5. 抽离玩家头顶 UI
6. 做 `Resource` 数据驱动

## 使用方式

当任务涉及以下内容时，应优先应用本 skill：

- 架构评审
- 新功能归属判断
- UI 结构调整
- 场景/脚本拆分
- autoload 边界判断
- 是否应该引入数据驱动配置
