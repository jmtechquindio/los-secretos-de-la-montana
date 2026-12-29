# Plan de Aseguramiento de Calidad (QA)

## 1. Estrategia por Niveles

1. **Validación documental automatizada (`tests/data_validation/`):** Script Python ejecutable sin motor gráfico para auditar integridad de JSON, fuentes existentes, estados de verificación válidos, IDs únicos y ausencia de confusión entre UNESCO y Ley 2245.
2. **Pruebas unitarias (`tests/unit/`):** Pruebas en GDScript sobre `SaveManager`, `QuestManager`, `InventoryManager` y `KnowledgeManager` (se activan en Fase 2 tras instalar Godot).
3. **Pruebas de integración (`tests/integration/`):** Carga de escenas, persistencia offline, lectura de fichas turísticas y sincronización con Pasaporte del Explorador.
4. **Pruebas de gameplay (`tests/gameplay/`):** Recorrido manual y automatizable de movimiento, colisiones, diálogos, misiones y accesibilidad.

## 2. Criterios de Aceptación del Primer Prototipo (Fase 2)

- [ ] `project.godot` abre sin errores críticos en Godot Engine 4.x estable.
- [ ] El personaje *Explorador* camina, corre, salta y colisiona correctamente con suelo y límites.
- [ ] La cámara sigue suavemente al personaje dentro de los límites del escenario.
- [ ] Existen al menos 2 objetos examinables y 1 NPC con diálogo funcional y subtítulos legibles.
- [ ] 1 coleccionable ético se registra en el inventario sin permitir extracción de especies protegidas.
- [ ] Los datos mostrados se leen desde `data/*.json` y muestran su etiqueta de verificación (`VERIFICADO` / `FICCIÓN`).
- [ ] El guardado (`user://save_01.json`) persiste y se recupera al reiniciar la escena/aplicación sin conexión a Internet.
- [ ] La consola no presenta errores críticos en tiempo de ejecución.

## 3. Regla de Reporte

Ninguna funcionalidad se declarará terminada sin evidencia verificable de su ejecución (comando, salida de prueba o captura). Si una herramienta no está instalada (como Godot en Fase 0), se registrará explícitamente como limitación pendiente.
