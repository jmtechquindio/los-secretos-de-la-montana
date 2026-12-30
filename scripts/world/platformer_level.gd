extends Node2D
## Nivel de plataformas estilo Super Mario Bros ambientado en el Eje Cafetero (PCC).
## Genera segmentos de terreno, plataformas de guadua, granos de café, bloques ?,
## escarabajos broca patrullando y bandera de meta con datos verificados del PCC.

@export_range(1, 3) var level_index: int = 1
@export var level_title: String = "NIVEL 1-1: Finca Cafetera"
@export var next_scene_path: String = "res://scenes/regions/quindio_pueblo.tscn"
@export var bg_texture: Texture2D
@export var ground_color: Color = Color(0.28, 0.20, 0.12, 1.0)
@export var grass_color: Color = Color(0.25, 0.56, 0.22, 1.0)

const LEVEL_WIDTH: float = 3600.0
const GROUND_Y: float = 590.0
const MAX_LIVES: int = 3
const ANIMAL_TEXTURES: Dictionary = {
	"armadillo": "res://assets/characters/armadillo.png",
	"cusumbo": "res://assets/characters/cusumbo.png",
	"rana": "res://assets/characters/rana_andina.png"
}
const ANIMAL_LABELS: Dictionary = {
	"armadillo": "el armadillo",
	"cusumbo": "el cusumbo",
	"rana": "la rana andina"
}

var score: int = 0
var cherries_collected: int = 0
var total_cherries: int = 0
var lives: int = MAX_LIVES
var level_finished: bool = false
var spawn_pos: Vector2 = Vector2(140, 560)

var _player: PlayerController
var _camera: Camera2D
var _score_label: Label
var _cherry_label: Label
var _lives_label: Label
var _level_label: Label
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0
var _music_btn: Button
var _end_panel: PanelContainer
var _end_title: Label
var _end_body: Label
var _end_action_btn: Button

var _cherries: Array[Dictionary] = []
var _blocks: Array[Dictionary] = []
var _enemies: Array[Dictionary] = []
var _popups: Array[Dictionary] = []
var _goal_area: Area2D
var _anim_time: float = 0.0


func _ready() -> void:
	AudioManager.ensure_music_playing()
	_build_backdrop()
	_build_level_geometry()
	_build_player()
	_build_hud()
	_update_hud()
	_show_toast("¡Arriero! Salta sobre armadillos, cusumbos y ranas, golpea bloques [?] y llega a la bandera.")


func _process(delta: float) -> void:
	_anim_time += delta
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _toast_panel != null:
			_toast_panel.visible = false

	# Animar granos de café (sube y baja suave)
	for c in _cherries:
		if c["collected"]:
			continue
		var node: Node2D = c["node"]
		node.position.y = float(c["base_y"]) + sin(_anim_time * 4.2 + float(c["phase"])) * 6.0

	# Animar rebote de bloques ? al golpearlos
	for b in _blocks:
		if float(b["bump"]) > 0.0:
			b["bump"] = maxf(0.0, float(b["bump"]) - delta * 6.0)
			var bn: Node2D = b["node"]
			bn.position.y = float(b["base_y"]) - sin(float(b["bump"]) * PI) * 16.0

	# Animar popups flotantes (+300 ¡SÚPER CAFÉ!)
	for i in range(_popups.size() - 1, -1, -1):
		var p: Dictionary = _popups[i]
		p["life"] = float(p["life"]) - delta
		var pl: Label = p["label"]
		pl.position.y -= 58.0 * delta
		pl.modulate.a = clampf(float(p["life"]) / 0.85, 0.0, 1.0)
		if float(p["life"]) <= 0.0:
			pl.queue_free()
			_popups.remove_at(i)

	# Mover animales del Eje Cafetero patrullando
	if not level_finished:
		for e in _enemies:
			if e["defeated"]:
				continue
			var en: Node2D = e["node"]
			var spr: Sprite2D = e.get("sprite", null)
			en.position.x += float(e["dir"]) * float(e["speed"]) * delta
			if en.position.x <= float(e["min_x"]):
				en.position.x = float(e["min_x"])
				e["dir"] = 1.0
			elif en.position.x >= float(e["max_x"]):
				en.position.x = float(e["max_x"])
				e["dir"] = -1.0
			if spr != null:
				# Los sprites originales miran a la izquierda
				spr.flip_h = float(e["dir"]) > 0.0
			var hop_h: float = 28.0 if str(e["kind"]) == "rana" else 5.0
			var hop_spd: float = 5.2 if str(e["kind"]) == "rana" else 8.5
			en.position.y = float(e["base_y"]) - absf(sin(_anim_time * hop_spd + float(e["phase"]))) * hop_h


