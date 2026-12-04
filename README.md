# Jianhuo Jiyuan — Godot Roguelike

A free, single-player, mobile-first 2D turn-based pixel roguelike built with **Godot 4.x** and **GDScript**.

> Early foundation build. This repository is the Godot project; the separate HTML prototype is intentionally kept elsewhere.

## Current status

- [x] Godot project scaffold and launch scene
- [x] Small playable grid prototype: turn-based movement, walls, exit, keyboard and touch D-pad
- [ ] Modular four-direction ranger and equipment layers
- [ ] TileSet-based forest, village and dungeon environments
- [ ] Procedural dungeon generation
- [ ] Monsters, combat, loot and status effects
- [ ] Inventory, equipment stats and item descriptions
- [ ] Save slots and Android export/testing

## Run

1. Install Godot 4.x.
2. Clone or download this repository.
3. Open the folder containing `project.godot` in Godot.
4. Press **F6/F5** (or the Play button) to run the prototype.

The prototype uses built-in drawing and controls; it has no external plugin or asset dependency.

## Design constraints

- Free/open-source tooling; no paid Spine dependency.
- GDScript-first and minimal third-party dependencies.
- Mobile portrait layout, touch-friendly controls and Android as a target.
- Preserve the existing ranger art package when it is added; do not replace it with unrelated placeholder art.
- Add third-party assets only after checking license, engine compatibility and visual fit.

## Project layout

```
project.godot
scenes/
  main.tscn
scripts/
  main.gd
docs/
  ARCHITECTURE.md
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the implementation plan.
