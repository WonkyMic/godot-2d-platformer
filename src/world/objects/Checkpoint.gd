extends Area2D
## Saves the player's respawn position when touched.
## Visually activates once triggered.

var _activated: bool = false

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _on_body_entered(body: Node) -> void:
	if _activated or not body.is_in_group("player"):
		return
	_activated = true
	GameManager.set_checkpoint(global_position)
	AudioManager.play_sfx("checkpoint")
	if animation_player and animation_player.has_animation("activate"):
		animation_player.play("activate")
