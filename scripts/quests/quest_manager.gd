extends Node
## Gestiona misiones definidas en JSON y su progreso por objetivos.

signal quest_updated(quest_id: String, objective_id: String)
signal quest_completed(quest_id: String)

const PROTOTYPE_MISSIONS_PATH: String = "res://data/missions/prototype_missions.json"

var quests: Dictionary = {}
var completed_objectives: Dictionary = {}
var completed_quests: Array[String] = []


func _ready() -> void:
	load_missions(PROTOTYPE_MISSIONS_PATH)


func load_missions(path: String) -> void:
	if not FileAccess.file_exists(path):
		push_warning("QuestManager: archivo no encontrado: %s" % path)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		push_error("QuestManager: JSON inválido en %s" % path)
		return
	for m in parsed.get("missions", []):
		if m is Dictionary and m.has("id"):
			quests[str(m["id"])] = m


func notify_event(event_type: String, target_id: String) -> void:
	for quest_id in quests.keys():
		if completed_quests.has(quest_id):
			continue
		var quest: Dictionary = quests[quest_id]
		for obj in quest.get("objectives", []):
			if str(obj.get("type", "")) == event_type and str(obj.get("target_id", "")) == target_id:
				var oid: String = str(obj.get("id", ""))
				if not completed_objectives.has(quest_id):
					completed_objectives[quest_id] = []
				var done_list: Array = completed_objectives[quest_id]
				if not done_list.has(oid):
					done_list.append(oid)
					quest_updated.emit(quest_id, oid)
					_check_quest_completion(quest_id)


func _check_quest_completion(quest_id: String) -> void:
	var quest: Dictionary = quests.get(quest_id, {})
	var objs: Array = quest.get("objectives", [])
	var done_list: Array = completed_objectives.get(quest_id, [])
	if objs.size() > 0 and done_list.size() >= objs.size():
		completed_quests.append(quest_id)
		var rewards: Dictionary = quest.get("rewards", {})
		var stamp: String = str(rewards.get("passport_stamp", ""))
		if stamp != "":
			CollectibleManager.earn_stamp(stamp)
		quest_completed.emit(quest_id)


func get_active_summary() -> String:
	var lines: Array[String] = []
	for quest_id in quests.keys():
		var q: Dictionary = quests[quest_id]
		var status: String = "[Completada]" if completed_quests.has(quest_id) else "[Activa]"
		lines.append("%s %s" % [status, str(q.get("title", quest_id))])
		var done_list: Array = completed_objectives.get(quest_id, [])
		for obj in q.get("objectives", []):
			var mark: String = "✓" if done_list.has(str(obj.get("id", ""))) else "○"
			lines.append("  %s %s" % [mark, str(obj.get("description", ""))])
	return "\n".join(lines)


func serialize() -> Dictionary:
	return {
		"completed_objectives": completed_objectives.duplicate(true),
		"completed_quests": completed_quests.duplicate()
	}


func deserialize(data: Dictionary) -> void:
	completed_objectives = data.get("completed_objectives", {}).duplicate(true)
	completed_quests.clear()
	for q in data.get("completed_quests", []):
		completed_quests.append(str(q))
