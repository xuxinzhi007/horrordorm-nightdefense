---
name: moe-world-governance
description: Governance and architecture guardrails for the Moe World Godot 4.6 project. Use when Codex needs to review, plan, implement, or refactor changes in this repository, especially for scene structure, giant-script containment, UI architecture, autoload boundaries, gameplay module placement, and project-specific coding rules.
---

# Moe World Governance

Use this skill as the default guardrail when changing this repository.

## Core Rules

- Treat this repo as a Godot `4.6` project.
- Prefer restructuring and containment over feature stacking.
- Do not add new responsibilities into giant scripts if a controller, component, subscene, or shared module can hold them.
- Prefer `.tscn` for layout and node structure; use GDScript for behavior and orchestration.
- Prefer `Resource`, `ConfigFile`, or dedicated config scripts for static data.

## UI Standard

- Treat `UiTheme` as the source of truth for shared colors, radii, shadows, and button/input styles.
- Use `1280` as the desktop composition baseline and `390` as the mobile baseline when checking layout density.
- Keep modal overlays consistent: dim layer, centered panel, clear title, obvious close action, and scrollable content when needed.
- Prefer compact HUDs that surface the primary action first and hide secondary text on smaller widths.
- Avoid introducing new hardcoded palette values in scenes and scripts unless they are being promoted into `UiTheme`.

## Godot 4.6 Guardrails

- Use Godot `4.6` GDScript syntax only.
- When a parser error appears, fix the root indentation or block structure before polishing UI or behavior.
- Prefer explicit `Control` layout and responsive recalculation over fixed offsets for new UI work.

## Restricted Expansion Files

Treat these files as constrained:

- `Scripts/world/world_scene.gd`
- `Scripts/survivor/survivor_arena.gd`
- `Scripts/meta/hall_scene.gd`
- `Scripts/player/player.gd`
- `Scripts/ui/character_build_panel.gd`

When a task touches one of them:

1. Check whether the new logic can be extracted.
2. Add only the minimum glue code needed in the original file.
3. Put new behavior in a child controller, reusable component, or dedicated scene/script when practical.

## Placement Rules

- Put stable global services in `Scripts/autoload/`.
- Put gameplay flows and scene controllers in `Scripts/features/`.
- Put actor behavior in `Scripts/entities/`.
- Put reusable UI, FX, and helpers in `Scripts/shared/`.
- Put config resources and loaders in `Scripts/data/`.

If the target folder does not exist yet, create the smallest reasonable structure instead of extending a mismatched folder.

## Scene Rules

- Keep `Scenes/ui/`, `Scenes/maps/`, `Scenes/actors/`, `Scenes/fx/`, `Scenes/projectiles/`, and `Scenes/decor/` as the formal entry categories.
- Do not introduce new business scenes directly under `Scenes/` root unless preserving legacy compatibility.
- Let root scene scripts coordinate submodules instead of owning every subsystem directly.

## UI Rules

- Build formal HUDs and overlays as scenes, not large code-generated control trees.
- Reuse shared theme logic instead of redefining button and panel styles across scripts.
- Prefer extracting repeated actor-overhead UI into a reusable subscene.

## State Rules

- Do not treat `ProjectSettings` as the long-term runtime state bus.
- Keep session state inside `UserStorage` runtime fields plus `user://` persistence.
- Separate gameplay state, network state, and UI state.

## Refactor Priority

Prefer these refactors when a task opens the relevant area:

1. Split `world_scene.gd` into combat, spawn, region, HUD, and cloud-sync controllers.
2. Move trial HUD construction out of `survivor_arena.gd` into a dedicated scene.
3. Move player overhead UI out of `player.gd` into a reusable child scene.
4. Convert monsters, maps, loot, and skill parameters into `Resource`-driven configs.

## Working Style

- When reviewing or planning, call out boundary violations before discussing polish.
- When implementing, favor low-risk incremental extraction over broad rewrites.
- Preserve existing scene paths unless the task explicitly includes migration work.
- If a change must break a rule for compatibility or hotfix reasons, state that explicitly in the output.
- After edits, check the changed scripts and scenes for syntax-sensitive regressions and run a diff sanity pass.

## References

- Read [references/project-rules-cn.md](references/project-rules-cn.md) when you need the full Chinese governance rules and refactor priorities.