func _physics_process(_delta: float) -> void:
	if _player != null and not level_finished:
		_check_block_bumps()


func _check_block_bumps() -> void:
	if _player == null:
		return
	var head_y: float = _player.global_position.y - 102.0
	for entry in _blocks:
		if entry["hit"]:
			continue
		var bx: float = float(entry["base_x"])
		var by: float = float(entry["base_y"])
		var block_bottom: float = by + 26.0
		if absf(_player.global_position.x - bx) <= 56.0:
			if head_y <= block_bottom + 18.0 and head_y >= by - 14.0 and _player.velocity.y <= 110.0:
				_hit_block(entry)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		AudioManager.ensure_music_playing()
		if event.keycode == KEY_N:
			_toggle_music()
		elif event.keycode == KEY_R:
			get_tree().reload_current_scene()


func _build_backdrop() -> void:
	var pbg: ParallaxBackground = ParallaxBackground.new()
	var layer: ParallaxLayer = ParallaxLayer.new()
	layer.motion_scale = Vector2(0.28, 0.0)
	if bg_texture != null:
		var art: TextureRect = TextureRect.new()
		art.texture = bg_texture
		art.offset_right = 2100.0
		art.offset_bottom = 720.0
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		layer.add_child(art)
	else:
		var sky: ColorRect = ColorRect.new()
		sky.offset_right = 2100.0
		sky.offset_bottom = 720.0
		sky.color = Color(0.68, 0.84, 0.88, 1.0)
		layer.add_child(sky)
	pbg.add_child(layer)
	add_child(pbg)


func _build_level_geometry() -> void:
	var data: Dictionary = _get_level_data(level_index)

	# Segmentos de suelo (con abismos saltables estilo Mario)
	for seg in data["ground_segments"]:
		_create_solid(float(seg[0]), GROUND_Y, float(seg[1]) - float(seg[0]), 220.0, ground_color, grass_color)

	# Paredes laterales
	_create_solid(-40.0, 0.0, 40.0, 820.0, Color(0, 0, 0, 0), Color(0, 0, 0, 0))
	_create_solid(LEVEL_WIDTH, 0.0, 40.0, 820.0, Color(0, 0, 0, 0), Color(0, 0, 0, 0))

	# Plataformas de guadua/madera elevadas
	for plat in data["platforms"]:
		_create_solid(float(plat[0]), float(plat[1]), float(plat[2]), 26.0, Color(0.56, 0.36, 0.16, 1.0), Color(0.76, 0.56, 0.24, 1.0))

	# Cafetales (hileras de matas de café con cerezas rojas, obstáculos saltables)
	for cafetal in data.get("cafetales", []):
		_create_coffee_bush(float(cafetal[0]), float(cafetal[1]))

	# Escalera clásica antes de la bandera de meta
	_create_staircase(float(data["goal_x"]) - 310.0)

	# Bloques [?] de Saber Cafetero
	for blk in data["blocks"]:
		_create_question_block(float(blk[0]), float(blk[1]), str(blk[2]))

	# Granos de café (monedas)
	for ch in data["cherries"]:
		_create_cherry(float(ch[0]), float(ch[1]))
	total_cherries = _cherries.size()

	# Animales del Eje Cafetero patrullando
	for en in data["enemies"]:
		var kind: String = str(en[5]) if en.size() > 5 else "armadillo"
		_create_enemy(float(en[0]), float(en[1]), float(en[2]), float(en[3]), float(en[4]), kind)

	# Bandera de meta del Eje Cafetero
	_create_goal(float(data["goal_x"]))


