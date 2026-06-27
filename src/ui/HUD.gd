extends CanvasLayer
## In-game HUD. Updated via method calls from Level.gd.
## Displays score, lives, and player health.

@onready var score_label:  Label = $MarginContainer/HBoxContainer/ScoreLabel
@onready var lives_label:  Label = $MarginContainer/HBoxContainer/LivesLabel
@onready var health_bar:   HBoxContainer = $MarginContainer/HBoxContainer/HealthBar


func update_score(value: int) -> void:
	if score_label:
		score_label.text = "Score: %d" % value


func update_lives(value: int) -> void:
	if lives_label:
		lives_label.text = "Lives: %d" % value


func update_health(value: int) -> void:
	if not health_bar:
		return
	# Each child of HealthBar is a heart icon; grey out depleted ones
	for i in health_bar.get_child_count():
		var heart: TextureRect = health_bar.get_child(i)
		heart.modulate = Color.WHITE if i < value else Color(0.3, 0.3, 0.3)
