extends Node
## Gestiona la base de conocimiento documental offline-first desde res://data/.

signal knowledge_loaded(total_records: int)

const SOURCES_PATH: String = "res://data/sources/sources_registry.json"
const OVERVIEW_PATH: String = "res://data/pcc/overview.json"
const ZONES_PATH: String = "res://data/pcc/zones.json"
const DEPARTMENTS_PATH: String = "res://data/departments/departments.json"
const QUINDIO_MUNICIPALITIES_PATH: String = "res://data/municipalities/quindio_zona_d.json"
const OTHER_MUNICIPALITIES_PATH: String = "res://data/municipalities/pcc_caldas_risaralda_valle.json"
const QUINDIO_SPECIES_PATH: String = "res://data/biodiversity/quindio_species.json"
const QUINDIO_DESTINATIONS_PATH: String = "res://data/destinations/quindio_destinations.json"

var sources_by_id: Dictionary = {}
var records_by_id: Dictionary = {}


func _ready() -> void:
	load_local_database()


func load_local_database() -> void:
	sources_by_id.clear()
	records_by_id.clear()

	var sources_json: Dictionary = _load_json(SOURCES_PATH)
	for src in sources_json.get("sources", []):
		if src is Dictionary and src.has("id"):
			sources_by_id[str(src["id"])] = src

	var overview: Dictionary = _load_json(OVERVIEW_PATH)
	if overview.has("id"):
		records_by_id[str(overview["id"])] = overview

	for z in _load_json(ZONES_PATH).get("zones", []):
		if z is Dictionary and z.has("id"):
			records_by_id[str(z["id"])] = z

	for d in _load_json(DEPARTMENTS_PATH).get("departments", []):
		if d is Dictionary and d.has("id"):
			records_by_id[str(d["id"])] = d

	for m in _load_json(QUINDIO_MUNICIPALITIES_PATH).get("municipalities", []):
		if m is Dictionary and m.has("id"):
			records_by_id[str(m["id"])] = m

	for m2 in _load_json(OTHER_MUNICIPALITIES_PATH).get("municipalities", []):
		if m2 is Dictionary and m2.has("id"):
			records_by_id[str(m2["id"])] = m2

	for s in _load_json(QUINDIO_SPECIES_PATH).get("species", []):
		if s is Dictionary and s.has("id"):
			records_by_id[str(s["id"])] = s

	for dest in _load_json(QUINDIO_DESTINATIONS_PATH).get("destinations", []):
		if dest is Dictionary and dest.has("id"):
			records_by_id[str(dest["id"])] = dest
			TourismManager.register_destination(dest)

	knowledge_loaded.emit(records_by_id.size())


func get_record(record_id: String) -> Dictionary:
	return records_by_id.get(record_id, {})


func get_source(source_id: String) -> Dictionary:
	return sources_by_id.get(source_id, {})


func get_records_by_category(category: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for rec in records_by_id.values():
		if str(rec.get("category", "")) == category:
			result.append(rec)
	return result


func is_verified(record_id: String) -> bool:
	var rec: Dictionary = get_record(record_id)
	return str(rec.get("verification_status", "")) == "VERIFICADO"


func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("KnowledgeManager: archivo no encontrado: %s" % path)
		return {}
	var text: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed
	push_error("KnowledgeManager: JSON inválido en %s" % path)
	return {}
