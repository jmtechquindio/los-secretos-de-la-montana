extends Node
## Estado global del mundo, regiones desbloqueadas y condiciones ambientales.

signal region_changed(region_id: String)

var current_region_id: String = "PROTOTIPO-FINCA-QUINDIO"
var unlocked_zones: Array[String] = ["PCC-ZONA-D"]


func set_region(region_id: String) -> void:
	current_region_id = region_id
	region_changed.emit(region_id)


func unlock_zone(zone_id: String) -> void:
	if not unlocked_zones.has(zone_id):
		unlocked_zones.append(zone_id)


func serialize() -> Dictionary:
	return {
		"current_region_id": current_region_id,
		"unlocked_zones": unlocked_zones.duplicate()
	}


func deserialize(data: Dictionary) -> void:
	current_region_id = str(data.get("current_region_id", "PROTOTIPO-FINCA-QUINDIO"))
	unlocked_zones.clear()
	for z in data.get("unlocked_zones", ["PCC-ZONA-D"]):
		unlocked_zones.append(str(z))
