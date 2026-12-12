# PEAK 2.0 rebuild

## Goal and branch policy
Mobile-first first-person survival/exploration, rebuilt in the existing Godot 4.7 project. All rebuild work is on `peak-v2`; `main` and `peak-rebuild` stay untouched. Existing assets, Terrain3D, vehicles and old scenes remain available as references until replacements are proven.

## Architecture
- `game/scenes/`: composition-only scenes.
- `game/scripts/core/`: startup, input and session orchestration.
- `game/scripts/player/`: first-person controller.
- `game/scripts/world/`: blockout generation, pickups and interactables.
- `game/scripts/ai/`: enemy state and perception.
- `game/scripts/survival/`: inventory and versioned persistence.
- `game/scripts/ui/`: HUD and touch/gamepad controls.
- `game/tests/`: deterministic smoke tests.

## Current playable loop
1. Explore a small seeded city blockout.
2. Collect scrap, ammunition and medkits using E / X / USE.
3. Fight a roaming hostile using F / right shoulder / FIRE.
4. The hostile pursues and attacks when close; defeating it rewards scrap.
5. Use H / B / MED to restore health.
6. Save with F5 and load with F9. Position, health, flashlight and inventory are stored in a versioned save with a backup.

## Controls
- Keyboard: WASD / arrows move, mouse look, Space jump, Shift sprint, E interact, F fire, L flashlight, H medkit, F5 save, F9 load.
- Controller: left stick move, right stick look, A jump, X interact, right shoulder fire, Y flashlight, B medkit.
- Touch: left-side drag movement, right-side drag look, on-screen Jump / Med / Light / Use / Fire buttons, plus Retry after defeat.

## Mobile constraints
The blockout now uses fewer buildings and MultiMesh windows to reduce scene-node and draw overhead. Keep costly dynamic shadows and screen-space effects limited. Profile on the target phone before raising world density.

## Verification
Run the inventory and vehicle scene smoke tests from the project root with Godot 4.7:
`godot --headless --path . --script res://game/tests/vehicle_smoke.gd`
`godot --headless --path . --script res://game/tests/inventory_smoke.gd`.
The current editing environment has no Godot runtime, so this commit is not yet imported, parsed, launched or playtested. Android controls, frame time and thermal behavior still require a real-device test.