func _create_coffee_bush(x: float, height: float) -> void:
	var w: float = 116.0
	var y: float = GROUND_Y - height
	# Colisión sólida invisible para poder saltar encima del cafetal
	_create_solid(x, y, w, height, Color(0, 0, 0, 0), Color(0, 0, 0, 0))

	var root_bush: Node2D = Node2D.new()
	root_bush.position = Vector2(x + w * 0.5, GROUND_Y)

	# Dos tallos de cafeto (para que parezca un cafetal en hilera, no un tubo)
	for tx in [-26.0, 26.0]:
		var stem: ColorRect = ColorRect.new()
		stem.offset_left = tx - 5.0
		stem.offset_right = tx + 5.0
		stem.offset_top = -height * 0.65
		stem.offset_bottom = 0.0
		stem.color = Color(0.32, 0.20, 0.11, 1.0)
		root_bush.add_child(stem)

	# Capas de hojas ovaladas de cafeto (dos matas juntas formando un cafetal)
	var puffs: Array = [
		Vector3(-34.0, -height * 0.36, 30.0),
		Vector3(34.0, -height * 0.36, 30.0),
		Vector3(-24.0, -height * 0.62, 32.0),
		Vector3(24.0, -height * 0.62, 32.0),
		Vector3(0.0, -height * 0.50, 34.0),
		Vector3(-26.0, -height * 0.80, 22.0),
		Vector3(26.0, -height * 0.80, 22.0),
		Vector3(0.0, -height * 0.78, 25.0)
	]
	var colors: Array[Color] = [
		Color(0.09, 0.30, 0.14, 1.0),
		Color(0.10, 0.32, 0.15, 1.0),
		Color(0.14, 0.42, 0.18, 1.0),
		Color(0.15, 0.44, 0.19, 1.0),
		Color(0.18, 0.48, 0.21, 1.0),
		Color(0.24, 0.58, 0.24, 1.0),
		Color(0.24, 0.58, 0.24, 1.0),
		Color(0.30, 0.66, 0.28, 1.0)
	]
	for i in puffs.size():
		var pf: Vector3 = puffs[i]
		var poly: Polygon2D = Polygon2D.new()
		poly.color = colors[i]
		var pts: PackedVector2Array = PackedVector2Array()
		for k in 12:
			var ang: float = TAU * k / 12.0
			pts.append(Vector2(pf.x + cos(ang) * pf.z, pf.y + sin(ang) * (pf.z * 0.78)))
		poly.polygon = pts
		root_bush.add_child(poly)

	# Cerezas de café rojas y flores blancas (flor de azahar de café)
	var berries: Array[Vector2] = [
		Vector2(-38.0, -height * 0.44), Vector2(-22.0, -height * 0.70),
		Vector2(-8.0, -height * 0.48), Vector2(8.0, -height * 0.74),
		Vector2(22.0, -height * 0.56), Vector2(36.0, -height * 0.42),
		Vector2(30.0, -height * 0.76), Vector2(-14.0, -height * 0.60)
	]
	for i in berries.size():
		var bp: Vector2 = berries[i]
		var dot: ColorRect = ColorRect.new()
		dot.offset_left = bp.x - 4.0
		dot.offset_right = bp.x + 4.0
		dot.offset_top = bp.y - 4.0
		dot.offset_bottom = bp.y + 4.0
		dot.color = Color(0.90, 0.16, 0.18, 1.0) if i % 3 != 0 else Color(0.98, 0.98, 0.90, 1.0)
		root_bush.add_child(dot)

	add_child(root_bush)


func _create_staircase(start_x: float) -> void:
	var step_w: float = 48.0
	var step_h: float = 42.0
	for i in 4:
		var h: float = step_h * float(i + 1)
		_create_solid(start_x + step_w * float(i), GROUND_Y - h, step_w, h, Color(0.58, 0.38, 0.18, 1.0), Color(0.78, 0.58, 0.26, 1.0))


func _create_solid(x: float, y: float, w: float, h: float, body_col: Color, top_col: Color) -> StaticBody2D:
	var body: StaticBody2D = StaticBody2D.new()
	body.position = Vector2(x + w * 0.5, y + h * 0.5)
	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(w, h)
	col.shape = shape
	body.add_child(col)

	if body_col.a > 0.01:
		var rect: ColorRect = ColorRect.new()
		rect.offset_left = -w * 0.5
		rect.offset_right = w * 0.5
		rect.offset_top = -h * 0.5
		rect.offset_bottom = h * 0.5
		rect.color = body_col
		body.add_child(rect)

		var top: ColorRect = ColorRect.new()
		top.offset_left = -w * 0.5
		top.offset_right = w * 0.5
		top.offset_top = -h * 0.5
		top.offset_bottom = -h * 0.5 + 12.0
		top.color = top_col
		body.add_child(top)

	add_child(body)
	return body


