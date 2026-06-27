extends Camera2D
## Smooth follow camera that looks slightly ahead of the player's movement.

const LOOK_AHEAD_DISTANCE := 80.0  # Pixels to offset in movement direction
const LOOK_AHEAD_SPEED    := 4.0   # How fast the offset tracks direction changes

var _look_offset: float = 0.0


func _process(delta: float) -> void:
	var player := get_parent() as CharacterBody2D
	if not player:
		return
	var target_offset := player.velocity.x * (LOOK_AHEAD_DISTANCE / 200.0)
	_look_offset = lerpf(_look_offset, target_offset, LOOK_AHEAD_SPEED * delta)
	offset.x = _look_offset
