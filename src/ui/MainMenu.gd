extends Control
## Main menu screen. Entry point of the application.

@onready var play_button:  Button = $CenterContainer/VBoxContainer/PlayButton
@onready var quit_button:  Button = $CenterContainer/VBoxContainer/QuitButton


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	AudioManager.play_music("menu")


func _on_play_pressed() -> void:
	GameManager.start_game()


func _on_quit_pressed() -> void:
	# No-op on web export; works on desktop
	get_tree().quit()