func _create_question_block(x: float, y: float, fact: String) -> void:
	var size: float = 52.0
	var root_block: Node2D = Node2D.new()
	root_block.position = Vector2(x, y)

	var solid: StaticBody2D = StaticBody2D.new()
	var col: CollisionShape2D = CollisionShape2D.new()
	var sh: RectangleShape2D = RectangleShape2D.new()
	sh.size = Vector2(size, size)
	col.shape = sh
	solid.add_child(col)
	root_block.add_child(solid)

	var bg: ColorRect = ColorRect.new()
	bg.offset_left = -size * 0.5
	bg.offset_right = size * 0.5
	bg.offset_top = -size * 0.5
	bg.offset_bottom = size * 0.5
	bg.color = Color(0.95, 0.72, 0.16, 1.0)
	root_block.add_child(bg)

	var border: ReferenceRect = ReferenceRect.new()
	border.offset_left = -size * 0.5
	border.offset_right = size * 0.5
	border.offset_top = -size * 0.5
	border.offset_bottom = size * 0.5
	border.border_color = Color(0.38, 0.22, 0.06, 1.0)
	border.border_width = 4.0
	border.editor_only = false
	root_block.add_child(border)

	var lbl: Label = Label.new()
	lbl.text = "?"
	lbl.offset_left = -size * 0.5
	lbl.offset_right = size * 0.5
	lbl.offset_top = -size * 0.5
	lbl.offset_bottom = size * 0.5
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 32)
	lbl.add_theme_color_override("font_color", Color(0.28, 0.14, 0.04, 1.0))
	root_block.add_child(lbl)

	# Sensor inferior para detectar golpe de cabeza desde abajo
	var bump_area: Area2D = Area2D.new()
	var bcol: CollisionShape2D = CollisionShape2D.new()
	var bsh: RectangleShape2D = RectangleShape2D.new()
	bsh.size = Vector2(size - 6.0, 18.0)
	bcol.shape = bsh
	bcol.position = Vector2(0, size * 0.5 + 8.0)
	bump_area.add_child(bcol)
	root_block.add_child(bump_area)

	var entry: Dictionary = {
		"node": root_block,
		"bg": bg,
		"label": lbl,
		"base_x": x,
		"base_y": y,
		"hit": false,
		"bump": 0.0,
		"fact": fact
	}
	_blocks.append(entry)
	bump_area.body_entered.connect(func(body: Node) -> void:
		if body is PlayerController and not entry["hit"]:
			_hit_block(entry)
	)
	add_child(root_block)


func _hit_block(entry: Dictionary) -> void:
	if entry["hit"]:
		return
	entry["hit"] = true
	entry["bump"] = 1.0
	(entry["bg"] as ColorRect).color = Color(0.56, 0.44, 0.30, 1.0)
	(entry["label"] as Label).text = "✓"
	score += 300
	cherries_collected += 1
	AudioManager.play_sfx("block")
	if _player != null:
		_player.activate_super_cafe(10.0)
	_spawn_popup(float(entry["base_x"]), float(entry["base_y"]) - 36.0, "+300 ¡SÚPER CAFÉ!", Color(1.0, 0.92, 0.34, 1.0))
	_update_hud()
	_show_toast("¡TINTICO PODEROSO (10s)! +300 pts  ·  " + str(entry["fact"]), 5.0)


func _spawn_popup(x: float, y: float, text: String, col: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.position = Vector2(x - 110.0, y)
	lbl.custom_minimum_size = Vector2(220, 32)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.05, 0.98))
	lbl.add_theme_constant_override("outline_size", 6)
	add_child(lbl)
	_popups.append({"label": lbl, "life": 1.35})


func _create_cherry(x: float, y: float) -> void:
	var area: Area2D = Area2D.new()
	area.position = Vector2(x, y)
	var col: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 20.0
	col.shape = sh
	area.add_child(col)

	# Grano de café cereza rojo/dorado
	var outer: Polygon2D = Polygon2D.new()
	outer.color = Color(0.86, 0.14, 0.18, 1.0)
	var pts: PackedVector2Array = PackedVector2Array()
	for i in 10:
		var ang: float = TAU * i / 10.0
		pts.append(Vector2(cos(ang) * 14.0, sin(ang) * 17.0))
	outer.polygon = pts
	area.add_child(outer)

	var shine: Polygon2D = Polygon2D.new()
	shine.color = Color(1.0, 0.82, 0.38, 1.0)
	shine.polygon = PackedVector2Array([Vector2(-5, -8), Vector2(-1, -10), Vector2(-2, -2), Vector2(-6, -3)])
	area.add_child(shine)

	var leaf: Polygon2D = Polygon2D.new()
	leaf.color = Color(0.22, 0.72, 0.28, 1.0)
	leaf.polygon = PackedVector2Array([Vector2(0, -16), Vector2(10, -24), Vector2(8, -14)])
	area.add_child(leaf)

	var entry: Dictionary = {
		"node": area,
		"base_y": y,
		"phase": x * 0.03,
		"collected": false
	}
	_cherries.append(entry)
	area.body_entered.connect(func(body: Node) -> void:
		if body is PlayerController and not entry["collected"]:
			entry["collected"] = true
			area.visible = false
			area.set_deferred("monitoring", false)
			cherries_collected += 1
			score += 100
			AudioManager.play_sfx("coin")
			_update_hud()
	)
	add_child(area)


