# AI Skill 策略

这个仓库建议使用两层 skill：

## 1. 通用基础层

使用 `$godot-46-best-practices`

职责：

- 统一 Godot 4.6 的 GDScript 语法
- 统一 scene / signal / resource / UI / gameplay 的通用写法
- 降低不同 AI 生成代码时的语法错误和结构性错误

## 2. 项目治理层

使用 `$moe-world-governance`

职责：

- 约束本仓库特有的目录边界
- 约束巨型脚本不要继续扩写
- 规定本项目的重构优先级和落点

## 推荐使用顺序

1. 先应用 `$godot-46-best-practices`
2. 再应用 `$moe-world-governance`

含义：

- 前者解决“Godot 写法是否正确”
- 后者解决“代码应该落在哪里、是否破坏项目结构”

## 提交建议

建议将 `.codex/skills/` 和 `docs/AI_SKILL_STRATEGY_CN.md` 一起提交到仓库。

这样即使后续由不同 AI、不同编辑器插件、不同协作者参与开发，也能尽量复用统一规范。
