extends Node2D
## Orquestador del prototipo jugable (Fase 2): Finca Cafetera de Montaña.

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

@onready var npc_elena: Interactable = $Interactables/NPCElena
@onready var placa_pcc: Interactable = $Interactables/PlacaPCC
@onready var ficha_guadual: Interactable = $Interactables/FichaGuadual


func _ready() -> void:
	dialogue_panel.visible = false
	overlay_panel.visible = false

	player.nearby_interactable_changed.connect(_on_prompt_changed)
	npc_elena.triggered.connect(_on_interactable_triggered)
	placa_pcc.triggered.connect(_on_interactable_triggered)
	ficha_guadual.triggered.connect(_on_interactable_triggered)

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

	_flash_status("Controles: A/D mover · Espacio saltar · Shift correr · E interactuar · J diario · M mapa PCC · F5/F9 guardar/cargar")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_journal") and not DialogueManager.is_active:
		_show_overlay("Pasaporte y Misiones", _build_journal_text())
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


func _on_interactable_triggered(id: String, kind: String) -> void:
	if kind == "npc":
		DialogueManager.start_dialogue(id)
	elif kind == "examine":
		var rec: Dictionary = KnowledgeManager.get_record("PCC-OVERVIEW-001")
		var metrics: Dictionary = rec.get("metrics", {})
		var body: String = (
			"[Estado: %s]\n\n%s\n\n" % [str(rec.get("verification_status", "VERIFICADO")), str(rec.get("description", ""))]
			+ "Área principal: %s ha (%s municipios, %s veredas).\n" % [str(metrics.get("main_area_ha", "141120")), str(metrics.get("main_municipalities_count", "47")), str(metrics.get("main_veredas_count", "411"))]
			+ "Área de amortiguamiento: %s ha (%s municipios adicionales, %s veredas).\n\n" % [str(metrics.get("buffer_area_ha", "207000")), str(metrics.get("buffer_only_municipalities_count", "4")), str(metrics.get("buffer_veredas_count", "447"))]
			+ "Nota legal: El Huila integra la declaratoria nacional de la Ley 2245 de 2022, no la inscripción original UNESCO."
		)
		_show_overlay("Señal Informativa — Paisaje Cultural Cafetero", body)
	elif kind == "collect_record":
		_show_overlay("Registro Fotográfico (Sin extracción)", "Guardaste la ficha del guadual en tu libreta de campo.\n\nNo extrajiste material vegetal ni alteraste el sendero.")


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
	_flash_status("¡Misión completada! Obtuviste un sello en el Pasaporte del Explorador.")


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
	return "=== MISIONES ===\n%s\n\n=== PASAPORTE DEL EXPLORADOR ===\n%s\n\n=== INVENTARIO (%d elementos) ===\nFicho de registros éticos guardados en tu libreta." % [
		QuestManager.get_active_summary(),
		"\n".join(stamps),
		InventoryManager.get_all_items().size()
	]


func _flash_status(msg: String) -> void:
	status_label.text = msg
