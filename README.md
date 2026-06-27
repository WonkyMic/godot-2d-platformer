# 2D Platformer

A bootstrapped 2D platformer built with Godot 4. Jump between platforms, collect coins, dodge enemies, and reach the goal.

## Setup

### 1. Install Godot

Download **Godot 4.7 (Standard)** from the official site — do not use the .NET/Mono version unless you plan to write C#.

**[godotengine.org/download](https://godotengine.org/download)**

### 2. Import the project

1. Open the Godot launcher
2. Click **Import**
3. Navigate to this folder and select `project.godot`
4. Click **Import & Edit**

### 3. Play

Press **F5** in the Godot editor, or click the **▶ Play** button in the top-right toolbar.

The main menu will open. Click **Play** to start Level 1.

## Controls

| Action | Keyboard | Controller |
|---|---|---|
| Move | A / D or Arrow keys | Left stick |
| Jump | Space or Up arrow | A / Cross |
| Double jump | Space again (in air) | A / Cross again |
| Pause | Escape | Start |

## Project layout

```
src/
  characters/player/   — player movement, camera, health
  characters/enemies/  — enemy base class + patrol enemy
  world/levels/        — Level01, Level02 (add more here)
  world/objects/       — coins, checkpoints
  ui/                  — main menu, HUD
  autoloads/           — GameManager, AudioManager, SceneTransition
assets/
  kenney_pixel-platformer/  — art assets (Kenney CC0)
```

Full developer reference and extension guide: [CLAUDE.md](CLAUDE.md)
