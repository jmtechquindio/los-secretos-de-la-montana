extends CharacterBody2D
class_name PlayerController
## Controlador lateral del protagonista "Explorador".

signal interacted_with(interactable_id: String)
signal nearby_interactable_changed(prompt_text: String)

@export var walk_speed: float = 210.0
@export var run_speed: float = 340.0
@export var jump_velocity: float = -430.0
@export var gravity: float = 1050.0

var nearby_interactables: Array[Interactable] = []
var movement_locked: bool = false

@onready var sprite: Sprite2D = $Sprite2D


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	if movement_locked:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed)
		move_and_slide()
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var direction: float = Input.get_axis("move_left", "move_right")
	var current_speed: float = run_speed if Input.is_action_pressed("run") else walk_speed
	if direction != 0.0:
		velocity.x = direction * current_speed
		if sprite:
			sprite.flip_h = direction < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, current_speed)

	move_and_slide()

	if Input.is_action_just_pressed("interact") and nearby_interactables.size() > 0:
		var target: Interactable = nearby_interactables[0]
		target.interact()
		interacted_with.emit(target.interactable_id)


func register_interactable(item: Interactable) -> void:
	if not nearby_interactables.has(item):
		nearby_interactables.append(item)
		_emit_prompt()


func unregister_interactable(item: Interactable) -> void:
	nearby_interactables.erase(item)
	_emit_prompt()


func _emit_prompt() -> void:
	if nearby_interactables.size() > 0:
		nearby_interactable_changed.emit(nearby_interactables[0].get_prompt())
	else:
		nearby_interactable_changed.emit("")
