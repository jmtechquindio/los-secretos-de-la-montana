extends Area2D
class_name Interactable
## Objeto, señal, NPC o portal interactivo dentro del escenario 2D.

signal triggered(interactable_id: String, interaction_type: String, node: Interactable)

@export var interactable_id: String = ""
@export var display_name: String = "Elemento"
@export_enum("npc", "examine", "collect_record", "portal") var interaction_type: String = "examine"
@export var action_verb: String = "Examinar"
@export var knowledge_record_id: String = ""
@export var collectible_category: String = "biodiversidad"
@export var target_scene_path: String = ""
@export_multiline var examine_text: String = ""

var consumed: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func get_prompt() -> String:
	if consumed and interaction_type == "collect_record":
		return "%s (ya registrado)" % display_name
	return "[E] %s: %s" % [action_verb, display_name]


func interact() -> void:
	triggered.emit(interactable_id, interaction_type, self)
	if interaction_type == "collect_record" and not consumed:
		consumed = true
		InventoryManager.add_item(interactable_id, display_name, "ficha_registro", examine_text, false)
		CollectibleManager.register_collectible(interactable_id, collectible_category)
		QuestManager.notify_event("collect_record", interactable_id)
	elif interaction_type == "examine":
		QuestManager.notify_event("examine", interactable_id)
	elif interaction_type == "portal" and target_scene_path != "":
		SceneManager.change_scene(target_scene_path)


func _on_body_entered(body: Node) -> void:
	if body is PlayerController:
		body.register_interactable(self)


func _on_body_exited(body: Node) -> void:
	if body is PlayerController:
		body.unregister_interactable(self)
