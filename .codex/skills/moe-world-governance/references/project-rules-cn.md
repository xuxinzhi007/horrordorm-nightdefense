# Moe World 项目规则摘要

本摘要以 Godot `4.6` 编辑器和官方 `4.6` API 参考为最终依据。仓库中的旧脚本、旧目录和旧文档只代表兼容现状，不代表新代码标准。

## 必守规则

- 不继续扩写 `world_scene.gd`、`survivor_arena.gd`、`hall_scene.gd` 等巨型脚本。
- UI 布局以 `.tscn` 为主，脚本只负责行为、绑定和状态同步。
- 静态地图、怪物、掉落和技能参数逐步迁移到 `Resource` 或独立配置。
- 运行时状态归 `UserStorage` 和 `user://` 持久化，不把 `ProjectSettings` 当作状态总线。
- 新增代码优先放入 `features`、`entities`、`shared`、`data` 对应目录；旧目录只作为兼容区。

## 目录和场景

- `Scripts/autoload/` 只放稳定的全局服务。
- `Scenes/ui/`、`Scenes/maps/`、`Scenes/actors/`、`Scenes/fx/`、`Scenes/projectiles/`、`Scenes/decor/` 是正式场景分类。
- `Scenes/WorldScene.tscn` 等根目录场景属于兼容入口；迁移时保留路径，直到所有引用同步完成。
- 触及受限脚本时，必须先写出新的控制器、组件或子场景落点，再添加最小胶水代码。

## UI 和版本

- 共享颜色、圆角、阴影和控件样式统一收口到 `UiTheme`。
- 新 UI 优先使用显式 `Control` 布局和响应式重算，减少固定 offset。
- 新文档、注释和需求不得写入 Godot `4.4` 或 `4.5` 作为当前标准。

## 验证门槛

- 实现前确认目标类别、现有责任人、状态边界、资源/场景引用和验证方式。
- 实现后检查场景能打开、signal 只连接一次、动态节点有保护、资源路径有效。
- 使用 Godot `4.6` 编辑器或命令行完成解析/运行校验；无法运行编辑器时必须明确说明。
- 提交前做 diff sanity pass，并确认没有把新职责塞回受限巨型脚本。
