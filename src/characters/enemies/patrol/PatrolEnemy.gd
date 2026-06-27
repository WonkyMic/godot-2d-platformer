extends "res://src/characters/enemies/Enemy.gd"
## A ground-patrolling enemy that reverses direction at ledge edges and walls.

const MOVE_SPEED := 80.0

# Kenney Pixel Platformer — Characters row 1 (tiles 9–11: idle, walk_a, walk_b)
const CHAR_BASE  := "res://assets/kenney_pixel-platformer/Tiles/Characters/"
const SPRITE_SCALE := Vector2(2.0, 2.0)

@onready var wall_detector_left:   RayCast2D = $WallDetectorLeft
@onready var wall_detector_right:  RayCast2D = $WallDetectorRight
@onready var ledge_detector_left:  RayCast2D = $LedgeDetectorLeft
@onready var ledge_detector_right: RayCast2D = $LedgeDetectorRight

var _direction: float = 1.0
var _anim_sprite: AnimatedSprite2D


func _ready() -> void:
	_setup_sprite()


func _setup_sprite() -> void:
	_anim_sprite = AnimatedSprite2D.new()
	_anim_sprite.scale = SPRITE_SCALE
	_anim_sprite.position = Vector2(0, -12)

	var sf := SpriteFrames.new()
	sf.remove_animation("default")

	sf.add_animation("idle")
	sf.set_animation_loop("idle", true)
	sf.set_animation_speed("idle", 6.0)
	sf.add_frame("idle", load(CHAR_BASE + "tile_0009.png"))

	sf.add_animation("walk")
	sf.set_animation_loop("walk", true)
	sf.set_animation_speed("walk", 8.0)
	sf.add_frame("walk", load(CHAR_BASE + "tile_0010.png"))
	sf.add_frame("walk", load(CHAR_BASE + "tile_0011.png"))

	_anim_sprite.sprite_frames = sf
	_anim_sprite.play("walk")
	add_child(_anim_sprite)


func _ai_tick(_delta: float) -> void:
	if not is_on_floor():
		return

	var hit_wall := (_direction > 0.0 and wall_detector_right.is_colliding()) \
				 or (_direction < 0.0 and wall_detector_left.is_colliding())

	var at_ledge := (_direction > 0.0 and not ledge_detector_right.is_colliding()) \
				 or (_direction < 0.0 and not ledge_detector_left.is_colliding())

	if hit_wall or at_ledge:
		_direction *= -1.0

	velocity.x = _direction * MOVE_SPEED

	if _anim_sprite:
		_anim_sprite.flip_h = _direction < 0.0
		_anim_sprite.play("walk" if absf(velocity.x) > 1.0 else "idle")
