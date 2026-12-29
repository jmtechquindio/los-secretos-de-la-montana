# Documento de Diseño de Juego (GDD) — v0.1

## 1. Ficha General

- **Título oficial:** Los Secretos de la Montaña
- **Lema:** *DESCUBRE LA MONTAÑA. COMPRENDE SU HISTORIA. VIVE EL TERRITORIO.*
- **Género:** Aventura narrativa 2D lateral con exploración, patrimonio cultural y turismo regenerativo.
- **Idioma principal:** Español colombiano.
- **Público objetivo:** Jugadores curiosos por la exploración narrativa, familias, viajeros culturales y amantes de la naturaleza (no se asume interés previo en educación patrimonial).
- **Motor:** Godot Engine 4.x (`4.8-stable` verificada como estable vigente al 2026-12-29).
- **Estilo visual:** Ilustración digital 2D dibujada a mano con capas de profundidad parallax, neblina dinámica, lluvia y luz de montaña. Sin pixel art como estilo principal ni uso indiscriminado de fotografías como fondos.

## 2. Pilares de Diseño

1. **Descubrimiento orgánico, nunca cuestionarios:** El aprendizaje emerge de las acciones, los diálogos, los objetos examinables y las decisiones con consecuencias.
2. **Rigor territorial sin mezclar ficción y realidad:** Los elementos narrativos (mapa antiguo, misterios) están claramente etiquetados como `FICCIÓN`; el patrimonio, las zonas, la geografía y las recomendaciones turísticas se respaldan en fuentes verificadas (`VERIFICADO`).
3. **Respeto patrimonial y ambiental:** Ningún misterio justifica ingresar a zonas restringidas, alterar sitios históricos ni extraer especies o recursos naturales protegidos.
4. **Turismo regenerativo integral:** Las decisiones contemplan relaciones sociales, cultura local, consumo responsable, agua, residuos y conservación de ecosistemas — no se reducen a minijuegos de recoger basura.
5. **Offline-first:** La experiencia central (exploración, misiones, inventario, base documental descargada, mapas locales y guardado) funciona sin conexión a Internet.

## 3. Protagonista y Narrativa

- **Protagonista:** *Explorador* (identidad visual original).
- **Premisa (`FICCIÓN`):** Comienza en una finca cafetera de montaña donde encuentra un antiguo mapa. Este recurso narrativo lo guía por pueblos, fincas, bosques andinos y caminos rurales para descubrir el conocimiento que conserva el territorio.
- **Tono:** Aventura, curiosidad, respeto por la naturaleza y valoración de las comunidades. Diálogos naturales, sin estereotipos campesinos ni caricaturas.

## 4. Mecánicas Principales

### 4.1 Exploración 2D Lateral
- Movimiento: esperar, caminar, correr, saltar, interactuar, examinar objetos, consultar mapa, registrar elementos (sin extraer especies protegidas) y animación de descubrimiento.
- Escenarios conectados con senderos, puntos de interés, zonas ocultas y rutas desbloqueables.

### 4.2 Interacción y Narrativa
- Conversaciones con NPCs con motivaciones y saberes diferenciados.
- Objetos examinables, documentos históricos, señales ambientales y decisiones que modifican la confianza comunitaria o el acceso a relatos.

### 4.3 Misiones
Cada misión se define en JSON con: `id`, `title`, `description`, `context`, `objectives`, `characters`, `location`, `requirements`, `consequences`, `rewards`, `sources` y `verification_status`.

### 4.4 Inventario
Almacena únicamente elementos coherentes con la ética de conservación: objetos narrativos, documentos, fotografías, fichas de especies, coleccionables y elementos culturales.

### 4.5 Pasaporte del Explorador
Sistema de progresión con cinco categorías de sellos y descubrimientos:
1. Cultura cafetera.
2. Patrimonio cultural.
3. Biodiversidad.
4. Geografía y montaña.
5. Turismo responsable.

## 5. Mapas Diferenciados

- **Mapa Narrativo:** Ilustración artística del mundo de aventura con caminos y lugares desbloqueables.
- **Mapa Territorial:** Basado exclusivamente en cartografía oficial y datos verificables del PCC, mostrando sus **seis zonas discontinuas** en Caldas, Quindío, Risaralda y Valle del Cauca (sin inventar límites ni coordenadas).

## 6. Propuesta del Primer Prototipo (Fase 2)

Antes de construir la región completa de Quindío (Fase 3), la Fase 2 validará un **vertical slice técnico mínimo** con:
- 1 escenario de prueba lateral con parallax (finca cafetera estilizada con arte vectorial/placeholder coherente).
- Personaje *Explorador* con movimiento, salto, cámara suavizada y colisiones.
- 2 objetos examinables y 1 NPC con diálogo ramificado básico.
- 1 coleccionable ético (ficha de registro).
- Lectura real desde `data/pcc/overview.json` y `data/sources/sources_registry.json`.
- Guardado y carga local en `user://save_01.json` (offline).

## 7. Objetivo de Primera Experiencia Jugable (Fase 3 — Quindío)

*Nota: cifras de producción, no datos históricos.*
- Municipio inicial a seleccionar tras validar documentación turística y patrimonial específica de la **Zona D** (Quindío).
- 1 escenario de pueblo, 1 finca cafetera y 1 escenario natural.
- 3 personajes con motivaciones diferenciadas.
- 3 misiones (principal + secundarias).
- 10 coleccionables éticos.
- 15 fichas de conocimiento verificadas.
