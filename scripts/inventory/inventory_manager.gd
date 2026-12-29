extends Node
## Inventario ético: almacena documentos, fotos, fichas y objetos narrativos.
## No permite registrar elementos marcados como extracción ilegal de especies.

signal item_added(item_id: String, item_data: Dictionary)
signal item_rejected(item_id: String, reason: String)

var items: Dictionary = {}


func add_item(item_id: String, title: String, category: String, description: String, protected_extraction: bool = false) -> bool:
	if protected_extraction:
		item_rejected.emit(item_id, "No se permite extraer especies ni recursos naturales protegidos.")
		return false
	if items.has(item_id):
		return false
	var data: Dictionary = {
		"id": item_id,
		"title": title,
		"category": category,
		"description": description
	}
	items[item_id] = data
	item_added.emit(item_id, data)
	return true


func has_item(item_id: String) -> bool:
	return items.has(item_id)


func get_all_items() -> Array:
	return items.values()


func serialize() -> Dictionary:
	return items.duplicate(true)


func deserialize(data: Dictionary) -> void:
	items = data.duplicate(true)
