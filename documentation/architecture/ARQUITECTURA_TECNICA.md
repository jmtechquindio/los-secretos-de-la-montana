# Arquitectura Técnica — Los Secretos de la Montaña

## 1. Principios Arquitectónicos

1. **Separación estricta entre código y conocimiento:** Ningún dato histórico, geográfico, turístico o bibliográfico se incrusta en GDScript. Todo reside en `data/*.json`.
2. **Modularidad desacoplada:** Cada sistema se implementa como un módulo pequeño con responsabilidad única, comunicándose mediante señales (`signals`) de Godot.
3. **Offline-first:** Todos los JSON validados se empaquetan dentro de `res://data/`. Las futuras actualizaciones opcionales con conexión se almacenarán en `user://data_cache/` con verificación de versión y respaldo seguro al paquete local.
4. **Trazabilidad documental:** El código valida que cada ficha expuesta al jugador contenga `verification_status` y referencias en `sources_registry.json`.

## 2. Stack Tecnológico

- **Motor:** Godot Engine 4.x (`4.8-stable` verificada como última estable al 2026-12-29).
- **Lenguaje:** GDScript (tipado estático recomendado en todos los módulos).
- **Datos:** JSON (UTF-8) para base de conocimiento, misiones y fuentes; `.tres`/`.res` únicamente para recursos nativos de Godot (temas UI, curvas de cámara, configuraciones de audio).
- **Validación automática de datos:** Python 3.12 (disponible en el entorno) para `tests/data_validation/validate_data.py` en CI/local, complementado por pruebas GDScript cuando Godot esté instalado.

## 3. Módulos y Responsabilidades

| Módulo | Carpeta | Responsabilidad principal |
|---|---|---|
| `PlayerController` | `scripts/player/` | Movimiento lateral, física, salto, estados de animación e interacción. |
| `WorldManager` | `scripts/world/` | Estado del mundo, regiones, zonas desbloqueadas y clima/hora. |
| `SceneManager` | `scripts/world/` | Carga/transición segura de escenarios, puntos de entrada y fade. |
| `QuestManager` | `scripts/quests/` | Carga de misiones JSON, avance de objetivos, requisitos y recompensas. |
| `DialogueManager` | `scripts/dialogue/` | Árboles de diálogo, decisiones, consecuencias y subtítulos. |
| `InventoryManager` | `scripts/inventory/` | Objetos narrativos, documentos, fotos y fichas (bloquea extracción ilegal). |
| `CollectibleManager` | `scripts/inventory/` | Seguimiento de coleccionables y sellos del Pasaporte del Explorador. |
| `KnowledgeManager` | `scripts/knowledge/` | Consulta, filtrado y validación offline de la base documental. |
| `TourismManager` | `scripts/tourism/` | Fichas turísticas reales, diferenciación de categorías y estado de vigencia. |
| `MapManager` | `scripts/world/` | Coordinación entre Mapa Narrativo y Mapa Territorial (6 zonas discontinuas). |
| `SaveManager` | `scripts/persistence/` | Serialización/deserialización segura en `user://` con versión de esquema. |
| `AudioManager` | `scripts/audio/` | Música ambiental, efectos de montaña y buses independientes. |
| `AccessibilityManager` | `scripts/accessibility/` | Escalado de UI, alto contraste, subtítulos y remapeo de controles. |

## 4. Flujo de Datos (Offline-First)

```text
[data/*.json] ---> [KnowledgeManager / QuestManager / TourismManager]
                         |
                         +--> Validación de esquema y fuentes
                         |
                         +--> Interfaz (Biblioteca, Mapa, Pasaporte, Diálogos)
                         |
[user://save_*.json] <--> [SaveManager] (estado de partida, sin duplicar la base documental)
```

## 5. Modelo de Datos Canónico

### 5.1 Registro documental base (`knowledge_record`)
Campos obligatorios:
- `id` (string único, ej. `PCC-ZONA-D`)
- `name` (string)
- `description` (string)
- `category` (`pcc_overview` | `zone` | `department` | `municipality` | `destination` | `biodiversity` | `coffee_culture` | `heritage` | `narrative_fiction`)
- `location` (string o null)
- `department` (string o null)
- `municipality` (string o null)
- `coordinates` (objeto `{ "lat": number, "lon": number, "datum": "WGS84" }` o `null` si no están verificadas)
- `source_ids` (array de IDs en `sources_registry.json`)
- `institution` (string)
- `url` (string o null)
- `publication_date` (ISO-8601 o `null`)
- `reference_section` (string)
- `consulted_date` (ISO-8601)
- `verification_status` (`VERIFICADO` | `EN REVISIÓN` | `TESTIMONIO` | `FICCIÓN`)
- `notes` (string)

### 5.2 Ficha turística (`tourism_destination`)
Extiende el registro base con:
- `place_type`: `lugar_turistico` | `lugar_patrimonial` | `area_protegida` | `propiedad_privada` | `ruta_documentada` | `ruta_virtual_juego`
- `cultural_heritage`, `natural_heritage`, `documented_activities`
- `access_conditions`, `visit_recommendations`, `known_restrictions`
- `last_updated` (ISO-8601)

## 6. Seguridad y Calidad de Datos

- No se requieren cuentas de usuario ni APIs de pago.
- Las rutas de archivo del usuario se restringen a `user://`.
- Los datos marcados como `EN REVISIÓN` no se muestran como hechos educativos definitivos.
- Los elementos `FICCIÓN` llevan etiqueta visual diferenciada en la interfaz.
