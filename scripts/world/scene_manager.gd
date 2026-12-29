extends Node
## Gestiona transiciones seguras entre escenas.

signal scene_changing(scene_path: String)


func change_scene(scene_path: String) -> void:
	if not ResourceLoader.exists(scene_path):
		push_error("SceneManager: escena no encontrada: %s" % scene_path)
		return
	scene_changing.emit(scene_path)
	get_tree().change_scene_to_file(scene_path)
