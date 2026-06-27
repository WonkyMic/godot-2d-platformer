# Adding Content

Quick reference for the most common extension points.

## New level

1. In the Godot editor, right-click `Level01.tscn` → **Duplicate** → name it `Level02.tscn`
2. Design it: swap the placeholder ground for a TileMap; place enemies, coins, checkpoints
3. Register it in `src/autoloads/GameManager.gd`:
   ```gdscript
   const LEVEL_SCENES: Array[String] = [
	   "res://src/world/levels/Level01.tscn",
	   "res://src/world/levels/Level02.tscn",  # ← add here
   ]
   ```
   Levels play in order. The game returns to the main menu after the last one.

## New enemy type

Create `src/characters/enemies/my_enemy/MyEnemy.gd`:

```gdscript
extends "res://src/characters/enemies/Enemy.gd"

const MOVE_SPEED := 60.0

func _ai_tick(delta: float) -> void:
	# Your logic here — velocity is applied by Enemy._physics_process
	velocity.x = MOVE_SPEED
```

Create `MyEnemy.tscn` (CharacterBody2D root), attach the script, add:
- `CollisionShape2D` for physics
- `Hitbox` (Area2D) with a shape — connect `body_entered` → `_on_hitbox_body_entered`

## New collectible

Copy `Coin.gd`/`Coin.tscn`. The only required piece:

```gdscript
func _on_body_entered(body: Node) -> void:
	if not body is CharacterBody2D:
		return
	# your effect here
	queue_free()
```

Connect the Area2D `body_entered` signal in the scene or via `_ready()`.

## New sound

1. Drop a `.wav` into `assets/audio/sfx/`
2. Add to `AudioManager.gd`:
   ```gdscript
   const SFX_PATHS: Dictionary = {
	   ...
	   "my_sound": "res://assets/audio/sfx/my_sound.wav",
   }
   ```
3. Play it: `AudioManager.play_sfx("my_sound")`

## Tuning player feel

All movement constants are at the top of `src/characters/player/Player.gd`:

| Want more... | Adjust |
|---|---|
| Speed | `SPEED` |
| Snappier start/stop | `ACCELERATION` / `DECELERATION` |
| Higher jump | `JUMP_VELOCITY` (more negative) |
| More floaty jump | `JUMP_CUT_MULTIPLIER` (closer to 1.0) |
| Forgiving ledge jumps | `COYOTE_TIME` (larger) |
| Less missed jumps | `JUMP_BUFFER_TIME` (larger) |
