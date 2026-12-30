extends Node2D
## Controlador reutilizable para los escenarios 2D conectados de la Fase 3.

@export var region_display_name: String = "Finca Cafetera de Montaña — Zona D"

@onready var player: PlayerController = $Player
@onready var prompt_label: Label = $HUD/PromptLabel
@onready var status_label: Label = $HUD/StatusLabel
@onready var dialogue_panel: PanelContainer = $HUD/DialoguePanel
@onready var speaker_label: Label = $HUD/DialoguePanel/VBox/SpeakerLabel
@onready var dialogue_text: Label = $HUD/DialoguePanel/VBox/DialogueText
@onready var choices_box: VBoxContainer = $HUD/DialoguePanel/VBox/ChoicesBox
@onready var overlay_panel: PanelContainer = $HUD/OverlayPanel
@onready var overlay_title: Label = $HUD/OverlayPanel/VBox/OverlayTitle
@onready var overlay_body: RichTextLabel = $HUD/OverlayPanel/VBox/OverlayBody
@onready var close_overlay_btn: Button = $HUD/OverlayPanel/VBox/CloseBtn
@onready var interactables_root: Node = $Interactables
@onready var hud_layer: CanvasLayer = $HUD

var guide_panel: PanelContainer
var guide_title_label: Label
var guide_text_label: Label
var guide_hint_btn: Button
var music_btn: Button
var guide_visible: bool = true
var _guide_timer: float = 0.0


func _ready() -> void:
	dialogue_panel.visible = false
	overlay_panel.visible = false
	WorldManager.set_region(region_display_name)
	_build_field_guide()

	player.nearby_interactable_changed.connect(_on_prompt_changed)
	for child in interactables_root.get_children():
		if child is Interactable:
			child.triggered.connect(_on_interactable_triggered)

	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_line_changed.connect(_on_dialogue_line_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)

	QuestManager.quest_updated.connect(_on_quest_updated)
	QuestManager.quest_completed.connect(_on_quest_completed)
	SaveManager.game_saved.connect(func(_p: String) -> void: _flash_status("Partida guardada offline (user://save_01.json)."))
	SaveManager.game_loaded.connect(func(_p: String) -> void: _flash_status("Partida cargada desde almacenamiento local."))
	SaveManager.save_error.connect(func(msg: String) -> void: _flash_status("Aviso: %s" % msg))

	close_overlay_btn.pressed.connect(func() -> void:
		overlay_panel.visible = false
		player.movement_locked = false
	)

	_update_field_guide()
	_flash_status("%s  |  A/D mover · Espacio saltar · E interactuar · H guía · J diario · M mapa PCC · F5/F9 guardar" % region_display_name)


func _process(delta: float) -> void:
	_guide_timer += delta
	if _guide_timer >= 0.15:
		_guide_timer = 0.0
		_update_field_guide()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		AudioManager.ensure_music_playing()
		if event.keycode == KEY_H:
			if not DialogueManager.is_active:
				_show_overlay("Guía de Campo — Cómo jugar", _build_help_text())
			return
		elif event.keycode == KEY_N:
			_toggle_music_ui()
			return
	if event.is_action_pressed("toggle_journal") and not DialogueManager.is_active:
		_show_overlay("Pasaporte del Explorador y Misiones", _build_journal_text())
	elif event.is_action_pressed("toggle_map") and not DialogueManager.is_active:
		_show_overlay("Mapa Territorial (PCC — UNESCO ID 1121)", MapManager.format_territorial_overview())
	elif event.is_action_pressed("quick_save"):
		SaveManager.save_game(player.global_position)
	elif event.is_action_pressed("quick_load"):
		var data: Dictionary = SaveManager.load_game()
		if not data.is_empty():
			var pos: Dictionary = data.get("player_position", {})
			player.global_position = Vector2(float(pos.get("x", player.global_position.x)), float(pos.get("y", player.global_position.y)))


func _on_prompt_changed(text: String) -> void:
	prompt_label.text = text


func _on_interactable_triggered(id: String, kind: String, node: Interactable) -> void:
	if kind == "npc":
		DialogueManager.start_dialogue(id)
	elif kind == "examine":
		_show_examine_overlay(node)
	elif kind == "collect_record":
		_show_overlay("Registro Fotográfico (Sin extracción)", "%s\n\n%s\n\nNo extrajiste material vegetal ni alteraste el ecosistema." % [node.display_name, node.examine_text])


