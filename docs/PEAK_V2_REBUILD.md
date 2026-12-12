# PEAK 2.0 rebuild

## Goal
A clean, mobile-first first-person survival/exploration game, rebuilt in the existing Godot 4.7 project without destroying reusable work.

## Branch policy
- All rebuild work happens on `peak-v2`.
- `main` and `peak-rebuild` remain untouched.
- Existing `player/`, `levels/`, `systems/`, `vehicles/`, `weapons/`, `ui/`, `assets/` and add-ons remain available as legacy references until their replacements are proven.
- New runtime code lives under `game/`; no new feature should depend on legacy gameplay scripts.

## Architecture
- `game/scenes/`: composition-only scenes.
- `game/scripts/core/`: startup, input, session orchestration.
- `game/scripts/player/`: first-person controller and player components.
- `game/scripts/world/`: world generation, streaming and interactables.
- `game/scripts/ai/`: enemy state and perception.
- `game/scripts/combat/`: weapons, damage and hit feedback.
- `game/scripts/survival/`: health, inventory, loot and crafting.
- `game/scripts/ui/`: HUD, menus and touch/gamepad UI.
- `game/resources/`: reusable data resources and tuning.
- `game/tests/`: deterministic headless tests.

## Build sequence
1. **Foundation (current):** new main scene, named input actions, player movement/look, mobile-aware look input, a deterministic lightweight city blockout, and an event-driven HUD.
2. **Interaction and survival:** interactables, health/damage, inventory data, pickups, versioned atomic saves.
3. **World:** chunk ownership/streaming, hand-authored points of interest, navigation and world persistence.
4. **Threats and combat:** enemy perception/state machine, weapon handling, readable feedback and encounter pacing.
5. **Vehicles and traversal:** reintroduce vehicles only after player/world contracts are stable.
6. **Mobile polish:** touch controls, controller prompts, safe-area layout, graphics presets, thermal/performance profiling and Android export checks.

## Design constraints
- Mobile-first renderer and scalable quality; avoid expensive screen-space effects and unnecessary dynamic shadows.
- Use primitive blockout geometry first; dress only after scale, traversal and sightlines work.
- Use InputMap actions rather than raw key polling; keyboard, controller and touch feed the same actions.
- Keep systems data-driven and scene-composed; avoid fragile absolute paths and monolithic managers.
- Saves serialize data, not live nodes, and must be versioned and crash-safe.
- Preserve asset provenance and existing licenses.

## Verification status
- Initial source scaffolding committed; no Godot runtime or Android export has been run in this environment yet.
- A desktop/mobile device playtest is still required for movement, touch controls, controller mapping, frame time and thermal behavior.