func _create_enemy(x: float, y: float, min_x: float, max_x: float, speed: float, kind: String = "armadillo") -> void:
	var area: Area2D = Area2D.new()
	area.position = Vector2(x, y)
	var col: CollisionShape2D = CollisionShape2D.new()
	var sh: RectangleShape2D = RectangleShape2D.new()
	sh.size = Vector2(62.0, 50.0)
	col.shape = sh
	col.position = Vector2(0, -25.0)
	area.add_child(col)

	var tex_path: String = str(ANIMAL_TEXTURES.get(kind, ANIMAL_TEXTURES["armadillo"]))
	var spr: Sprite2D = Sprite2D.new()
	if ResourceLoader.exists(tex_path):
		spr.texture = load(tex_path)
	var s_scale: float = 0.52 if kind == "armadillo" else (0.50 if kind == "cusumbo" else 0.48)
	spr.scale = Vector2(s_scale, s_scale)
	spr.offset = Vector2(0, -58)
	area.add_child(spr)

	var entry: Dictionary = {
		"node": area,
		"sprite": spr,
		"kind": kind,
		"base_y": y,
		"min_x": min_x,
		"max_x": max_x,
		"speed": speed,
		"dir": -1.0,
		"phase": x * 0.05,
		"defeated": false
	}
	_enemies.append(entry)
	area.body_entered.connect(func(body: Node) -> void:
		if not (body is PlayerController) or entry["defeated"] or level_finished:
			return
		var label_name: String = str(ANIMAL_LABELS.get(kind, "el animal"))
		# Si tienes Súper Café o caes desde arriba -> ¡Rebote / invencible +200!
		if body.has_super_cafe() or (body.velocity.y > 40.0 and body.global_position.y < area.global_position.y - 6.0):
			entry["defeated"] = true
			area.visible = false
			area.set_deferred("monitoring", false)
			if not body.has_super_cafe():
				body.bounce()
			score += 200
			AudioManager.play_sfx("stomp")
			_spawn_popup(area.global_position.x, area.global_position.y - 52.0, "+200", Color(1.0, 0.96, 0.62, 1.0))
			_update_hud()
			_show_toast("¡Genial! +200 puntos (esquivaste a %s)" % label_name, 2.4)
		elif not body.is_invulnerable():
			_damage_player(area.global_position.x, label_name)
	)
	add_child(area)


func _create_goal(goal_x: float) -> void:
	_goal_area = Area2D.new()
	_goal_area.position = Vector2(goal_x, GROUND_Y)
	var col: CollisionShape2D = CollisionShape2D.new()
	var sh: RectangleShape2D = RectangleShape2D.new()
	sh.size = Vector2(90.0, 260.0)
	col.shape = sh
	col.position = Vector2(0, -130.0)
	_goal_area.add_child(col)

	# Mástil de guadua + bandera tricolor del Eje Cafetero
	var pole: ColorRect = ColorRect.new()
	pole.offset_left = -7; pole.offset_right = 7; pole.offset_top = -250; pole.offset_bottom = 0
	pole.color = Color(0.84, 0.72, 0.36, 1.0)
	_goal_area.add_child(pole)

	var flag_y: ColorRect = ColorRect.new()
	flag_y.offset_left = 7; flag_y.offset_right = 92; flag_y.offset_top = -245; flag_y.offset_bottom = -215
	flag_y.color = Color(0.98, 0.80, 0.14, 1.0)
	_goal_area.add_child(flag_y)

	var flag_b: ColorRect = ColorRect.new()
	flag_b.offset_left = 7; flag_b.offset_right = 92; flag_b.offset_top = -215; flag_b.offset_bottom = -195
	flag_b.color = Color(0.10, 0.32, 0.74, 1.0)
	_goal_area.add_child(flag_b)

	var flag_r: ColorRect = ColorRect.new()
	flag_r.offset_left = 7; flag_r.offset_right = 92; flag_r.offset_top = -195; flag_r.offset_bottom = -175
	flag_r.color = Color(0.84, 0.16, 0.20, 1.0)
	_goal_area.add_child(flag_r)

	var lbl: Label = Label.new()
	lbl.text = "META"
	lbl.offset_left = -36; lbl.offset_right = 36; lbl.offset_top = -286; lbl.offset_bottom = -254
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.56, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.06, 0.95))
	lbl.add_theme_constant_override("outline_size", 5)
	_goal_area.add_child(lbl)

	_goal_area.body_entered.connect(func(body: Node) -> void:
		if body is PlayerController and not level_finished:
			_complete_level()
	)
	add_child(_goal_area)


