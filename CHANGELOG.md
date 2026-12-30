# CHANGELOG

Todos los cambios relevantes de **Los Secretos de la Montaña** se documentan en este archivo siguiendo [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [1.1.0] - 2026-12-29 — Héroe Arriero, fauna del Eje Cafetero y diseño clásico de tuberías

### Agregado
- 4 nuevos sprites PNG transparentes en `assets/characters/`:
  - `arriero.png` — héroe principal con sombrero aguadeño, ruana roja, carriel y botas.
  - `armadillo.png` — armadillo andino patrullando el suelo.
  - `cusumbo.png` — cusumbo / coatí andino rápido.
  - `rana_andina.png` — rana andina saltarina.
- **Tuberías de guadua** estilo clásico y **escalera de cajas** antes de la bandera tricolor en los 3 niveles (`scripts/world/platformer_level.gd`).

## [1.0.0] - 2026-12-29 — Rediseño arcade estilo Super Mario Bros en el Eje Cafetero

### Cambiado
- **Rediseño jugable completo** (`scripts/world/platformer_level.gd` + `scripts/player/player_controller.gd`):
  - Físicas de plataformas ágiles: salto variable (`Espacio`/`W`/`↑`), *coyote time*, *jump buffer*, correr (`Shift`), *squash & stretch* e invulnerabilidad al recibir daño.
  - **3 niveles progresivos del Eje Cafetero** con abismos saltables y plataformas de guadua:
    - `NIVEL 1-1`: Finca Cafetera (`main.tscn`).
    - `NIVEL 1-2`: Pueblo Cafetero — Salento (`quindio_pueblo.tscn`).
    - `NIVEL 1-3`: Bosque de Niebla — Valle de Cocora (`quindio_bosque.tscn`).
  - **Granos de café** recolectables (+100 pts), **bloques `[?]` de Saber Cafetero** que se golpean desde abajo (+150 pts + datos verificados del PCC), **escarabajos broca** que se pisan desde arriba (+200 pts + rebote) y **bandera de meta tricolor**.
  - HUD arcade limpio y grande (`PUNTOS`, `GRANOS`, `VIDAS ♥♥♥`, `Musica ON/OFF`, `Reiniciar [R]`) y avisos flotantes legibles (`20 px`).
- **6 efectos de sonido arcade originales** en `assets/audio/` (`sfx_jump`, `sfx_coin`, `sfx_stomp`, `sfx_block`, `sfx_hurt`, `sfx_win`) integrados en `AudioManager`.

## [0.9.0] - 2026-12-29 — Música regional andina original (pasillo 3/4)

### Agregado
- `assets/audio/musica_montana_cafetera.wav` (26.7s loop continuo, síntesis Karplus-Strong de guitarra/tiple + flauta andina suave + brisa de montaña).
- Reproducción continua entre escenas desde `AudioManager` (`scripts/audio/audio_manager.gd`) con inicio seguro en navegador.
- Botón `♪ ON/OFF` en la Guía de Campo y atajo `[N]` para activar o silenciar la música.

## [0.8.0] - 2026-12-29 — Asistente Guía de Campo en tiempo real

### Agregado
- Panel dinámico **Guía de Campo** (`scripts/world/main.gd`) en todas las escenas jugables:
  - Detecta el objetivo pendiente de la misión en la zona actual y muestra dirección exacta (`←` / `→` / `▶ Pulsa [E]`).
  - Cuando termina una zona, indica el portal hacia el siguiente escenario.
  - Incluye botón **`? Ayuda [H]`** con controles, recorrido sugerido y pautas de turismo responsable.
- Contorno y contraste mejorados en `StatusLabel` y `PromptLabel` para mayor legibilidad sobre los fondos ilustrados.

## [0.7.0] - 2026-12-29 — Sprites ilustrados de personajes

### Agregado
- 4 sprites PNG transparentes en estilo acuarela/gouache (`assets/characters/`): `explorador.png`, `dona_elena.png`, `don_mateo.png` y `camila.png`.
- Integrados mediante `Sprite2D` en `player.tscn`, `main.tscn`, `quindio_pueblo.tscn` y `quindio_bosque.tscn`, reemplazando los bloques de color.
- Orientación automática horizontal (`flip_h`) del *Explorador* en `player_controller.gd`.

## [0.6.0] - 2026-12-29 — Arte 2D ilustrado + Expansión municipal (Caldas, Risaralda, Valle)

### Agregado
- 3 ilustraciones 2D digitales en estilo acuarela/gouache integradas en `assets/backgrounds/`:
  - `finca_quindio_bg.jpg` (menú principal y finca cafetera de montaña).
  - `salento_pueblo_bg.jpg` (pueblo cafetero inspirado en Salento).
  - `cocora_bosque_bg.jpg` (bosque de niebla y palma de cera inspirado en Valle de Cocora).
- `data/municipalities/pcc_caldas_risaralda_valle.json`: 10 municipios verificados de Caldas, Risaralda y Valle del Cauca cubriendo las zonas A, B, C, E y F del PCC (UNESCO ID 1121), cargados automáticamente en `KnowledgeManager`.

## [0.5.0] - 2026-12-29 — Menú principal, Mapa Territorial y Fuentes

### Agregado
- `scenes/main/main_menu.tscn` y `scripts/world/main_menu.gd` como nueva pantalla de inicio (`run/main_scene` en `project.godot`).
- Opciones de Nueva Aventura, Continuar Partida (detecta `user://save_01.json`), Mapa Territorial del PCC (UNESCO ID 1121), Créditos y Fuentes Documentales, y Salir.

## [0.4.0] - 2026-12-29 — Fase 3: Primera experiencia conectada en Quindío (Zona D)

### Agregado
- 3 escenas 2D conectadas mediante portales (`[E]`):
  - `scenes/main/main.tscn`: Finca Cafetera de Montaña (Doña Elena, placa PCC, registro de guadual).
  - `scenes/regions/quindio_pueblo.tscn`: Pueblo Cafetero inspirado en Salento (Don Mateo, punto turístico de Salento, registro de balcón en bahareque y guadua).
  - `scenes/regions/quindio_bosque.tscn`: Bosque de Niebla y Palma de Cera inspirado en Valle de Cocora (Camila, cartel Ley 61 de 1985, registros de palma de cera y loro orejiamarillo).
- 3 misiones (`MSN-PROTO-001`, `MSN-QUI-002`, `MSN-QUI-003`) y 3 diálogos ramificados (`NPC-ELENA`, `NPC-MATEO`, `NPC-CAMILA`).
- Soporte de tipo `portal` en `Interactable` y controlador reutilizable en `main.gd` con lectura dinámica de fichas desde `KnowledgeManager`.

## [0.3.0] - 2026-12-29 — Godot 4.8 instalado + Datos verificados Fase 3 (Quindío)

### Agregado
- Instalación local verificada de **Godot Engine 4.8-stable** (`4.8.stable.official.6b1d9928d`) vía `winget`.
- Fichas verificadas de biodiversidad (`data/biodiversity/quindio_species.json`): palma de cera (*Ceroxylon quindiuense*), loro orejiamarillo (*Ognorhynchus icterotis*) y perico paramuno (*Leptopsittaca branickii*).
- Fichas turísticas de referencia (`data/destinations/quindio_destinations.json`): Salento y Valle de Cocora, y Filandia (tarifas y horarios marcados `EN REVISIÓN`).
- Nuevas fuentes en `data/sources/sources_registry.json`: Ley 61 de 1985 (`SRC-LEY-61-1985`) e Instituto Humboldt (`SRC-HUMBOLDT-PALMA`).
- Carga automática de especies y destinos en `KnowledgeManager` (`TourismManager.register_destination`).
- `.gitignore` para excluir `.godot/` y caché de Python.

### Verificado
- `godot --headless --path . --import` y `--quit`: **0 errores, 0 advertencias**.
- `python tests/data_validation/validate_data.py`: **APROBADO (0 errores)**.

## [0.2.0] - 2026-12-29 — Fase 2: Prototipo Jugable (Base Godot 4.x)

### Agregado
- `project.godot` configurado para Godot 4.8 con Autoloads desacoplados y mapa de controles en español/estándar (`A/D`, `Espacio`, `Shift`, `E`, `J`, `M`, `F5/F9`).
- Módulos GDScript tipados en `scripts/`: `KnowledgeManager`, `InventoryManager`, `CollectibleManager`, `QuestManager`, `DialogueManager`, `TourismManager`, `WorldManager`, `SceneManager`, `MapManager`, `SaveManager`, `AudioManager`, `AccessibilityManager`.
- Controlador lateral `PlayerController` (`scripts/player/player_controller.gd`), nodos `Interactable` (`scripts/world/interactable.gd`) y orquestador `main.gd`.
- Escenas `scenes/player/player.tscn` y `scenes/main/main.tscn` con fondo parallax de montaña cafetera, colisiones, NPC Doña Elena, placa informativa del PCC, registro fotográfico del guadual (sin extracción) y HUD/overlays.
- Nuevos datos JSON: `data/departments/departments.json`, `data/municipalities/quindio_zona_d.json`, `data/missions/prototype_missions.json`, `data/heritage/prototype_dialogues.json`.
- Ampliación de `tests/data_validation/validate_data.py` para auditar todos los JSON y las referencias `res://` de `project.godot` y `.tscn`.

### Pendiente
- Instalar Godot Engine 4.8-stable para abrir, ejecutar y probar `main.tscn` en tiempo de ejecución.

## [0.1.0] - 2026-12-29 — Fase 0: Auditoría y Planificación

### Agregado
- Estructura completa de directorios para proyecto Godot Engine 4.x (`scenes/`, `scripts/`, `data/`, `assets/`, `tests/`, `documentation/`).
- Inicialización de repositorio Git local.
- `documentation/GDD/GDD_v0.1.md`: Documento de diseño inicial del juego.
- `documentation/architecture/ARQUITECTURA_TECNICA.md`: Arquitectura modular, desacoplada y offline-first.
- `documentation/architecture/ADR-001-motor-y-datos.md`: Decisión de motor (Godot 4.x) y almacenamiento JSON separado del código.
- `documentation/research/FUNDAMENTACION_PCC.md`: Síntesis territorial verificada de las 6 zonas UNESCO del PCC y distinción explícita frente a la Ley 2245 de 2022 (Huila).
- `documentation/sources/REGISTRO_FUENTES.md`: Registro de fuentes institucionales consultadas con fecha de consulta y estado de verificación.
- `documentation/QA/PLAN_QA.md`: Plan de aseguramiento de calidad, criterios de aceptación y estrategia de validación de datos.
- `data/sources/sources_registry.json`, `data/pcc/zones.json`, `data/pcc/overview.json`: Primeros registros JSON estructurados y trazables.
- `tests/data_validation/validate_data.py`: Script de validación documental ejecutable sin Godot (verifica fuentes, estados de verificación, duplicados y distinción UNESCO vs. Ley 2245).

### Pendiente
- Instalación local de **Godot Engine 4.8-stable** (o versión 4.x estable compatible) y plantillas de exportación.
- Validación detallada del listado completo de los 47 + 4 municipios y coordenadas verificadas antes de iniciar la Fase 3 (primera experiencia en Quindío).
- Creación de `project.godot` y prototipo jugable (Fase 2).
