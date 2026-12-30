extends CharacterBody2D
class_name PlayerController
## Controlador de plataformas estilo Super Mario Bros para "Explorador".
## Incluye salto variable, coyote time, jump buffer, squash & stretch e invulnerabilidad.

signal interacted_with(interactable_id: String)
signal nearby_interactable_changed(prompt_text: String)
signal fell_out_of_bounds()
signal head_bumped()

@export var walk_speed: float = 290.0
@export var run_speed: float = 430.0
@export var ground_accel: float = 2200.0
@export var ground_friction: float = 2100.0
@export var air_accel: float = 1500.0
@export var air_friction: float = 650.0
@export var jump_velocity: float = -720.0
@export var gravity: float = 1650.0
@export var fall_gravity_multiplier: float = 1.30
@export var stomp_bounce_velocity: float = -500.0
@export var fall_limit_y: float = 860.0

const COYOTE_TIME: float = 0.12
const JUMP_BUFFER_TIME: float = 0.12
const BASE_SCALE: Vector2 = Vector2(0.42, 0.42)

var nearby_interactables: Array[Interactable] = []
var movement_locked: bool = false
var invuln_timer: float = 0.0
var super_timer: float = 0.0

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _was_on_floor: bool = true
var _run_bob_time: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D


func _physics_process(delta: float) -> void:
	if super_timer > 0.0:
		super_timer = maxf(0.0, super_timer - delta)
	var target_base: Vector2 = BASE_SCALE * (1.28 if super_timer > 0.0 else 1.0)

	if invuln_timer > 0.0:
		invuln_timer -= delta
		if sprite:
			sprite.modulate = Color(1.0, 1.0, 1.0, 0.45 if int(invuln_timer * 14.0) % 2 == 0 else 1.0)
	elif sprite:
		if super_timer > 0.0:
			var pulse: float = 0.85 + 0.15 * sin(super_timer * 14.0)
			sprite.modulate = Color(1.0, 0.94 * pulse + 0.15, 0.58, 1.0)
		else:
			sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)

	if movement_locked:
		velocity.x = move_toward(velocity.x, 0.0, ground_friction * delta)
		if not is_on_floor():
			velocity.y += gravity * delta
		move_and_slide()
		return

	# Coyote time y jump buffer
	var on_floor: bool = is_on_floor()
	if on_floor:
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	var jump_pressed: bool = (
		Input.is_action_just_pressed("jump")
		or Input.is_action_just_pressed("ui_up")
	)
	if jump_pressed:
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	# Gravedad más ágil al caer (sensación Mario)
	if not on_floor:
		var g_mult: float = fall_gravity_multiplier if velocity.y > 0.0 else 1.0
		velocity.y = minf(velocity.y + gravity * g_mult * delta, 980.0)

	# Salto (potenciado cuando tienes el superpoder ¡Tintico Poderoso!)
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		var boost: float = 1.12 if super_timer > 0.0 else 1.0
		velocity.y = jump_velocity * boost
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		AudioManager.play_sfx("jump")
		if sprite:
			sprite.scale = Vector2(target_base.x * 0.86, target_base.y * 1.16)

	# Salto variable al soltar pronto el botón
	var jump_held: bool = Input.is_action_pressed("jump") or Input.is_action_pressed("ui_up")
	if not jump_held and velocity.y < -220.0:
		velocity.y *= 0.86

	# Movimiento horizontal
	var direction: float = Input.get_axis("move_left", "move_right")
	var spd_boost: float = 1.24 if super_timer > 0.0 else 1.0
	var target_speed: float = (run_speed if Input.is_action_pressed("run") else walk_speed) * spd_boost * direction
	var accel: float = (ground_accel if on_floor else air_accel)
	var friction: float = (ground_friction if on_floor else air_friction)

	if direction != 0.0:
		velocity.x = move_toward(velocity.x, target_speed, accel * delta)
		if sprite:
			sprite.flip_h = direction < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	move_and_slide()

	# Detección de golpe de cabeza (para bloques ? Saber)
	if is_on_ceiling():
		head_bumped.emit()

	# Squash al aterrizar y ligero vaivén al correr
	if sprite:
		if not _was_on_floor and is_on_floor():
			sprite.scale = Vector2(target_base.x * 1.18, target_base.y * 0.84)
		sprite.scale = sprite.scale.lerp(target_base, minf(1.0, delta * 14.0))
		if is_on_floor() and absf(velocity.x) > 40.0:
			_run_bob_time += delta * (14.0 if Input.is_action_pressed("run") else 10.0)
			sprite.rotation = sin(_run_bob_time) * 0.06
		else:
			sprite.rotation = lerp_angle(sprite.rotation, 0.0, minf(1.0, delta * 12.0))

	_was_on_floor = is_on_floor()

	if global_position.y > fall_limit_y:
		fell_out_of_bounds.emit()

	if Input.is_action_just_pressed("interact") and nearby_interactables.size() > 0:
		var target: Interactable = nearby_interactables[0]
		target.interact()
		interacted_with.emit(target.interactable_id)


func bounce(force: float = stomp_bounce_velocity) -> void:
	velocity.y = force


func hurt_knockback(from_x: float) -> void:
	invuln_timer = 1.4
	var push_dir: float = -1.0 if global_position.x < from_x else 1.0
	velocity = Vector2(push_dir * 260.0, -340.0)
	AudioManager.play_sfx("hurt")


func activate_super_cafe(duration: float = 10.0) -> void:
	super_timer = maxf(super_timer, duration)
	if sprite:
		sprite.scale = BASE_SCALE * 1.42


func has_super_cafe() -> bool:
	return super_timer > 0.0


func is_invulnerable() -> bool:
	return invuln_timer > 0.0 or super_timer > 0.0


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
