# Los Secretos de la Montaña

> **DESCUBRE LA MONTAÑA. COMPRENDE SU HISTORIA. VIVE EL TERRITORIO.**

Videojuego de aventura narrativa 2D, exploración, patrimonio cultural cafetero, biodiversidad y turismo regenerativo inspirado en el **Paisaje Cultural Cafetero de Colombia (PCC)** — bien inscrito en la Lista de Patrimonio Mundial de la UNESCO (ID 1121).

## Estado actual

**Fase 0 — Auditoría, investigación territorial y planificación.**

- Estructura modular creada para **Godot Engine 4.x** (versión estable vigente verificada: `4.8-stable`; binario local pendiente de instalación en el equipo de desarrollo).
- Documentación fundacional en `documentation/`.
- Datos base verificables y esquemas en `data/`.
- Aún no se ha implementado el ejecutable jugable (programado para **Fase 2**).

## Estructura del repositorio

- `scenes/` — Escenas de Godot (`main`, `player`, `regions`, `environments`, `characters`, `missions`, `interface`).
- `scripts/` — Módulos GDScript desacoplados (`player`, `world`, `quests`, `dialogue`, `inventory`, `knowledge`, `tourism`, `persistence`, `audio`, `accessibility`).
- `data/` — Base de conocimiento JSON independiente del código (`pcc`, `departments`, `municipalities`, `destinations`, `biodiversity`, `coffee_culture`, `heritage`, `missions`, `sources`).
- `assets/` — Arte digital 2D, animaciones, interfaz y audio.
- `tests/` — Pruebas unitarias, integración, gameplay y validación documental.
- `documentation/` — GDD, arquitectura, ADR, investigación, fuentes y plan de QA.

## Referencias clave

- [GDD v0.1](documentation/GDD/GDD_v0.1.md)
- [Arquitectura técnica](documentation/architecture/ARQUITECTURA_TECNICA.md)
- [ADR-001: Motor y modelo de datos](documentation/architecture/ADR-001-motor-y-datos.md)
- [Fundamentación territorial del PCC](documentation/research/FUNDAMENTACION_PCC.md)
- [Registro de fuentes](documentation/sources/REGISTRO_FUENTES.md)
- [Plan de QA](documentation/QA/PLAN_QA.md)
- [Registro de cambios](CHANGELOG.md)
