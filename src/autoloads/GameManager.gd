extends Node
## Global game state singleton. Accessible anywhere as GameManager.
## Tracks score, lives, current level, and handles game-over flow.

signal score_changed(new_score: int)
signal lives_changed(new_lives: int)
signal level_completed
signal game_over

const STARTING_LIVES := 3
const LEVEL_SCENES: Array[String] = [
	"res://src/world/levels/Level01.tscn",
	"res://src/world/levels/Level02.tscn",
]

var score: int = 0
var lives: int = STARTING_LIVES
var current_level_index: int = 0
var current_checkpoint: Vector2 = Vector2.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)


func lose_life() -> void:
	lives -= 1
	lives_changed.emit(lives)
	if lives <= 0:
		game_over.emit()
		SceneTransition.change_scene("res://src/ui/MainMenu.tscn")
	else:
		_respawn_player()


func complete_level() -> void:
	level_completed.emit()
	current_level_index += 1
	if current_level_index >= LEVEL_SCENES.size():
		# All levels finished — return to main menu or show credits
		SceneTransition.change_scene("res://src/ui/MainMenu.tscn")
	else:
		SceneTransition.change_scene(LEVEL_SCENES[current_level_index])


func start_game() -> void:
	score = 0
	lives = STARTING_LIVES
	current_level_index = 0
	current_checkpoint = Vector2.ZERO
	SceneTransition.change_scene(LEVEL_SCENES[current_level_index])


func set_checkpoint(position: Vector2) -> void:
	current_checkpoint = position


func _respawn_player() -> void:
	# Reload current level; player will spawn at current_checkpoint if set
	SceneTransition.change_scene(LEVEL_SCENES[current_level_index])
