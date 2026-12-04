# Architecture and implementation plan

## Product direction

- Engine: Godot 4.x, GDScript.
- Game: single-player, turn-based 2D pixel roguelike for personal mobile play.
- Initial target: Android; portrait-friendly UI.
- Art direction: retain and integrate the existing modular ranger art rather than replacing it with unrelated art.
- Character: four directions; body, headgear, armor, cape and weapon should be independently swappable layers.

## Runtime layers

1. **Presentation** — scenes, pixel rendering, HUD, touch controls, animation.
2. **Actors** — player, monsters, equipment visuals and actor stats.
3. **Turn simulation** — one authoritative turn queue; movement, attacks, status ticks and enemy actions resolve in a predictable order.
4. **World** — dungeon grid, tile metadata, visibility, doors, traps and procedural generation.
5. **Items** — item definitions, inventory stacks, equipment slots, modifiers and loot tables.
6. **Persistence** — versioned save data, run state and settings.

Keep simulation data separate from UI nodes. Prefer Resources or data-oriented dictionaries for definitions; avoid hard-coding item behavior into inventory widgets.

## Turn order (planned)

1. Validate player command.
2. Resolve player movement or action.
3. Apply environment and status effects.
4. Run living monsters in deterministic order.
5. Resolve deaths, drops and floor transitions.
6. Refresh presentation.

A blocked movement should not consume a turn. This rule is already reflected in the starter prototype.

## Planned scene layout

```
scenes/
  main.tscn
  world/dungeon.tscn
  actors/player.tscn
  actors/monster.tscn
  ui/hud.tscn
  ui/inventory.tscn
scripts/
  world/dungeon_generator.gd
  actors/player_controller.gd
  systems/turn_manager.gd
  systems/inventory.gd
  systems/equipment.gd
  systems/save_manager.gd
resources/
  items/
  monsters/
  tilesets/
  characters/
```

## Milestones

### M0 — Foundation
- [x] Godot project settings and launch scene.
- [x] Keyboard and touch movement.
- [x] Turn counter and blocked-cell handling.
- [ ] Import and inspect the existing ranger asset archive.

### M1 — Character and mobile controls
- [ ] Integrate four-direction idle/walk frames.
- [ ] Add modular equipment layers and runtime equipment swapping.
- [ ] Add safe-area-aware touch controls and Android aspect-ratio checks.

### M2 — Dungeon and turn simulation
- [ ] Replace the fixed test room with seeded procedural generation.
- [ ] Add doors, stairs, fog of war and floor transitions.
- [ ] Add turn manager and deterministic monster actions.

### M3 — Combat and progression
- [ ] Add player stats, weapons, armor and status effects.
- [ ] Add monster definitions, AI, drops and loot tables.
- [ ] Add inventory, equipment slots and item tooltips.

### M4 — Persistence and release
- [ ] Add versioned multi-slot saves.
- [ ] Profile on a lower-end Android device.
- [ ] Test touch layouts, safe areas, pause/resume and Android export.

## Third-party code and assets

No third-party plugin or asset is bundled in the foundation build. Before adoption, record the upstream URL, exact version/commit, license, Godot compatibility and any modifications. Prefer MIT/CC0 and small GDScript-only modules. Do not copy assets with unclear redistribution rights.
