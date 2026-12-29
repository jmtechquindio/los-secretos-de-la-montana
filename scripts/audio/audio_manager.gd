extends Node
## Control de audio y volúmenes independientes.

var music_volume: float = 0.8
var sfx_volume: float = 0.9
var ambience_volume: float = 0.85


func set_bus_volume_linear(bus_name: String, value: float) -> void:
	var clamped: float = clampf(value, 0.0, 1.0)
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(clamped, 0.0001)))