func _build_player() -> void:
	var packed: PackedScene = load("res://scenes/player/player.tscn")
	_player = packed.instantiate()
	_player.global_position = spawn_pos
	_player.fell_out_of_bounds.connect(_on_player_fell)
	_player.head_bumped.connect(_check_block_bumps)
	_camera = _player.get_node_or_null("Camera2D")
	if _camera:
		_camera.limit_left = 0
		_camera.limit_right = int(LEVEL_WIDTH)
		_camera.limit_bottom = 720
		_camera.limit_top = -120
	add_child(_player)


func _build_hud() -> void:
	var canvas: CanvasLayer = CanvasLayer.new()
	var root_ui: Control = Control.new()
	root_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root_ui)
	add_child(canvas)

	# Barra superior estilo Mario
	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 58.0
	var bar_style: StyleBoxFlat = StyleBoxFlat.new()
	bar_style.bg_color = Color(0.06, 0.14, 0.10, 0.86)
	bar_style.content_margin_left = 18
	bar_style.content_margin_right = 18
	bar_style.content_margin_top = 8
	bar_style.content_margin_bottom = 8
	top_bar.add_theme_stylebox_override("panel", bar_style)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 24)
	_score_label = _make_hud_label("PUNTOS: 0", 22, Color(1, 1, 1, 1))
	_cherry_label = _make_hud_label("GRANOS: 0", 22, Color(1.0, 0.82, 0.34, 1.0))
	_lives_label = _make_hud_label("VIDAS: ♥♥♥", 22, Color(1.0, 0.42, 0.42, 1.0))
	_level_label = _make_hud_label(level_title, 20, Color(0.84, 0.96, 0.86, 1.0))
	_level_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_music_btn = Button.new()
	_music_btn.text = "Musica ON" if AudioManager.music_enabled else "Musica OFF"
	_music_btn.focus_mode = Control.FOCUS_NONE
	_music_btn.add_theme_font_size_override("font_size", 16)
	_music_btn.pressed.connect(_toggle_music)

	var retry_btn: Button = Button.new()
	retry_btn.text = "Reiniciar [R]"
	retry_btn.focus_mode = Control.FOCUS_NONE
	retry_btn.add_theme_font_size_override("font_size", 16)
	retry_btn.pressed.connect(func() -> void: get_tree().reload_current_scene())

	hbox.add_child(_score_label)
	hbox.add_child(_cherry_label)
	hbox.add_child(_lives_label)
	hbox.add_child(_level_label)
	hbox.add_child(_music_btn)
	hbox.add_child(retry_btn)
	top_bar.add_child(hbox)
	root_ui.add_child(top_bar)

	# Aviso flotante (Toast) para tips y datos PCC de bloques [?]
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_toast_panel.offset_left = 140.0
	_toast_panel.offset_right = -140.0
	_toast_panel.offset_top = 72.0
	_toast_panel.offset_bottom = 136.0
	var tstyle: StyleBoxFlat = StyleBoxFlat.new()
	tstyle.bg_color = Color(0.08, 0.20, 0.14, 0.94)
	tstyle.border_color = Color(0.96, 0.78, 0.30, 1.0)
	tstyle.set_border_width_all(3)
	tstyle.set_corner_radius_all(10)
	tstyle.content_margin_left = 18
	tstyle.content_margin_right = 18
	tstyle.content_margin_top = 10
	tstyle.content_margin_bottom = 10
	_toast_panel.add_theme_stylebox_override("panel", tstyle)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.add_theme_font_size_override("font_size", 20)
	_toast_label.add_theme_color_override("font_color", Color(1.0, 0.97, 0.86, 1.0))
	_toast_panel.add_child(_toast_label)
	root_ui.add_child(_toast_panel)

	# Controles abajo
	var controls_lbl: Label = _make_hud_label("A/D o ←/→ Mover  ·  Espacio/W/↑ Saltar  ·  Shift Correr  ·  N Musica  ·  R Reiniciar", 18, Color(1, 1, 1, 0.95))
	controls_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	controls_lbl.offset_top = -38.0
	controls_lbl.offset_bottom = -8.0
	controls_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root_ui.add_child(controls_lbl)

	# Panel de Fin de Nivel / Game Over
	_end_panel = PanelContainer.new()
	_end_panel.visible = false
	_end_panel.set_anchors_preset(Control.PRESET_CENTER)
	_end_panel.offset_left = -280.0
	_end_panel.offset_right = 280.0
	_end_panel.offset_top = -140.0
	_end_panel.offset_bottom = 140.0
	var estyle: StyleBoxFlat = StyleBoxFlat.new()
	estyle.bg_color = Color(0.07, 0.16, 0.12, 0.96)
	estyle.border_color = Color(0.96, 0.80, 0.34, 1.0)
	estyle.set_border_width_all(4)
	estyle.set_corner_radius_all(12)
	estyle.content_margin_left = 26
	estyle.content_margin_right = 26
	estyle.content_margin_top = 22
	estyle.content_margin_bottom = 22
	_end_panel.add_theme_stylebox_override("panel", estyle)

	var evbox: VBoxContainer = VBoxContainer.new()
	evbox.add_theme_constant_override("separation", 14)
	_end_title = _make_hud_label("¡NIVEL COMPLETADO!", 28, Color(1.0, 0.88, 0.40, 1.0))
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_body = _make_hud_label("", 20, Color(1, 1, 1, 1))
	_end_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_end_action_btn = Button.new()
	_end_action_btn.text = "Siguiente Nivel"
	_end_action_btn.add_theme_font_size_override("font_size", 20)
	evbox.add_child(_end_title)
	evbox.add_child(_end_body)
	evbox.add_child(_end_action_btn)
	_end_panel.add_child(evbox)
	root_ui.add_child(_end_panel)


