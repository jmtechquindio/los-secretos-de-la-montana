extends Node
## Control de audio, música regional andina en bucle y efectos de sonido arcade.

signal music_toggled(enabled: bool)

const BACKGROUND_MUSIC_PATH: String = "res://assets/audio/musica_montana_cafetera.wav"
const SFX_PATHS: Dictionary = {
	"jump": "res://assets/audio/sfx_jump.wav",
	"coin": "res://assets/audio/sfx_coin.wav",
	"stomp": "res://assets/audio/sfx_stomp.wav",
	"block": "res://assets/audio/sfx_block.wav",
	"hurt": "res://assets/audio/sfx_hurt.wav",
	"win": "res://assets/audio/sfx_win.wav"
}

var music_volume: float = 0.52
var sfx_volume: float = 0.85
var ambience_volume: float = 0.85
var music_enabled: bool = true

var _music_player: AudioStreamPlayer
var _sfx_streams: Dictionary = {}


func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "BackgroundMusicPlayer"
	_music_player.volume_db = linear_to_db(maxf(music_volume, 0.0001))
	add_child(_music_player)
	_music_player.finished.connect(_on_music_finished)

	if ResourceLoader.exists(BACKGROUND_MUSIC_PATH):
		var stream: AudioStream = load(BACKGROUND_MUSIC_PATH)
		if stream is AudioStreamWAV:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin = 0
			stream.loop_end = int(stream.get_length() * stream.mix_rate)
		_music_player.stream = stream
		if music_enabled:
			_music_player.play()

	for key in SFX_PATHS.keys():
		var path: String = str(SFX_PATHS[key])
		if ResourceLoader.exists(path):
			_sfx_streams[key] = load(path)


func play_sfx(sfx_name: String) -> void:
	if not music_enabled:
		return
	if not _sfx_streams.has(sfx_name):
		return
	var p: AudioStreamPlayer = AudioStreamPlayer.new()
	p.stream = _sfx_streams[sfx_name]
	p.volume_db = linear_to_db(maxf(sfx_volume, 0.0001))
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func ensure_music_playing() -> void:
	if _music_player == null or _music_player.stream == null:
		return
	if music_enabled and not _music_player.playing:
		_music_player.play()


func toggle_music() -> bool:
	music_enabled = not music_enabled
	if _music_player != null:
		if music_enabled:
			if not _music_player.playing and _music_player.stream != null:
				_music_player.play()
		else:
			_music_player.stop()
	music_toggled.emit(music_enabled)
	return music_enabled


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	if _music_player != null:
		_music_player.volume_db = linear_to_db(maxf(music_volume, 0.0001))


func set_bus_volume_linear(bus_name: String, value: float) -> void:
	var clamped: float = clampf(value, 0.0, 1.0)
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(clamped, 0.0001)))


func _on_music_finished() -> void:
	if music_enabled and _music_player != null and _music_player.stream != null:
		_music_player.play()
