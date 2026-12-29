extends Node
## Gestiona diálogos ramificados desde JSON y notifica eventos al QuestManager.

signal dialogue_started(speaker: String, verification_status: String)
signal dialogue_line_changed(text: String, choices: Array)
signal dialogue_ended(npc_id: String)

const DIALOGUES_PATH: String = "res://data/heritage/prototype_dialogues.json"

var dialogues: Dictionary = {}
var current_npc_id: String = ""
var current_line_index: int = -1
var is_active: bool = false


func _ready() -> void:
	load_dialogues(DIALOGUES_PATH)


func load_dialogues(path: String) -> void:
	if not FileAccess.file_exists(path):
		push_warning("DialogueManager: archivo no encontrado: %s" % path)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		dialogues = parsed.get("dialogues", {})


func start_dialogue(npc_id: String) -> void:
	if not dialogues.has(npc_id):
		push_warning("DialogueManager: sin diálogo para %s" % npc_id)
		return
	current_npc_id = npc_id
	current_line_index = 0
	is_active = true
	var entry: Dictionary = dialogues[npc_id]
	dialogue_started.emit(str(entry.get("speaker", npc_id)), str(entry.get("verification_status", "FICCIÓN")))
	_emit_current_line()


func choose_option(choice_index: int) -> void:
	if not is_active:
		return
	var lines: Array = dialogues[current_npc_id].get("lines", [])
	if current_line_index < 0 or current_line_index >= lines.size():
		end_dialogue()
		return
	var choices: Array = lines[current_line_index].get("choices", [])
	if choice_index < 0 or choice_index >= choices.size():
		end_dialogue()
		return
	var next_index: int = int(choices[choice_index].get("next", -1))
	if next_index < 0 or next_index >= lines.size():
		end_dialogue()
	else:
		current_line_index = next_index
		_emit_current_line()


func end_dialogue() -> void:
	if not is_active:
		return
	var finished_id: String = current_npc_id
	is_active = false
	current_npc_id = ""
	current_line_index = -1
	QuestManager.notify_event("talk_npc", finished_id)
	dialogue_ended.emit(finished_id)


func _emit_current_line() -> void:
	var lines: Array = dialogues[current_npc_id].get("lines", [])
	if current_line_index >= 0 and current_line_index < lines.size():
		var line: Dictionary = lines[current_line_index]
		dialogue_line_changed.emit(str(line.get("text", "")), line.get("choices", []))
