extends Node
## Separa el Mapa Narrativo (ficción ilustrada) del Mapa Territorial (6 zonas UNESCO).


func get_territorial_zones_summary() -> Array[Dictionary]:
	return KnowledgeManager.get_records_by_category("zone")


func format_territorial_overview() -> String:
	var lines: Array[String] = []
	var overview: Dictionary = KnowledgeManager.get_record("PCC-OVERVIEW-001")
	if not overview.is_empty():
		var m: Dictionary = overview.get("metrics", {})
		lines.append("Paisaje Cultural Cafetero (UNESCO ID %s)" % str(overview.get("unesco_id", "1121")))
		lines.append("Área principal: %s ha | Amortiguamiento: %s ha" % [str(m.get("main_area_ha", "")), str(m.get("buffer_area_ha", ""))])
		lines.append("Municipios: %s principales + %s amortiguamiento" % [str(m.get("main_municipalities_count", "")), str(m.get("buffer_only_municipalities_count", ""))])
		lines.append("Nota legal: Huila pertenece a la Ley 2245 de 2022 (marco nacional), no a la inscripción original UNESCO.")
		lines.append("")
	for z in get_territorial_zones_summary():
		lines.append("• %s (%s) — %s — %s ha principal [%s]" % [
			str(z.get("name", "")),
			str(z.get("unesco_component_id", "")),
			str(z.get("department", "")),
			str(z.get("main_area_ha", "")),
			str(z.get("verification_status", ""))
		])
	return "\n".join(lines)
