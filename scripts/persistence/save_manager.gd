extends Node
## Guardado y carga local offline-first en user://.

signal game_saved(path: String)
signal game_loaded(path: String)
signal save_error(message: String)

const DEFAULT_SAVE_PATH: String = "user://save_01.json"
const SAVE_SCHEMA_VERSION: String = "1.0.0"


func save_game(player_position: Vector2 = Vector2.ZERO, path: String = DEFAULT_SAVE_PATH) -> bool:
	var payload: Dictionary = {
		"schema_version": SAVE_SCHEMA_VERSION,
		"saved_at_unix": Time.get_unix_time_from_system(),
		"player_position": {"x": player_position.x, "y": player_position.y},
		"world": WorldManager.serialize(),
		"inventory": InventoryManager.serialize(),
		"collectibles": CollectibleManager.serialize(),
		"quests": QuestManager.serialize()
	}
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		save_error.emit("No se pudo abrir el archivo para guardar: %s" % path)
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	game_saved.emit(path)
	return true


func load_game(path: String = DEFAULT_SAVE_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		save_error.emit("No existe una partida guardada en: %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		save_error.emit("El archivo de guardado está dañado.")
		return {}
	var data: Dictionary = parsed
	WorldManager.deserialize(data.get("world", {}))
	InventoryManager.deserialize(data.get("inventory", {}))
	CollectibleManager.deserialize(data.get("collectibles", {}))
	QuestManager.deserialize(data.get("quests", {}))
	game_loaded.emit(path)
	return data
