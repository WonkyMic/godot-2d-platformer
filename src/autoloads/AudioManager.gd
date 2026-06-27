extends Node
## Central audio controller. Play SFX and music from anywhere via AudioManager.
##
## Usage:
##   AudioManager.play_sfx("jump")
##   AudioManager.play_music("level_theme")
##   AudioManager.stop_music()

const SFX_PATHS: Dictionary = {
	"jump":       "res://assets/audio/sfx/jump.wav",
	"land":       "res://assets/audio/sfx/land.wav",
	"coin":       "res://assets/audio/sfx/coin.wav",
	"hurt":       "res://assets/audio/sfx/hurt.wav",
	"death":      "res://assets/audio/sfx/death.wav",
	"checkpoint": "res://assets/audio/sfx/checkpoint.wav",
	"level_complete": "res://assets/audio/sfx/level_complete.wav",
}

const MUSIC_PATHS: Dictionary = {
	"menu":        "res://assets/audio/music/menu.ogg",
	"level_theme": "res://assets/audio/music/level_theme.ogg",
}

var _sfx_pool: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer

const SFX_POOL_SIZE := 8


func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	add_child(_music_player)

	for i in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_pool.append(p)


func play_sfx(key: String) -> void:
	if not SFX_PATHS.has(key):
		push_warning("AudioManager: unknown SFX key '%s'" % key)
		return
	var path: String = SFX_PATHS[key]
	if not ResourceLoader.exists(path):
		return  # Asset not yet added — silent fail during development
	var stream: AudioStream = load(path)
	var player := _get_free_sfx_player()
	if player:
		player.stream = stream
		player.play()


func play_music(key: String, loop: bool = true) -> void:
	if not MUSIC_PATHS.has(key):
		push_warning("AudioManager: unknown music key '%s'" % key)
		return
	var path: String = MUSIC_PATHS[key]
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = loop
	_music_player.stream = stream
	_music_player.play()


func stop_music() -> void:
	_music_player.stop()


func set_sfx_volume(linear: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(linear))


func set_music_volume(linear: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(linear))


func _get_free_sfx_player() -> AudioStreamPlayer:
	for p in _sfx_pool:
		if not p.playing:
			return p
	return _sfx_pool[0]  # Steal oldest slot if all busy
