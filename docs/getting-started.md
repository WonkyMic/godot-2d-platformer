# Getting Started

## Prerequisites

1. **Godot 4.7** — download from [godotengine.org](https://godotengine.org/download)  
   Use the **Standard** build (not .NET/Mono) unless you prefer C#.
2. **Git** — for version control (`git init` if not already done)

## Opening the project

1. Launch the Godot editor
2. Click **Import** → navigate to the `godot-2d-platformer/` folder → select `project.godot`
3. Click **Import & Edit**

The editor will import assets and open. You'll see error warnings about missing textures —
that's expected until you add sprite art.

## Running the game

Press **F5** (or the Play button) to run from `MainMenu.tscn`.  
Press **F6** to run the currently open scene directly (useful when editing a level).

## First things to do

### 1. Add a spritesheet for the player
- Drop a PNG into `assets/sprites/player/`
- Open `src/characters/player/Player.tscn`
- Select the `Sprite2D` node → assign your texture in the Inspector
- If it's a spritesheet: enable **Animation → HFrames / VFrames** to slice it
- Open `AnimationPlayer` and create animations: `idle`, `run`, `jump`, `fall`

### 2. Build a real level with TileMap
- Open `src/world/levels/Level01.tscn`
- Delete the placeholder `Ground` StaticBody2D
- Add a **TileMap** node; create a **TileSet** with your platform tiles
- Draw your level. TileMap handles collision automatically when you configure tile physics layers.

### 3. Export to web
See [CLAUDE.md → Web export](../CLAUDE.md) for step-by-step instructions.

## Project layout at a glance

```
src/autoloads/   — global singletons (GameManager, AudioManager, SceneTransition)
src/characters/  — player + enemies
src/world/       — levels and interactive objects
src/ui/          — menus and HUD
assets/          — art, audio, fonts (you supply these)
```

Full conventions and API reference are in [CLAUDE.md](../CLAUDE.md).