func _make_hud_label(txt: String, font_size: int, col: Color) -> Label:
	var l: Label = Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.04, 0.92))
	l.add_theme_constant_override("outline_size", 4)
	return l


func _update_hud() -> void:
	if _score_label:
		_score_label.text = "PUNTOS: %d" % score
	if _cherry_label:
		_cherry_label.text = "GRANOS: %d" % cherries_collected
	if _lives_label:
		_lives_label.text = "VIDAS: %s" % "♥".repeat(maxi(0, lives))


func _show_toast(msg: String, duration: float = 4.6) -> void:
	if _toast_panel == null:
		return
	_toast_label.text = msg
	_toast_panel.visible = true
	_toast_timer = duration


func _toggle_music() -> void:
	var enabled: bool = AudioManager.toggle_music()
	if _music_btn:
		_music_btn.text = "Musica ON" if enabled else "Musica OFF"


func _damage_player(from_x: float, animal_name: String = "el animal") -> void:
	lives -= 1
	_update_hud()
	if lives <= 0:
		_game_over()
	else:
		_player.hurt_knockback(from_x)
		_show_toast("¡Te sorprendió %s! Te quedan %d vidas." % [animal_name, lives], 2.5)


func _on_player_fell() -> void:
	if level_finished:
		return
	lives -= 1
	AudioManager.play_sfx("hurt")
	_update_hud()
	if lives <= 0:
		_game_over()
	else:
		_player.global_position = spawn_pos
		_player.velocity = Vector2.ZERO
		_show_toast("¡Uy! Casi llegas. Te quedan %d vidas." % lives, 2.4)


func _complete_level() -> void:
	level_finished = true
	_player.movement_locked = true
	score += 500
	_update_hud()
	AudioManager.play_sfx("win")
	_end_panel.visible = true
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		_end_title.text = "¡NIVEL COMPLETADO!"
		_end_body.text = "Puntos: %d  ·  Granos recogidos: %d\n¡Avanza al siguiente rincón del Eje Cafetero!" % [score, cherries_collected]
		_end_action_btn.text = "Siguiente Nivel"
		_end_action_btn.pressed.connect(func() -> void: SceneManager.change_scene(next_scene_path))
	else:
		_end_title.text = "¡FELICITACIONES, EXPLORADOR!"
		_end_body.text = "Completaste los 3 niveles del Eje Cafetero.\nPuntos finales: %d  ·  Granos: %d" % [score, cherries_collected]
		_end_action_btn.text = "Volver al Menú Principal"
		_end_action_btn.pressed.connect(func() -> void: SceneManager.change_scene("res://scenes/main/main_menu.tscn"))


func _game_over() -> void:
	level_finished = true
	_player.movement_locked = true
	_end_panel.visible = true
	_end_title.text = "¡FIN DEL RECORRIDO!"
	_end_body.text = "Puntos: %d  ·  Granos: %d\nInténtalo de nuevo — la montaña te espera." % [score, cherries_collected]
	_end_action_btn.text = "Reintentar Nivel"
	_end_action_btn.pressed.connect(func() -> void: get_tree().reload_current_scene())


