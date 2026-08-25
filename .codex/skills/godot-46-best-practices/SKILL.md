---
name: godot-46-best-practices
description: General Godot 4.6 GDScript, scene, resource, signal, UI, and gameplay coding best practices. Use when Codex or another AI needs to write, review, refactor, or fix Godot 4.6 code so that syntax, node structure, scene composition, signal usage, and common engine-side logic stay consistent and less error-prone.
---

# Godot 4.6 Best Practices

Use this skill before writing or reviewing Godot 4.6 code.

## Authority and Version

- Treat the installed Godot `4.6` editor and matching official class/reference documentation as the API authority.
- Do not introduce APIs, syntax, or project settings from Godot `4.4` or `4.5` without verifying their `4.6` equivalent.
- When documentation and an existing script disagree, preserve compatibility only when necessary and record the migration reason.

## Primary Goal

Reduce avoidable Godot errors by enforcing consistent GDScript syntax, scene boundaries, node usage, resource loading, signal wiring, and runtime logic structure.

## GDScript Rules

- Target Godot `4.6` syntax and APIs.
- Prefer typed GDScript when the type is stable and clear.
- Keep functions small and single-purpose.
- Prefer early returns over deep nesting.
- Use `const` for stable paths, scene references, and immutable tuning values.
- Use `@export` for editor-facing parameters.
- Use `@onready` only for nodes that must exist in the current scene tree shape.
- Avoid stringly typed cross-scene contracts when a typed method or signal is possible.
- Avoid giant scripts that mix input, combat, UI, save data, scene routing, and networking.

## Scene and Node Rules

- Let scenes express structure; let scripts express behavior.
- Prefer one clear root responsibility per scene.
- Use child scenes for reusable UI, FX, projectiles, and actor attachments.
- Avoid creating large permanent UI trees entirely from code when a `.tscn` is more maintainable.
- Use runtime instancing mainly for short-lived or repeated objects such as bullets, drops, floating text, or temporary effects.
- Keep node paths stable; when paths are likely to change, centralize lookups or wrap them behind helper methods.

## Signal Rules

- Prefer signals over hard-coded parent traversal for cross-node communication.
- Connect signals in `_ready()` unless there is a stronger lifecycle reason.
- Name handlers clearly, such as `_on_xxx_pressed` or `_on_enemy_died`.
- Disconnect or guard long-lived references when scene lifetime can outlast the sender.
- Prefer one source of truth for state changes; avoid duplicate updates from both direct calls and signals.

## Resource and Data Rules

- Prefer `preload()` for stable local assets and scenes used often.
- Prefer `load()` only when lazy loading is intentional.
- Prefer `Resource` for static gameplay data such as monster stats, map metadata, loot tables, skill parameters, and configuration rows.
- Use `ConfigFile` or `user://` persistence for player/session data, not repository config files.
- Avoid scattering balancing constants across multiple scene scripts.

## Input and Gameplay Rules

- Keep input collection separate from gameplay resolution when practical.
- Do not mix desktop and mobile input assumptions without explicit branching.
- Gate cooldowns, attack state, and target validity before spawning effects or applying damage.
- Keep combat math in shared helpers or controllers when used by multiple scenes.
- Prefer deterministic state transitions over ad hoc boolean sprawl.
- Use explicit signal signatures and typed parameters for new cross-module contracts.
- Prefer enums and small state objects over repeated string comparisons for finite states.
- Do not use `ProjectSettings` as a gameplay or player-state store; reserve it for project configuration.

## UI Rules

- Build persistent HUD and overlays as scenes.
- Reuse shared theme helpers instead of redefining style boxes in many files.
- Keep UI state separate from gameplay state when possible.
- Avoid coupling UI widgets directly to deep gameplay node trees.

## Error Prevention Checklist

Before finishing a Godot code change, check:

1. Are node paths valid for the target scene?
2. Are instantiated scenes and resources loaded with the correct path and type?
3. Are typed variables compatible with assigned values?
4. Are signals connected once and to the right lifetime owner?
5. Are null checks present where dynamic nodes may be absent?
6. Are mobile and desktop input paths separated correctly if both exist?
7. Is persistent data stored in the right place?
8. Has new logic been placed in the right scene or module boundary?

## Validation Workflow

Before handoff, use the narrowest available validation first:

1. Inspect the diff and confirm only intended files changed.
2. Run the Godot `4.6` project parser/editor import check when the executable is available.
3. Launch the changed scene or main scene and check for parser, null-node, signal, and resource-load errors.
4. Exercise affected desktop and mobile input paths when both are supported.
5. If the editor is unavailable, report that limitation instead of claiming a runtime check.

## Review Focus

When reviewing Godot code, prioritize:

1. Syntax correctness for Godot 4.6
2. Broken node-path or scene assumptions
3. Signal misuse or duplicate wiring
4. Invalid lifetime assumptions around instantiated nodes
5. Resource-loading mistakes
6. Architecture drift toward giant scripts

## Change Intake

For every change, identify the target scene, script responsibility, data owner, signal boundary, and validation path before editing. If a second consumer needs the same state, move that state behind a typed controller, signal, or `Resource` rather than duplicating writes.

## References

- Read [references/gdscript-rules-cn.md](references/gdscript-rules-cn.md) for a Chinese ruleset focused on syntax, scene logic, and common error prevention.