func _show_examine_overlay(node: Interactable) -> void:
	var rec: Dictionary = {}
	if node.knowledge_record_id != "":
		rec = KnowledgeManager.get_record(node.knowledge_record_id)
	if rec.is_empty():
		_show_overlay(node.display_name, node.examine_text)
		return

	var status: String = str(rec.get("verification_status", "VERIFICADO"))
	var lines: Array[String] = [
		"[Estado documental: %s]" % status,
		"",
		str(rec.get("description", node.examine_text))
	]
	if rec.has("metrics"):
		var m: Dictionary = rec["metrics"]
		lines.append("")
		lines.append("Área principal: %s ha (%s municipios, %s veredas)." % [str(m.get("main_area_ha", "")), str(m.get("main_municipalities_count", "")), str(m.get("main_veredas_count", ""))])
		lines.append("Área de amortiguamiento: %s ha (%s municipios adicionales, %s veredas)." % [str(m.get("buffer_area_ha", "")), str(m.get("buffer_only_municipalities_count", "")), str(m.get("buffer_veredas_count", ""))])
		lines.append("Nota legal: El Huila integra la declaratoria nacional de la Ley 2245 de 2022, no la inscripción original UNESCO.")
	if rec.has("cultural_heritage"):
		lines.append("")
		lines.append("Patrimonio cultural: %s" % str(rec.get("cultural_heritage", "")))
	if rec.has("natural_heritage"):
		lines.append("Patrimonio natural: %s" % str(rec.get("natural_heritage", "")))
	if rec.has("access_conditions"):
		lines.append("")
		lines.append("Acceso: %s" % str(rec.get("access_conditions", "")))
	if rec.has("known_restrictions"):
		lines.append("Restricciones: %s" % str(rec.get("known_restrictions", "")))
	if rec.has("conservation_rule"):
		lines.append("")
		lines.append("Regla de conservación: %s" % str(rec.get("conservation_rule", "")))

	_show_overlay(str(rec.get("name", node.display_name)), "\n".join(lines))


func _on_dialogue_started(speaker: String, verification_status: String) -> void:
	player.movement_locked = true
	dialogue_panel.visible = true
	speaker_label.text = "%s  [%s]" % [speaker, verification_status]


func _on_dialogue_line_changed(text: String, choices: Array) -> void:
	dialogue_text.text = text
	for child in choices_box.get_children():
		child.queue_free()
	for i in choices.size():
		var btn: Button = Button.new()
		btn.text = str(choices[i].get("label", "Continuar"))
		var idx: int = i
		btn.pressed.connect(func() -> void: DialogueManager.choose_option(idx))
		choices_box.add_child(btn)


func _on_dialogue_ended(_npc_id: String) -> void:
	dialogue_panel.visible = false
	player.movement_locked = false


func _on_quest_updated(_quest_id: String, _obj_id: String) -> void:
	_flash_status("Objetivo de misión actualizado. Pulsa [J] para ver tu progreso.")


func _on_quest_completed(_quest_id: String) -> void:
	_flash_status("¡Misión completada! Obtuviste un nuevo sello en el Pasaporte del Explorador.")


func _show_overlay(title: String, body: String) -> void:
	overlay_title.text = title
	overlay_body.text = body
	overlay_panel.visible = true
	player.movement_locked = true


func _build_journal_text() -> String:
	var stamps: Array[String] = []
	for cat in CollectibleManager.PASSPORT_CATEGORIES:
		var mark: String = "✓" if CollectibleManager.has_stamp(cat) else "○"
		stamps.append("%s %s" % [mark, cat.replace("_", " ").capitalize()])
	return "=== MISIONES ===\n%s\n\n=== PASAPORTE DEL EXPLORADOR ===\n%s\n\n=== INVENTARIO (%d registros éticos) ===" % [
		QuestManager.get_active_summary(),
		"\n".join(stamps),
		InventoryManager.get_all_items().size()
	]


func _flash_status(msg: String) -> void:
	status_label.text = msg