func _get_level_data(idx: int) -> Dictionary:
	match idx:
		2:
			return {
				"ground_segments": [[0, 960], [1110, 1940], [2100, 2860], [3020, 3600]],
				"cafetales": [[340, 82], [1180, 110], [2200, 96]],
				"platforms": [
					[470, 455, 220], [740, 375, 190], [1300, 445, 240],
					[1590, 355, 220], [1920, 470, 160], [2340, 440, 220],
					[2640, 350, 220], [2900, 465, 130]
				],
				"blocks": [
					[560, 335, "Salento conserva arquitectura tradicional en bahareque y guadua."],
					[1410, 315, "El PCC comprende 47 municipios principales y 4 de amortiguamiento."],
					[2450, 310, "En Filandia destaca la cestería artesanal en bejuco."]
				],
				"cherries": [
					[500, 405], [560, 405], [620, 405],
					[780, 325], [840, 325], [1035, 450],
					[1350, 395], [1420, 395], [1490, 395],
					[1650, 305], [1720, 305], [2020, 410],
					[2390, 390], [2460, 390], [2690, 300],
					[2760, 300], [2960, 410]
				],
				"enemies": [
					[720, GROUND_Y, 540, 910, 95, "armadillo"],
					[1480, GROUND_Y, 1290, 1880, 120, "cusumbo"],
					[2480, GROUND_Y, 2310, 2810, 110, "rana"],
					[3090, GROUND_Y, 3025, 3105, 80, "cusumbo"]
				],
				"goal_x": 3450
			}
		3:
			return {
				"ground_segments": [[0, 820], [980, 1680], [1840, 2560], [2720, 3600]],
				"cafetales": [[280, 90], [1050, 112], [1900, 98]],
				"platforms": [
					[400, 455, 200], [640, 355, 180], [860, 470, 120],
					[1190, 430, 220], [1440, 330, 200], [1720, 450, 120],
					[2040, 440, 220], [2300, 340, 220], [2600, 450, 120],
					[2860, 430, 180]
				],
				"blocks": [
					[490, 325, "La palma de cera (Ceroxylon quindiuense) es el Árbol Nacional (Ley 61 de 1985)."],
					[1290, 295, "La tala de la palma de cera está prohibida por ley en Colombia."],
					[2410, 210, "El loro orejiamarillo depende de los bosques de niebla y palmares."]
				],
				"cherries": [
					[440, 405], [490, 405], [540, 405],
					[690, 305], [760, 305], [910, 415],
					[1240, 380], [1300, 380], [1360, 380],
					[1490, 280], [1560, 280], [1780, 395],
					[2090, 390], [2160, 390], [2350, 290],
					[2420, 290], [2660, 395], [2920, 380], [2980, 380]
				],
				"enemies": [
					[640, GROUND_Y, 440, 790, 105, "rana"],
					[1380, GROUND_Y, 1170, 1640, 125, "cusumbo"],
					[2240, GROUND_Y, 2010, 2520, 115, "armadillo"],
					[2920, GROUND_Y, 2760, 3080, 115, "rana"]
				],
				"goal_x": 3450
			}
		_:
			return {
				"ground_segments": [[0, 1050], [1190, 2080], [2230, 3600]],
				"cafetales": [[380, 86], [1260, 108], [2300, 96]],
				"platforms": [
					[520, 460, 220], [790, 385, 180], [1400, 450, 240],
					[1690, 365, 200], [2440, 455, 220], [2720, 370, 220]
				],
				"blocks": [
					[230, 415, "El PCC está inscrito por UNESCO (ID 1121) en 6 zonas discontinuas."],
					[620, 330, "Caldas, Quindío, Risaralda y Valle integran el bien original UNESCO."],
					[1510, 315, "El PCC tiene 47 municipios principales y 4 de amortiguamiento."],
					[2830, 240, "El Huila integra la Ley 2245 de 2022 (marco nacional, distinto a UNESCO)."]
				],
				"cherries": [
					[280, 520], [330, 520], [560, 410], [620, 410], [680, 410],
					[830, 335], [900, 335], [1120, 460],
					[1450, 400], [1520, 400], [1590, 400],
					[1740, 315], [1810, 315], [2155, 455],
					[2490, 405], [2560, 405], [2770, 320], [2840, 320]
				],
				"enemies": [
					[790, GROUND_Y, 520, 1000, 85, "armadillo"],
					[1690, GROUND_Y, 1380, 2020, 105, "cusumbo"],
					[2740, GROUND_Y, 2420, 3070, 95, "rana"]
				],
				"goal_x": 3450
			}
