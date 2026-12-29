# ADR-001: Selección de motor Godot Engine 4.x y base de conocimiento en JSON

- **Estado:** Aceptada
- **Fecha:** 2026-12-29

## Contexto

El proyecto **Los Secretos de la Montaña** requiere un motor 2D libre de regalías, multiplataforma, capaz de funcionar completamente offline y con una arquitectura que separe el código de juego de una base de conocimiento documental auditable y ampliable por investigadores sin modificar scripts.

## Decisión

1. Utilizar **Godot Engine 4.x** (versión estable vigente verificada al 2026-12-29: `4.8-stable`) con **GDScript** tipado.
2. Almacenar toda la información documental, territorial, turística y de misiones en archivos **JSON UTF-8** bajo `data/`, independientes de los scripts.
3. Validar la integridad documental con scripts automatizados en `tests/data_validation/`.

## Consecuencias

- **Positivas:** Cero costos de licencia, fácil versionado en Git, los investigadores pueden editar fichas JSON sin recompilar lógica, y el juego opera offline de forma nativa.
- **Negativas / Riesgos:** Godot Engine aún no está instalado en el equipo local; se requiere su instalación antes de iniciar pruebas de ejecución y escenas en Fase 2.
