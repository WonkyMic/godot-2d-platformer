extends Node2D
## Base script for all levels. Wires up the player, HUD, and death/complete zones.
## Each Level scene should have this script attached to its root node.

@onready var player: CharacterBody2D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var death_zone: Area2D = $DeathZone
@onready var goal_zone: Area2D = $GoalZone


func _ready() -> void:
	_build_ground()

	if player:
		player.died.connect(_on_player_died)
		player.hurt.connect(_on_player_hurt)
		GameManager.score_changed.connect(_on_score_changed)
		GameManager.lives_changed.connect(_on_lives_changed)

	if death_zone:
		death_zone.body_entered.connect(_on_death_zone_body_entered)

	if goal_zone:
		goal_zone.body_entered.connect(_on_goal_zone_body_entered)

	if hud:
		hud.update_lives(GameManager.lives)
		hud.update_score(GameManager.score)

	AudioManager.play_music("level_theme")


## Builds physics ground and platforms entirely in code so collision is guaranteed.
## Override _get_platform_rects() in a subclass to define a level's geometry.
func _build_ground() -> void:
	for rect_data in _get_platform_rects():
		var pos:   Vector2 = rect_data[0]
		var size:  Vector2 = rect_data[1]
		var color: Color   = rect_data[2]
		_make_platform(pos, size, color)


## Returns an Array of [position, size, color] for every solid surface in the level.
## Override this in per-level scripts to design layout without touching the scene file.
func _get_platform_rects() -> Array:
	return [
		# [center_position,        size,             color]
		[Vector2(640,  700), Vector2(2000, 32), Color(0.35, 0.6,  0.25)],  # main ground
		[Vector2(400,  580), Vector2(200,  20), Color(0.55, 0.35, 0.15)],  # platform A
		[Vector2(700,  500), Vector2(160,  20), Color(0.55, 0.35, 0.15)],  # platform B
		[Vector2(950,  420), Vector2(200,  20), Color(0.55, 0.35, 0.15)],  # platform C
	]


func _make_platform(center: Vector2, size: Vector2, _color: Color) -> void:
	var body := StaticBody2D.new()
	body.position = center

	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	col.shape = rect
	body.add_child(col)

	_tile_platform(body, size)
	add_child(body)


func _tile_platform(body: StaticBody2D, size: Vector2) -> void:
	# Tile the platform surface with kenney ground/grass tiles.
	# Tile size is 18 px; we draw top-row (grass cap) and fill below with dirt.
	const TILE_SIZE   := 18
	const TILES_PATH  := "res://assets/kenney_pixel-platformer/Tiles/"
	# Row 0 of the tileset: grass-top tiles around index 0–2; dirt fill ~22
	const GRASS_TILES := ["tile_0000.png", "tile_0001.png", "tile_0002.png"]
	const DIRT_TILE   := "tile_0022.png"

	var cols := int(ceil(size.x / TILE_SIZE))
	var rows := int(ceil(size.y / TILE_SIZE))

	for row in rows:
		for col in cols:
			var spr := Sprite2D.new()
			var tile_name: String = GRASS_TILES[col % GRASS_TILES.size()] if row == 0 else DIRT_TILE
			var tex_path := TILES_PATH + tile_name
			if ResourceLoader.exists(tex_path):
				spr.texture = load(tex_path)
			spr.centered = false
			spr.position = Vector2(
				col * TILE_SIZE - size.x * 0.5,
				row * TILE_SIZE - size.y * 0.5
			)
			body.add_child(spr)


# ── Signal handlers ───────────────────────────────────────────────────────────

func _on_player_died() -> void:
	pass  # GameManager.lose_life() is already called inside Player._die()


func _on_player_hurt(remaining_health: int) -> void:
	if hud:
		hud.update_health(remaining_health)


func _on_score_changed(new_score: int) -> void:
	if hud:
		hud.update_score(new_score)


func _on_lives_changed(new_lives: int) -> void:
	if hud:
		hud.update_lives(new_lives)


func _on_death_zone_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	body.take_damage(body.health)


func _on_goal_zone_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		AudioManager.play_sfx("level_complete")
		GameManager.complete_level()
