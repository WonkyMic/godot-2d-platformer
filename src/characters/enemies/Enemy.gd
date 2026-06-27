extends CharacterBody2D
## Abstract base class for all enemies.
## Extend this and override _ai_tick() to implement enemy behavior.
##
## Enemies damage the player on contact via their Hitbox Area2D.

signal died

const GRAVITY := 980.0

var health: int = 1
var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += _gravity * delta
	_ai_tick(delta)
	move_and_slide()


# Override in subclasses to implement movement/attack patterns
func _ai_tick(_delta: float) -> void:
	pass


func take_damage(amount: int = 1) -> void:
	health -= amount
	if health <= 0:
		_die()


func _die() -> void:
	died.emit()
	GameManager.add_score(100)
	queue_free()


# Called by Hitbox when it overlaps the player's Hurtbox
func _on_hitbox_body_entered(body: Node) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1)
