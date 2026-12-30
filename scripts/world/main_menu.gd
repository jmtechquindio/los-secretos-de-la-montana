extends Control
## Menú principal y pantalla de inicio de Los Secretos de la Montaña.

const START_SCENE: String = "res://scenes/main/main.tscn"

@onready var new_game_btn: Button = $CenterContainer/Card/VBox/NewGameBtn
@onready var continue_btn: Button = $CenterContainer/Card/VBox/ContinueBtn
@onready var map_btn: Button = $CenterContainer/Card/VBox/MapBtn
@onready var sources_btn: Button = $CenterContainer/Card/VBox/SourcesBtn
@onready var quit_btn: Button = $CenterContainer/Card/VBox/QuitBtn
@onready var overlay_panel: PanelContainer = $OverlayPanel
@onready var overlay_title: Label = $OverlayPanel/VBox/OverlayTitle
@onready var overlay_body: RichTextLabel = $OverlayPanel/VBox/OverlayBody
@onready var close_btn: Button = $OverlayPanel/VBox/CloseBtn


func _ready() -> void:
	overlay_panel.visible = false
	continue_btn.disabled = not FileAccess.file_exists(SaveManager.DEFAULT_SAVE_PATH)

	new_game_btn.pressed.connect(func() -> void:
		AudioManager.ensure_music_playing()
		SceneManager.change_scene(START_SCENE)
	)
	continue_btn.pressed.connect(func() -> void:
		AudioManager.ensure_music_playing()
		SaveManager.load_game()
		SceneManager.change_scene(START_SCENE)
	)
	map_btn.pressed.connect(func() -> void:
		_show_overlay("Mapa Territorial — PCC (UNESCO ID 1121)", MapManager.format_territorial_overview())
	)
	sources_btn.pressed.connect(func() -> void:
		_show_overlay("Créditos y Fuentes Documentales", _format_sources())
	)
	quit_btn.pressed.connect(func() -> void:
		get_tree().quit()
	)
	close_btn.pressed.connect(func() -> void:
		overlay_panel.visible = false
	)


func _show_overlay(title: String, body: String) -> void:
	overlay_title.text = title
	overlay_body.text = body
	overlay_panel.visible = true


func _format_sources() -> String:
	var lines: Array[String] = [
		"Los Secretos de la Montaña",
		"Aventura narrativa 2D, patrimonio cultural cafetero y turismo regenerativo.",
		"Nota editorial: los personajes, el mapa antiguo y las misiones son FICCIÓN; los datos territoriales, históricos, legales y de biodiversidad provienen de fuentes institucionales verificadas.",
		"",
		"=== FUENTES REGISTRADAS ==="
	]
	for src in KnowledgeManager.sources_by_id.values():
		lines.append("• [%s] %s — %s (%s)\n  %s" % [
			str(src.get("verification_status", "")),
			str(src.get("institution", "")),
			str(src.get("title", "")),
			str(src.get("consulted_date", "")),
			str(src.get("url", ""))
		])
	return "\n".join(lines)
