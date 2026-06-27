extends CanvasLayer
## Handles scene changes with a fade-to-black transition.
## Usage: SceneTransition.change_scene("res://src/world/levels/Level01.tscn")

signal transition_finished

const FADE_DURATION := 0.3

var _color_rect: ColorRect
var _tween: Tween


func _ready() -> void:
	layer = 100  # Always on top
	_color_rect = ColorRect.new()
	_color_rect.color = Color.BLACK
	_color_rect.modulate.a = 0.0
	_color_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_color_rect)


func change_scene(path: String) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_tween.tween_property(_color_rect, "modulate:a", 1.0, FADE_DURATION)
	_tween.tween_callback(func() -> void:
		get_tree().change_scene_to_file(path)
		_fade_in()
	)


func _fade_in() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_color_rect, "modulate:a", 0.0, FADE_DURATION)
	_tween.tween_callback(func() -> void:
		_color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		transition_finished.emit()
	)
