extends CharacterBody2D
## Player controller with coyote time, jump buffering, and double-jump.

signal died
signal hurt(remaining_health: int)

# ── Movement ──────────────────────────────────────────────────────────────────
const SPEED             := 200.0
const ACCELERATION      := 1200.0
const DECELERATION      := 1600.0
const AIR_ACCEL         := 600.0
const AIR_DECEL         := 400.0

# ── Jumping ───────────────────────────────────────────────────────────────────
const JUMP_VELOCITY         := -560.0
const DOUBLE_JUMP_VELOCITY  := -460.0
const COYOTE_TIME           := 0.12
const JUMP_BUFFER_TIME      := 0.10
const JUMP_CUT_MULTIPLIER   := 0.4

# ── Health ────────────────────────────────────────────────────────────────────
const MAX_HEALTH := 3

# Kenney Pixel Platformer — Characters row 0 (tile_0000–tile_0008)
# 0=idle  1=walk_a  2=walk_b  3=jump  4=fall  5=crouch  6=hurt
const CHAR_BASE := "res://assets/kenney_pixel-platformer/Tiles/Characters/"
const SPRITE_SCALE := Vector2(2.0, 2.0)  # 24 px → 48 px

var health: int = MAX_HEALTH
var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _was_on_floor: bool = false
var _double_jump_available: bool = false
var _invincible: bool = false
var _invincible_timer: float = 0.0
var _anim_sprite: AnimatedSprite2D

const INVINCIBILITY_DURATION := 1.2

@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group("player")
	_setup_sprite()
	if GameManager.current_checkpoint != Vector2.ZERO:
		call_deferred("set_global_position", GameManager.current_checkpoint)


func _setup_sprite() -> void:
	_anim_sprite = AnimatedSprite2D.new()
	_anim_sprite.scale = SPRITE_SCALE
	# Center the 24 px tile on the capsule origin
	_anim_sprite.position = Vector2(0, -12)

	var sf := SpriteFrames.new()
	sf.remove_animation("default")

	_add_anim(sf, "idle", [0],    8.0, true)
	_add_anim(sf, "run",  [1, 2], 8.0, true)
	_add_anim(sf, "jump", [3],    8.0, false)
	_add_anim(sf, "fall", [4],    8.0, false)
	_add_anim(sf, "hurt", [6],    8.0, false)

	_anim_sprite.sprite_frames = sf
	_anim_sprite.play("idle")
	add_child(_anim_sprite)


func _add_anim(sf: SpriteFrames, name: String, indices: Array,
		fps: float, loop: bool) -> void:
	sf.add_animation(name)
	sf.set_animation_loop(name, loop)
	sf.set_animation_speed(name, fps)
	for i in indices:
		var path := CHAR_BASE + "tile_%04d.png" % i
		sf.add_frame(name, load(path))


func _physics_process(delta: float) -> void:
	_tick_timers(delta)
	_apply_gravity(delta)
	_handle_jump()
	_handle_horizontal(delta)
	_update_animation()
	move_and_slide()
	_check_floor_state()


func take_damage(amount: int = 1) -> void:
	if _invincible:
		return
	health -= amount
	hurt.emit(health)
	AudioManager.play_sfx("hurt")
	_start_invincibility()
	if health <= 0:
		_die()


func _die() -> void:
	AudioManager.play_sfx("death")
	died.emit()
	GameManager.lose_life()


# ── Movement helpers ──────────────────────────────────────────────────────────

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += _gravity * delta


func _handle_jump() -> void:
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME

	var can_coyote_jump := _coyote_timer > 0.0 and not is_on_floor()
	var grounded_jump   := is_on_floor()

	if _jump_buffer_timer > 0.0 and (grounded_jump or can_coyote_jump):
		velocity.y = JUMP_VELOCITY
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		_double_jump_available = true
		AudioManager.play_sfx("jump")
	elif Input.is_action_just_pressed("jump") and _double_jump_available:
		velocity.y = DOUBLE_JUMP_VELOCITY
		_double_jump_available = false
		AudioManager.play_sfx("jump")

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= JUMP_CUT_MULTIPLIER


func _handle_horizontal(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	var accel := ACCELERATION if is_on_floor() else AIR_ACCEL
	var decel := DECELERATION if is_on_floor() else AIR_DECEL

	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * SPEED, accel * delta)
		if _anim_sprite:
			_anim_sprite.flip_h = direction < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, decel * delta)


func _check_floor_state() -> void:
	var on_floor := is_on_floor()
	if _was_on_floor and not on_floor:
		_coyote_timer = COYOTE_TIME
	if on_floor:
		_double_jump_available = false
		if not _was_on_floor:
			AudioManager.play_sfx("land")
	_was_on_floor = on_floor


func _tick_timers(delta: float) -> void:
	_coyote_timer      = maxf(_coyote_timer - delta, 0.0)
	_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)
	if _invincible:
		_invincible_timer -= delta
		if _invincible_timer <= 0.0:
			_invincible = false
			modulate.a = 1.0


func _start_invincibility() -> void:
	_invincible = true
	_invincible_timer = INVINCIBILITY_DURATION
	var tween := create_tween().set_loops()
	tween.tween_property(self, "modulate:a", 0.2, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
	get_tree().create_timer(INVINCIBILITY_DURATION).timeout.connect(tween.kill)


# ── Animation ─────────────────────────────────────────────────────────────────

func _update_animation() -> void:
	if not _anim_sprite:
		return
	var anim: String
	if not is_on_floor():
		anim = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 10.0:
		anim = "run"
	else:
		anim = "idle"
	if _anim_sprite.animation != anim:
		_anim_sprite.play(anim)