func _build_field_guide() -> void:
	# Usar un Control raíz a pantalla completa dentro del CanvasLayer para que las anclas funcionen en Web y escritorio
	var guide_root: Control = Control.new()
	guide_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	guide_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(guide_root)

	guide_panel = PanelContainer.new()
	guide_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	guide_panel.offset_left = -490.0
	guide_panel.offset_right = -18.0
	guide_panel.offset_top = 54.0
	guide_panel.offset_bottom = 224.0
	guide_panel.custom_minimum_size = Vector2(472, 150)

	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.20, 0.14, 0.95)
	style.border_color = Color(0.92, 0.78, 0.40, 1.0)
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	guide_panel.add_theme_stylebox_override("panel", style)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	guide_title_label = Label.new()
	guide_title_label.text = "GUIA DE CAMPO"
	guide_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_title_label.add_theme_font_size_override("font_size", 20)
	guide_title_label.add_theme_color_override("font_color", Color(0.98, 0.86, 0.48, 1.0))

	guide_hint_btn = Button.new()
	guide_hint_btn.text = "? Ayuda [H]"
	guide_hint_btn.focus_mode = Control.FOCUS_NONE
	guide_hint_btn.add_theme_font_size_override("font_size", 16)
	guide_hint_btn.pressed.connect(func() -> void:
		if not DialogueManager.is_active:
			_show_overlay("Guía de Campo — Cómo jugar", _build_help_text())
	)

	music_btn = Button.new()
	music_btn.text = "Musica ON" if AudioManager.music_enabled else "Musica OFF"
	music_btn.focus_mode = Control.FOCUS_NONE
	music_btn.add_theme_font_size_override("font_size", 16)
	music_btn.pressed.connect(_toggle_music_ui)

	header.add_child(guide_title_label)
	header.add_child(music_btn)
	header.add_child(guide_hint_btn)

	guide_text_label = Label.new()
	guide_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide_text_label.add_theme_font_size_override("font_size", 19)
	guide_text_label.add_theme_color_override("font_color", Color(0.99, 1.0, 0.97, 1.0))
	guide_text_label.text = "Cargando recomendacion..."

	vbox.add_child(header)
	vbox.add_child(guide_text_label)
	guide_panel.add_child(vbox)
	guide_root.add_child(guide_panel)

	# Mejora de legibilidad y tamaño en HUD, diálogos y ventana de ayuda
	status_label.add_theme_font_size_override("font_size", 18)
	status_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	status_label.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.08, 0.92))
	status_label.add_theme_constant_override("outline_size", 5)

	prompt_label.add_theme_font_size_override("font_size", 22)
	prompt_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.62, 1.0))
	prompt_label.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.08, 0.95))
	prompt_label.add_theme_constant_override("outline_size", 6)

	speaker_label.add_theme_font_size_override("font_size", 21)
	dialogue_text.add_theme_font_size_override("font_size", 19)

	overlay_title.add_theme_font_size_override("font_size", 24)
	overlay_body.add_theme_font_size_override("normal_font_size", 19)
	overlay_body.add_theme_font_size_override("bold_font_size", 19)
	close_overlay_btn.add_theme_font_size_override("font_size", 18)

	var overlay_style: StyleBoxFlat = StyleBoxFlat.new()
	overlay_style.bg_color = Color(0.07, 0.14, 0.11, 0.96)
	overlay_style.border_color = Color(0.92, 0.78, 0.40, 1.0)
	overlay_style.set_border_width_all(3)
	overlay_style.set_corner_radius_all(10)
	overlay_style.content_margin_left = 20
	overlay_style.content_margin_right = 20
	overlay_style.content_margin_top = 16
	overlay_style.content_margin_bottom = 16
	overlay_panel.add_theme_stylebox_override("panel", overlay_style)
	overlay_panel.offset_left = 110.0
	overlay_panel.offset_top = 60.0
	overlay_panel.offset_right = 1170.0
	overlay_panel.offset_bottom = 660.0
	overlay_body.custom_minimum_size = Vector2(0, 460)


