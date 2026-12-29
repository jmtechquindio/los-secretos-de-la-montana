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


func _ready() -> void:
	dialogue_panel.visible = false
	overlay_panel.visible = false
	WorldManager.set_region(region_display_name)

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

	_flash_status("%s  |  A/D mover · Espacio saltar · E interactuar · J diario · M mapa PCC · F5/F9 guardar" % region_display_name)


func _unhandled_input(event: InputEvent) -> void:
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
