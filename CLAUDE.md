# CLAUDE.md — 2D Platformer (Godot 4)

This file gives Claude Code the context it needs to assist in developing this project.
Read it top-to-bottom before making changes; refer back when uncertain about conventions.

---

## Project overview

A 2D platformer built with **Godot 4.x** (GDScript). Targets web export (WebGL2 / WebAssembly)
as the primary distribution format so it can be shared via a URL without installation.

**Engine version:** Godot 4.7  
**Language:** GDScript (static typing everywhere — `var x: int`, not `var x`)  
**Render mode:** GL Compatibility (required for web)

---

## Directory structure

```
godot-2d-platformer/
├── CLAUDE.md                     ← you are here
├── project.godot                 ← Godot project config; input map lives here
├── export_presets.cfg            ← Web export settings
│
├── src/
│   ├── autoloads/                ← Global singletons (always in memory)
│   │   ├── GameManager.gd        ← Score, lives, level progression, respawn
│   │   ├── AudioManager.gd       ← SFX + music playback
│   │   └── SceneTransition.gd    ← Fade-to-black scene changes
│   │
│   ├── characters/
│   │   ├── player/
│   │   │   ├── Player.gd         ← Movement, jumping, health, damage
│   │   │   ├── Player.tscn       ← CharacterBody2D scene
│   │   │   └── PlayerCamera.gd   ← Look-ahead smooth follow
│   │   └── enemies/
│   │       ├── Enemy.gd          ← Base class; extend for new enemy types
│   │       └── patrol/
│   │           ├── PatrolEnemy.gd   ← Ledge/wall aware ground patrols
│   │           └── PatrolEnemy.tscn
│   │
│   ├── world/
│   │   ├── Level.gd              ← Wires player + HUD + zones for every level
│   │   ├── levels/
│   │   │   ├── Level01.tscn      ← Playable level; add more here
│   │   │   └── Level02.tscn
│   │   └── objects/
│   │       ├── Coin.gd / .tscn   ← Collectible; awards score
│   │       └── Checkpoint.gd / .tscn ← Saves respawn point
│   │
│   └── ui/
│       ├── MainMenu.gd / .tscn   ← Title screen entry point
│       └── HUD.gd / .tscn        ← In-game score/lives/health overlay
│
└── assets/
    ├── sprites/                  ← PNG spritesheets; subdirs: player, enemies, world
    ├── audio/
    │   ├── sfx/                  ← WAV files: jump, land, coin, hurt, death, etc.
    │   └── music/                ← OGG files: menu, level_theme
    └── fonts/                    ← TTF/OTF files
```

---

## Core systems

### GameManager (autoload)
Single source of truth for mutable game state. **Do not store score or lives anywhere else.**

```gdscript
GameManager.add_score(50)          # Emits score_changed signal
GameManager.lose_life()            # Decrements lives; triggers game_over if zero
GameManager.set_checkpoint(pos)    # Called by Checkpoint.gd
GameManager.start_game()           # Reset + load Level 01
GameManager.complete_level()       # Advance to next level or return to menu
```

Signals: `score_changed(int)`, `lives_changed(int)`, `level_completed`, `game_over`

### AudioManager (autoload)
```gdscript
AudioManager.play_sfx("jump")          # Key must exist in SFX_PATHS dict
AudioManager.play_music("level_theme") # Loops by default
AudioManager.stop_music()
```
Add a new sound by dropping the file into `assets/audio/sfx/` or `assets/audio/music/`
and adding its key → path entry to `SFX_PATHS` or `MUSIC_PATHS` in `AudioManager.gd`.

### SceneTransition (autoload)
```gdscript
SceneTransition.change_scene("res://src/world/levels/Level01.tscn")
```
Always use this instead of `get_tree().change_scene_to_file()` — it handles the fade.

---

## Player controller

**File:** `src/characters/player/Player.gd`

All tunable values are `const` at the top of the file:

| Constant | Default | Effect |
|---|---|---|
| `SPEED` | 200 px/s | Horizontal top speed |
| `ACCELERATION` | 1200 px/s² | Ground ramp-up rate |
| `JUMP_VELOCITY` | -420 | First jump strength (negative = up) |
| `DOUBLE_JUMP_VELOCITY` | -360 | Second jump strength |
| `COYOTE_TIME` | 0.12 s | Window to jump after leaving a ledge |
| `JUMP_BUFFER_TIME` | 0.10 s | Jump input remembered before landing |
| `JUMP_CUT_MULTIPLIER` | 0.4 | Velocity kept on early jump release |

