"""Validador documental y de referencias del proyecto Los Secretos de la Montaña.

Verifica:
1. Integridad de registros JSON, existencia de fuentes y estados válidos.
2. IDs únicos en toda la base de conocimiento y misiones.
3. Consistencia aritmética de las seis zonas oficiales UNESCO del PCC.
4. Distinción legal entre inscripción UNESCO y Ley 2245 de 2022 (Huila).
5. Existencia en disco de los recursos res:// referenciados en project.godot y .tscn.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = ROOT / "data"

VALID_STATUSES = {"VERIFICADO", "EN REVISIÓN", "TESTIMONIO", "FICCIÓN"}
REQUIRED_RECORD_FIELDS = {
    "id",
    "name",
    "description",
    "category",
    "source_ids",
    "institution",
    "consulted_date",
    "verification_status",
}


def load_json(path: Path) -> dict:
    with path.open("r", encoding="utf-8") as fh:
        return json.load(fh)


def validate() -> int:
    errors: list[str] = []
    warnings: list[str] = []

    sources_path = DATA_DIR / "sources" / "sources_registry.json"
    overview_path = DATA_DIR / "pcc" / "overview.json"
    zones_path = DATA_DIR / "pcc" / "zones.json"
    departments_path = DATA_DIR / "departments" / "departments.json"
    quindio_path = DATA_DIR / "municipalities" / "quindio_zona_d.json"
    others_path = DATA_DIR / "municipalities" / "pcc_caldas_risaralda_valle.json"
    species_path = DATA_DIR / "biodiversity" / "quindio_species.json"
    destinations_path = DATA_DIR / "destinations" / "quindio_destinations.json"
    missions_path = DATA_DIR / "missions" / "prototype_missions.json"
    dialogues_path = DATA_DIR / "heritage" / "prototype_dialogues.json"

    for p in (sources_path, overview_path, zones_path, departments_path, quindio_path, others_path, species_path, destinations_path, missions_path, dialogues_path):
        if not p.exists():
            errors.append(f"Archivo faltante: {p.relative_to(ROOT)}")
    if errors:
        for e in errors:
            print(f"[ERROR] {e}")
        return 1

    # 1. Fuentes
    sources_data = load_json(sources_path)
    source_ids: set[str] = set()
    for src in sources_data.get("sources", []):
        sid = src.get("id")
        if not sid:
            errors.append("Fuente sin campo 'id'.")
            continue
        if sid in source_ids:
            errors.append(f"ID de fuente duplicado: {sid}")
        source_ids.add(sid)
        if src.get("verification_status") not in VALID_STATUSES:
            errors.append(f"Fuente {sid} tiene estado inválido: {src.get('verification_status')}")
        if not src.get("consulted_date"):
            errors.append(f"Fuente {sid} no tiene fecha de consulta.")

    seen_ids: set[str] = set()

    def check_record(rec: dict, origin: str, required: set[str] = REQUIRED_RECORD_FIELDS) -> None:
        missing = required - set(rec.keys())
        if missing:
            errors.append(f"{origin}: faltan campos obligatorios: {sorted(missing)}")
        rid = rec.get("id")
        if rid in seen_ids:
            errors.append(f"{origin}: ID duplicado '{rid}'")
        elif rid:
            seen_ids.add(rid)
        status = rec.get("verification_status")
        if status not in VALID_STATUSES:
            errors.append(f"{origin} ({rid}): estado inválido '{status}'")
        for ref in rec.get("source_ids", []):
            if ref not in source_ids:
                errors.append(f"{origin} ({rid}): fuente no registrada '{ref}'")
        if status == "VERIFICADO" and not rec.get("source_ids"):
            errors.append(f"{origin} ({rid}): marcado como VERIFICADO sin fuentes.")

    # 2. Overview PCC
    overview = load_json(overview_path)
    check_record(overview, "overview.json")
    dist = overview.get("national_framework_distinction", {})
    if dist.get("is_huila_part_of_original_unesco_inscription") is not False:
        errors.append("overview.json: la distinción UNESCO vs. Ley 2245 (Huila) es incorrecta o falta.")

    # 3. Seis zonas
    zones = load_json(zones_path).get("zones", [])
    if len(zones) != 6:
        errors.append(f"zones.json: se esperaban 6 zonas UNESCO, se encontraron {len(zones)}.")
    main_sum = 0
    buffer_sum = 0
    zone_ids: set[str] = set()
    for z in zones:
        check_record(z, "zones.json")
        zone_ids.add(z.get("id", ""))
        main_sum += z.get("main_area_ha", 0)
        buffer_sum += z.get("buffer_area_ha", 0)

    metrics = overview.get("metrics", {})
    if main_sum != metrics.get("main_area_ha"):
        errors.append(f"Inconsistencia de área principal: suma={main_sum}, overview={metrics.get('main_area_ha')}")
    buffer_diff = abs(buffer_sum - metrics.get("buffer_area_ha", 0))
    if buffer_diff > 1:
        errors.append(f"Inconsistencia de amortiguamiento: suma={buffer_sum}, overview={metrics.get('buffer_area_ha')}")
    elif buffer_diff == 1:
        warnings.append(f"Diferencia de redondeo de 1 ha en amortiguamiento: suma zonas={buffer_sum}, global={metrics.get('buffer_area_ha')}.")

    # 4. Departamentos
    departments = load_json(departments_path).get("departments", [])
    for d in departments:
        check_record(d, "departments.json")
        for zid in d.get("unesco_zones", []):
            if zid not in zone_ids:
                errors.append(f"departments.json ({d.get('id')}): zona inexistente '{zid}'")

    # 5. Municipios Quindío (Zona D) y otros departamentos (Zonas A, B, C, E, F)
    municipalities = load_json(quindio_path).get("municipalities", [])
    for m in municipalities:
        check_record(m, "quindio_zona_d.json")
        if m.get("unesco_zone") not in zone_ids:
            errors.append(f"quindio_zona_d.json ({m.get('id')}): zona inexistente '{m.get('unesco_zone')}'")

    other_municipalities = load_json(others_path).get("municipalities", [])
    for m2 in other_municipalities:
        check_record(m2, "pcc_caldas_risaralda_valle.json")
        if m2.get("unesco_zone") not in zone_ids:
            errors.append(f"pcc_caldas_risaralda_valle.json ({m2.get('id')}): zona inexistente '{m2.get('unesco_zone')}'")

    # 5b. Biodiversidad y destinos Quindío
    species = load_json(species_path).get("species", [])
    for s in species:
        check_record(s, "quindio_species.json")

    destinations = load_json(destinations_path).get("destinations", [])
    for dest in destinations:
        check_record(dest, "quindio_destinations.json")

    # 6. Misiones y diálogos
    mission_required = (REQUIRED_RECORD_FIELDS - {"name"}) | {"title", "objectives"}
    missions = load_json(missions_path).get("missions", [])
    for m in missions:
        check_record(m, "prototype_missions.json", required=mission_required)

    dialogues = load_json(dialogues_path).get("dialogues", {})
    for npc_id, entry in dialogues.items():
        if entry.get("verification_status") not in VALID_STATUSES:
            errors.append(f"prototype_dialogues.json ({npc_id}): estado inválido.")
        if not entry.get("lines"):
            errors.append(f"prototype_dialogues.json ({npc_id}): sin líneas de diálogo.")

    # 7. Referencias res:// en project.godot y escenas .tscn
    ref_pattern = re.compile(r"res://([A-Za-z0-9_./\-]+)")
    checked_refs = 0
    for target_file in [ROOT / "project.godot", *sorted((ROOT / "scenes").rglob("*.tscn"))]:
        text = target_file.read_text(encoding="utf-8")
        for match in ref_pattern.findall(text):
            checked_refs += 1
            if not (ROOT / match).exists():
                errors.append(f"{target_file.relative_to(ROOT)}: referencia res://{match} no existe.")

    print("=== VALIDACIÓN INTEGRAL — LOS SECRETOS DE LA MONTAÑA ===")
    print(f"Fuentes registradas: {len(source_ids)}")
    print(f"Registros auditados: {len(seen_ids)}")
    print(f"Departamentos: {len(departments)} | Municipios cargados: {len(municipalities) + len(other_municipalities)}")
    print(f"Especies: {len(species)} | Destinos turísticos: {len(destinations)}")
    print(f"Misiones: {len(missions)} | Diálogos NPC: {len(dialogues)}")
    print(f"Referencias res:// verificadas: {checked_refs}")
    print(f"Suma área principal (ha): {main_sum} | Amortiguamiento (ha): {buffer_sum}")
    for w in warnings:
        print(f"[AVISO] {w}")
    for e in errors:
        print(f"[ERROR] {e}")

    if errors:
        print(f"RESULTADO: FALLÓ ({len(errors)} error/es)")
        return 1
    print("RESULTADO: APROBADO (0 errores)")
    return 0


if __name__ == "__main__":
    sys.exit(validate())
