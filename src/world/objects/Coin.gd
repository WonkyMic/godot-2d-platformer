extends Area2D
## Collectible coin. Awards points and plays a sound on collection.

@export var value: int = 10

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	var has_texture := $Sprite2D.texture != null if has_node("Sprite2D") else false
	if not has_texture:
		var rect := ColorRect.new()
		rect.color = Color(1.0, 0.85, 0.1)
		rect.size = Vector2(16, 16)
		rect.position = Vector2(-8, -8)
		add_child(rect)


func _on_body_entered(body: Node) -> void:
	if not body is CharacterBody2D:
		return
	GameManager.add_score(value)
	AudioManager.play_sfx("coin")
	# Disable collision immediately to prevent double-collection
	$CollisionShape2D.set_deferred("disabled", true)
	if animation_player:
		animation_player.play("collect")
		await animation_player.animation_finished
	queue_free()