**Health:** `Player.MAX_HEALTH = 3`. Call `player.take_damage(1)` from enemies or hazards.

**Signals:** `died`, `hurt(remaining_health: int)`

---

## Adding content

### New level
1. Duplicate `Level01.tscn` in the Godot editor (right-click → Duplicate).
2. Rename it `Level03.tscn` (or whatever fits).
3. Design the layout: replace the placeholder StaticBody2D ground with a **TileMap**.
4. Register it in `GameManager.gd → LEVEL_SCENES` array (order = play order).

### New enemy type
1. Create `src/characters/enemies/my_enemy/MyEnemy.gd` extending `Enemy.gd`.
2. Override `_ai_tick(delta)` with your movement logic.
3. Create `MyEnemy.tscn` (CharacterBody2D root) referencing the script.
4. Attach a **Hitbox** Area2D child and connect its `body_entered` signal to
   `Enemy._on_hitbox_body_entered` in the base class.
5. Drop the scene into a level.

### New collectible
- Copy `Coin.gd` / `Coin.tscn` as a starting point.
- Connect the Area2D `body_entered` signal to your collection logic.
- Call `GameManager.add_score()` or any other GameManager method.

### New sound effect
1. Drop a `.wav` file into `assets/audio/sfx/`.
2. Add `"my_key": "res://assets/audio/sfx/my_file.wav"` to `SFX_PATHS` in `AudioManager.gd`.
3. Call `AudioManager.play_sfx("my_key")`.

---

## Input map

Defined in `project.godot`. Default bindings:

| Action | Keyboard | Gamepad |
|---|---|---|
| `move_left` | A / Left Arrow | Left stick left |
| `move_right` | D / Right Arrow | Left stick right |
| `jump` | Space / Up Arrow | Cross / A button |
| `pause` | Escape | Start button |

To remap: **Project → Project Settings → Input Map** in the Godot editor,
or edit `project.godot` directly under `[input]`.

---

## Web export

**Target:** HTML5 (WebAssembly + WebGL2)  
**Output path:** `export/web/index.html` (configured in `export_presets.cfg`)

### To export
1. Godot editor → **Project → Export…**
2. Select "Web" preset → **Export Project**
3. Serve the `export/web/` folder from any static host (itch.io, GitHub Pages, Netlify, etc.)

> The game must be served over HTTPS or `localhost` — browsers block SharedArrayBuffer
> on plain HTTP. itch.io and GitHub Pages handle this automatically.

### Local test (Python)
```bash
cd export/web
python -m http.server 8080
# Open http://localhost:8080
```

---

## Coding conventions

- **Static types everywhere.** `var x: int`, `func foo(n: int) -> void:`. No untyped vars.
- **Signal-driven communication.** Nodes talk via signals, not direct method calls on siblings.
- **Autoloads for global state only.** Don't put level-specific logic in autoloads.
- **Scene = entity.** One `.tscn` per logical object. Compose via instancing, not inheritance.
- **Comments explain WHY, not WHAT.** Well-named identifiers carry the what.
- **Prefer `@onready`** over `get_node()` in `_process`. Cache references.
- **`set_deferred`** when changing physics properties during a physics callback.

---

## Common tasks for Claude

When asking Claude Code to help, be specific about what you want changed.
These phrasings work well:

- *"Add a wall-slide mechanic to Player.gd — the player should slow their fall when holding into a wall mid-air."*
- *"Create a new enemy in src/characters/enemies/shooter/ that fires a bullet projectile toward the player every 2 seconds."*
- *"Wire up the game_over signal from GameManager to show a GameOver screen before returning to the main menu."*
- *"Replace the placeholder ground in Level01.tscn with a TileMap node — describe what tileset properties I need to configure."*
- *"Add a parallax background with three layers to Level01."*

---

## Roadmap / known gaps

- [ ] Replace placeholder StaticBody2D ground with TileMap-based levels
- [ ] Add sprite art and animations (AnimationPlayer frames)
- [ ] Implement pause menu (toggle on `pause` input action)
- [ ] Add game-over screen (wire `GameManager.game_over` signal)
- [ ] Add sound assets (files are referenced but not yet included)
- [ ] Add music bus / SFX bus to AudioServer in Godot editor
- [ ] Mobile: add on-screen touch controls overlay
- [ ] Juice: screenshake, hit-stop frames, particle effects on coin collect
