extends Node
## Gestiona coleccionables éticos y las cinco categorías del Pasaporte del Explorador.

signal collectible_registered(collectible_id: String)
signal stamp_earned(category: String)

const PASSPORT_CATEGORIES: Array[String] = [
	"cultura_cafetera",
	"patrimonio_cultural",
	"biodiversidad",
	"geografia_montana",
	"turismo_responsable"
]

var registered_collectibles: Array[String] = []
var earned_stamps: Dictionary = {}


func register_collectible(collectible_id: String, passport_category: String = "") -> bool:
	if registered_collectibles.has(collectible_id):
		return false
	registered_collectibles.append(collectible_id)
	collectible_registered.emit(collectible_id)
	if passport_category != "" and passport_category in PASSPORT_CATEGORIES:
		earn_stamp(passport_category)
	return true


func earn_stamp(category: String) -> void:
	if category in PASSPORT_CATEGORIES and not earned_stamps.get(category, false):
		earned_stamps[category] = true
		stamp_earned.emit(category)


func has_stamp(category: String) -> bool:
	return bool(earned_stamps.get(category, false))


func serialize() -> Dictionary:
	return {
		"registered_collectibles": registered_collectibles.duplicate(),
		"earned_stamps": earned_stamps.duplicate(true)
	}


func deserialize(data: Dictionary) -> void:
	registered_collectibles.clear()
	for c in data.get("registered_collectibles", []):
		registered_collectibles.append(str(c))
	earned_stamps = data.get("earned_stamps", {}).duplicate(true)