func _update_field_guide() -> void:
	if guide_text_label == null:
		return

	# 1. Buscar objetivo pendiente cuyo target esté presente en esta escena
	for quest_id in QuestManager.quests.keys():
		if QuestManager.completed_quests.has(quest_id):
			continue
		var quest: Dictionary = QuestManager.quests[quest_id]
		var done_list: Array = QuestManager.completed_objectives.get(quest_id, [])
		for obj in quest.get("objectives", []):
			var oid: String = str(obj.get("id", ""))
			if done_list.has(oid):
				continue
			var target_id: String = str(obj.get("target_id", ""))
			var node: Interactable = _find_interactable(target_id)
			if node != null:
				guide_text_label.text = "%s\n%s" % [
					str(obj.get("description", "")),
					_format_direction_hint(node)
				]
				return

	# 2. Si no hay objetivos pendientes aquí, sugerir el siguiente escenario con el portal de la derecha
	var next_portal: Interactable = _find_forward_portal()
	if next_portal != null:
		guide_text_label.text = "¡Completaste lo de esta zona!\n%s" % _format_direction_hint(next_portal)
		return

	# 3. Todo completado en la aventura inicial
	var any_pending: bool = QuestManager.completed_quests.size() < QuestManager.quests.size()
	if any_pending:
		var back_portal: Interactable = _find_any_portal()
		if back_portal != null:
			guide_text_label.text = "Aún hay misiones por completar en otra zona.\n%s" % _format_direction_hint(back_portal)
			return

	guide_text_label.text = "¡Excelente recorrido! Completaste las 3 misiones de Quindío.\nRevisa tu Pasaporte [J] o el Mapa PCC [M]."


func _find_interactable(target_id: String) -> Interactable:
	for child in interactables_root.get_children():
		if child is Interactable and child.interactable_id == target_id:
			return child
	return null


func _find_forward_portal() -> Interactable:
	var best: Interactable = null
	for child in interactables_root.get_children():
		if child is Interactable and child.interaction_type == "portal":
			if child.global_position.x > 1000.0:
				best = child
	return best


func _find_any_portal() -> Interactable:
	for child in interactables_root.get_children():
		if child is Interactable and child.interaction_type == "portal":
			return child
	return null


func _format_direction_hint(node: Interactable) -> String:
	var dx: float = node.global_position.x - player.global_position.x
	if absf(dx) <= 75.0:
		return "▶ ¡Estás aquí! Pulsa [E] (%s)." % node.action_verb
	if dx > 0.0:
		return "→ Camina a la derecha hacia %s." % node.display_name
	return "← Camina a la izquierda hacia %s." % node.display_name


func _toggle_music_ui() -> void:
	var enabled: bool = AudioManager.toggle_music()
	if music_btn != null:
		music_btn.text = "Musica ON" if enabled else "Musica OFF"
	_flash_status("Música regional: %s (pulsa [N] para alternar)" % ("activada" if enabled else "silenciada"))


func _build_help_text() -> String:
	return (
		"¡Bienvenido, Explorador! Tu Guía de Campo siempre te indica el siguiente paso y en qué dirección caminar.\n\n"
		+ "=== CONTROLES ===\n"
		+ "• A / D (o flechas ← →): caminar.\n"
		+ "• Shift + A/D: correr.\n"
		+ "• Espacio: saltar.\n"
		+ "• E: conversar, leer señales, registrar fotografías o viajar por portales.\n"
		+ "• H: abrir esta ayuda.\n"
		+ "• N: activar o silenciar la música andina.\n"
		+ "• J: ver tus misiones y sellos del Pasaporte del Explorador.\n"
		+ "• M: consultar el Mapa Territorial del PCC (UNESCO ID 1121).\n"
		+ "• F5 / F9: guardar y cargar tu partida localmente.\n\n"
		+ "=== RECORRIDO SUGERIDO (QUINDÍO — ZONA D) ===\n"
		+ "1. Finca Cafetera → conversa con Doña Elena, lee la placa del PCC y fotografía el guadual.\n"
		+ "2. Pueblo Cafetero (Salento) → conversa con Don Mateo, consulta la ficha turística y fotografía el balcón.\n"
		+ "3. Bosque de Niebla (Valle de Cocora) → conversa con Camila, lee la Ley 61 de 1985 y registra la palma de cera y el loro orejiamarillo.\n\n"
		+ "Recuerda: nunca extraigas plantas ni molestes a la fauna. Aquí aprendemos observando con respeto."
	)
