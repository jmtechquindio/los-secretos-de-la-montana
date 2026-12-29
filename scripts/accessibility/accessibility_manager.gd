extends Node
## Opciones de accesibilidad: subtítulos, alto contraste y escala de interfaz.

signal settings_changed()

var subtitles_enabled: bool = true
var high_contrast_enabled: bool = false
var ui_scale: float = 1.0


func set_ui_scale(scale: float) -> void:
	ui_scale = clampf(scale, 0.85, 1.5)
	settings_changed.emit()


func set_high_contrast(enabled: bool) -> void:
	high_contrast_enabled = enabled
	settings_changed.emit()
