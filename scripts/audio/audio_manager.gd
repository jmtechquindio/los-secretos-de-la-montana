extends Node
## Control de audio, música regional andina en bucle y volúmenes independientes.

signal music_toggled(enabled: bool)

const BACKGROUND_MUSIC_PATH: String = "res://assets/audio/musica_montana_cafetera.wav"

var music_volume: float = 0.65
var sfx_volume: float = 0.9
var ambience_volume: float = 0.85
var music_enabled: bool = true

var _music_player: AudioStreamPlayer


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
	else:
		push_warning("AudioManager: pista musical no encontrada en %s" % BACKGROUND_MUSIC_PATH)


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
