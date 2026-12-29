extends Node
## Gestiona fichas de turismo real diferenciando lugares patrimoniales,
## áreas protegidas, propiedad privada y rutas virtuales del juego.

var destinations_by_id: Dictionary = {}


func register_destination(dest: Dictionary) -> void:
	if dest.has("id"):
		destinations_by_id[str(dest["id"])] = dest


func get_destination(dest_id: String) -> Dictionary:
	return destinations_by_id.get(dest_id, {})


func is_virtual_route(dest_id: String) -> bool:
	var d: Dictionary = get_destination(dest_id)
	return str(d.get("place_type", "")) == "ruta_virtual_juego"
