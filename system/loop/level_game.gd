extends Node2D
## Game Session: satu level Ninja Loop Dojo. Seluruh arena dibangun lewat kode.
## Level 1 = FOR, Level 2 = WHILE + break, Level 3 = Nested loop (boss).

signal level_won(result)
signal level_lost(result)
signal restart_requested
signal level_select_requested

const FX = preload("res://system/loop/loop_fx.gd")
const PlayerScript = preload("res://system/loop/loop_player.gd")
const EnemyScript = preload("res://system/loop/loop_enemy.gd")
const CrateScript = preload("res://system/loop/loop_crate.gd")
const PickupScript = preload("res://system/loop/pickup.gd")
const GateScript = preload("res://system/loop/gate.gd")
const HudScript = preload("res://system/loop/hud.gd")
const JurusPanelScript = preload("res://system/loop/jurus_panel.gd")
const PAUSE_SCENE = preload("res://system/ui/pause_menu.tscn")
const GRASS_TEX = preload("res://content/destroyable/grass.png")

const TILE := 16
const COLS := 26
const ROWS := 15
const ARENA_SIZE := Vector2(416, 240)
const PLAYER_START := Vector2(208, 196)
const GATE_POS := Vector2(208, 22)
const CHAKRA_REGEN := 0.8
const MAX_WHILE_ITER := 60
const TOTAL_WAVES := 3
const BOSS_HP := 12
const BOSS_ROUND_HP := 4
const ALL_CONDS := ["ada_musuh", "ada_peti", "true", "chakra_gt3", "nyawa_gt2"]

## Diisi oleh Main sebelum scene ditambahkan
var level_id: int = 1

var data: Dictionary = {}
var session: Dictionary = {}
var boosters: Dictionary = {}
var floor_a: Color
var floor_b: Color
var wall_col: Color
var wall_edge: Color
var tufts: Array = []
var rocks: Array = []

var actors: Node2D
var player
var hud
var panel
var gate
var pause_menu
var cam: Camera2D
var music: AudioStreamPlayer

var chakra: float = 10.0
var max_chakra: int = 10
var started: bool = false
var level_done: bool = false
var overlay_open: bool = false
var running_jurus: bool = false
var pending_cfg: Dictionary = {}
var gate_opened: bool = false
var check_t: float = 0.0

# Level 1 (jumlah awal)
var total_crates: int = 0
var total_pigs: int = 0
# Level 2
var wave: int = 0
var wave_active: bool = false
var wave_transition: bool = false
var spawn_points: Array = []
# Level 3
var boss
var boss_round: int = 0
var boss_round_active: bool = false


func _ready() -> void:
	data = GameState.level_data(level_id)
	floor_a = Color.html(data["lantai_a"])
	floor_b = Color.html(data["lantai_b"])
	wall_col = Color.html(data["tembok"])
	wall_edge = Color.html(data["tembok_tepi"])
	boosters = GameState.consume_level_start()
	max_chakra = GameState.max_chakra
	chakra = float(max_chakra)
	session = {
		"koin": 0, "xp": 0, "gulungan": 0, "kristal": 0,
		"lives_lost": 0, "kills": 0, "crates": 0, "curse": false, "loops": 0,
		"start_lives": GameState.start_lives(),
	}

	_build_background()
	_build_walls()
	_build_camera()
	actors = Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	_build_player()

	gate = GateScript.new()
	gate.position = GATE_POS
	add_child(gate)
	gate.entered.connect(_on_gate_entered)

	match level_id:
		1:
			_build_level1()
		2:
			_build_level2()
		_:
			_build_level3()

	hud = HudScript.new()
	add_child(hud)
	hud.jurus_pressed.connect(open_panel)
	hud.story_closed.connect(_on_story_closed)

	panel = JurusPanelScript.new()
	add_child(panel)
	panel.run_requested.connect(func(cfg): pending_cfg = cfg)
	panel.closed.connect(_on_panel_closed)

	pause_menu = PAUSE_SCENE.instantiate()
	add_child(pause_menu)
	pause_menu.restart_requested.connect(func(): restart_requested.emit())
	pause_menu.quit_to_menu_requested.connect(func(): level_select_requested.emit())

	_build_touch()

	music = AudioStreamPlayer.new()
	music.bus = "Music"
	music.stream = load(data["musik"])
	add_child(music)
	music.play()

	_refresh_hud()
	overlay_open = true
	pause_menu.enabled = false
	get_tree().paused = true
	var body: String = data["cerita"] + "\n\nTUJUAN: " + data["tujuan"]
	hud.show_story("LEVEL %d: %s" % [level_id, data["nama"]], body, "MULAI")


func _wait(t: float) -> void:
	await get_tree().create_timer(t, false).timeout


# ------------------------------------------------------------------ Membangun

func _build_background() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = level_id * 7919
	for i in 30:
		var p := Vector2(rng.randf_range(24, 380), rng.randf_range(24, 210))
		if p.distance_to(PLAYER_START) > 30.0:
			tufts.append(p)
	var bg := Node2D.new()
	bg.z_index = -10
	bg.draw.connect(_draw_bg.bind(bg))
	add_child(bg)


func _draw_bg(bg: Node2D) -> void:
	bg.draw_rect(Rect2(Vector2.ZERO, ARENA_SIZE), wall_col)
	for x in range(0, int(ARENA_SIZE.x), TILE):
		bg.draw_line(Vector2(x, 0), Vector2(x, TILE), wall_edge.darkened(0.4), 1.0)
		bg.draw_line(Vector2(x, ARENA_SIZE.y - TILE), Vector2(x, ARENA_SIZE.y), wall_edge.darkened(0.4), 1.0)
	for cx in range(1, COLS - 1):
		for cy in range(1, ROWS - 1):
			var c: Color = floor_a if (cx + cy) % 2 == 0 else floor_b
			bg.draw_rect(Rect2(cx * TILE, cy * TILE, TILE, TILE), c)
	bg.draw_rect(Rect2(TILE - 1, TILE - 1, ARENA_SIZE.x - 2 * TILE + 2, ARENA_SIZE.y - 2 * TILE + 2), wall_edge, false, 1.0)
	var tint := Color(1, 1, 1)
	if level_id == 2:
		tint = Color(0.7, 0.9, 0.9)
	elif level_id == 3:
		tint = Color(0.8, 0.7, 1.0)
	for t in tufts:
		bg.draw_texture(GRASS_TEX, t, tint)
	for r in rocks:
		var rect: Rect2 = r
		bg.draw_rect(Rect2(rect.position + Vector2(1, 2), rect.size), Color(0, 0, 0, 0.3))
		bg.draw_rect(rect, wall_col.lightened(0.15))
		bg.draw_rect(rect, wall_edge, false, 1.0)
		bg.draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2(rect.size.x - 6, 3)), wall_edge.lightened(0.2))


func _build_walls() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var rects := [
		Rect2(0, 0, ARENA_SIZE.x, TILE),
		Rect2(0, ARENA_SIZE.y - TILE, ARENA_SIZE.x, TILE),
		Rect2(0, 0, TILE, ARENA_SIZE.y),
		Rect2(ARENA_SIZE.x - TILE, 0, TILE, ARENA_SIZE.y),
	]
	for r in rects:
		var rect: Rect2 = r
		var shape := CollisionShape2D.new()
		var rs := RectangleShape2D.new()
		rs.size = rect.size
		shape.shape = rs
		shape.position = rect.position + rect.size / 2.0
		body.add_child(shape)


func _add_rock(rect: Rect2) -> void:
	rocks.append(rect)
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = rect.size
	shape.shape = rs
	shape.position = rect.position + rect.size / 2.0
	body.add_child(shape)
	add_child(body)


func _build_camera() -> void:
	cam = Camera2D.new()
	cam.position = ARENA_SIZE / 2.0
	cam.zoom = Vector2(0.75, 0.75)
	add_child(cam)
	cam.make_current()
	RenderingServer.set_default_clear_color(wall_col)


func _build_player() -> void:
	player = PlayerScript.new()
	player.position = PLAYER_START
	player.lives = GameState.start_lives()
	player.max_lives = player.lives
	player.damage = 2 if boosters["ganda"] else 1
	player.weapon_tex = load(data["senjata"])
	actors.add_child(player)
	player.hurt.connect(_on_player_hurt)
	player.died.connect(_on_player_died)


func _build_touch() -> void:
	if not DisplayServer.is_touchscreen_available():
		return
	var layer := CanvasLayer.new()
	layer.layer = 9
	add_child(layer)
	# Koordinat dalam satuan layar virtual 320x180
	_touch_button(layer, "move_up", Vector2(26, 108), 22, "^")
	_touch_button(layer, "move_left", Vector2(4, 131), 22, "<")
	_touch_button(layer, "move_right", Vector2(48, 131), 22, ">")
	_touch_button(layer, "move_down", Vector2(26, 154), 22, "v")
	_touch_button(layer, "attack", Vector2(286, 134), 30, "TEBAS")


func _touch_button(layer: CanvasLayer, action: String, pos: Vector2, size_u: int, text: String) -> void:
	var size_px: int = size_u * 4
	var img := Image.create(size_px, size_px, false, Image.FORMAT_RGBA8)
	var center := Vector2(size_px / 2.0, size_px / 2.0)
	var rad: float = size_px / 2.0 - 2.0
	for x in size_px:
		for y in size_px:
			var d: float = Vector2(x, y).distance_to(center)
			if d <= rad:
				img.set_pixel(x, y, Color(0.1, 0.12, 0.18, 0.55) if d < rad - 3.0 else Color(1, 1, 1, 0.6))
	var b := TouchScreenButton.new()
	b.texture_normal = ImageTexture.create_from_image(img)
	b.action = action
	b.position = pos
	b.scale = Vector2(0.25, 0.25)
	layer.add_child(b)
	var l := Label.new()
	l.theme = HudScript.UI_THEME
	l.text = text
	l.add_theme_font_size_override("font_size", 9)
	l.size = Vector2(size_u, size_u)
	l.position = pos
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(l)


# -------------------------------------------------------------------- Level 1

func _build_level1() -> void:
	var xs := [104, 144, 184, 224, 264]
	var contents := ["gulungan", "koin", "koin", "kristal", "koin"]
	for i in 5:
		_spawn_crate(Vector2(xs[i], 88), contents[i])
	total_crates = 5
	for p in [Vector2(60, 150), Vector2(352, 150), Vector2(340, 56), Vector2(70, 56)]:
		_spawn_pig(p, 2, 32.0, 80.0, false)
	total_pigs = 4
	for r in [Rect2(48, 100, 16, 16), Rect2(352, 100, 16, 16), Rect2(160, 152, 16, 16), Rect2(240, 152, 16, 16)]:
		_add_rock(r)


# -------------------------------------------------------------------- Level 2

func _build_level2() -> void:
	spawn_points = [Vector2(48, 56), Vector2(368, 56), Vector2(48, 190), Vector2(368, 190)]
	for r in [Rect2(100, 84, 16, 16), Rect2(300, 84, 16, 16), Rect2(200, 128, 16, 16)]:
		_add_rock(r)
	var cp := [Vector2(150, 100), Vector2(266, 100), Vector2(120, 170), Vector2(296, 170)]
	var cc := ["kristal", "koin", "gulungan", "koin"]
	for i in 4:
		_spawn_crate(cp[i], cc[i])
	for p in [Vector2(90, 120), Vector2(326, 120), Vector2(150, 150), Vector2(266, 150), Vector2(208, 96), Vector2(60, 170)]:
		_spawn_spike(p)
	_spawn_shuriken(Vector2(120, 52), Vector2(300, 52))
	_spawn_shuriken(Vector2(380, 100), Vector2(380, 180))


# -------------------------------------------------------------------- Level 3

func _build_level3() -> void:
	spawn_points = [Vector2(48, 60), Vector2(368, 60), Vector2(48, 190), Vector2(368, 190)]
	for r in [Rect2(80, 100, 16, 16), Rect2(320, 100, 16, 16), Rect2(80, 160, 16, 16), Rect2(320, 160, 16, 16)]:
		_add_rock(r)
	_spawn_crate(Vector2(150, 190), "kristal")
	_spawn_crate(Vector2(266, 190), "koin")
	for p in [Vector2(130, 130), Vector2(286, 130), Vector2(208, 160), Vector2(208, 60)]:
		_spawn_spike(p)
	boss = EnemyScript.new()
	boss.configure(player, BOSS_HP, 26.0, 999.0, true, true)
	boss.position = Vector2(208, 84)
	actors.add_child(boss)
	boss.killed.connect(_on_enemy_killed)
	boss.hp_changed.connect(_on_boss_hp)


# ------------------------------------------------------------- Pembuat objek

func _spawn_crate(pos: Vector2, content: String) -> void:
	var c = CrateScript.new()
	c.content = content
	c.position = pos
	actors.add_child(c)
	c.destroyed.connect(_on_crate_destroyed)


func _spawn_pig(pos: Vector2, hp: int, spd: float, aggro: float, always: bool):
	var e = EnemyScript.new()
	e.configure(player, hp, spd, aggro, always, false)
	e.position = pos
	actors.add_child(e)
	e.killed.connect(_on_enemy_killed)
	return e


func _spawn_spike(pos: Vector2) -> void:
	var trap := SpikeTrap.new()
	var d := ResourceDamage.new()
	d.amount = 1
	d.push_force = 140
	trap.damage = d
	trap.position = pos
	actors.add_child(trap)


func _spawn_shuriken(a: Vector2, b: Vector2) -> void:
	var s := PatrolShuriken.new()
	var d := ResourceDamage.new()
	d.amount = 1
	d.push_force = 150
	s.damage = d
	actors.add_child(s)
	s.start_patrol(a, b)


func _drop(pos: Vector2, kind: String) -> void:
	var p = PickupScript.new()
	p.kind = kind
	p.position = pos
	actors.add_child(p)
	var dest := pos + Vector2(randf_range(-14, 14), randf_range(-4, 12))
	dest.x = clampf(dest.x, 24.0, ARENA_SIZE.x - 24.0)
	dest.y = clampf(dest.y, 28.0, ARENA_SIZE.y - 24.0)
	var tw := p.create_tween()
	tw.tween_property(p, "position", dest, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


# ------------------------------------------------------------------ Kejadian

func _on_crate_destroyed(c) -> void:
	session["crates"] += 1
	_gain_xp(2, c.global_position)
	var kind: String = c.content
	if kind == "":
		kind = "koin"
	_drop(c.global_position, kind)
	if randf() < 0.5:
		_drop(c.global_position, "koin")


func _on_enemy_killed(e) -> void:
	session["kills"] += 1
	var pos: Vector2 = e.global_position
	if e.is_boss:
		_gain_xp(60, pos)
		for i in 5:
			_drop(pos, "koin")
		_drop(pos, "gulungan")
		_drop(pos, "kristal")
		hud.banner("Raja Babi Infinite kalah!", 3.0, Color(0.6, 1.0, 0.7))
		await _wait(1.5)
		_win()
		return
	_gain_xp(5, pos)
	if randf() < 0.75:
		_drop(pos, "koin")
	if randf() < 0.3:
		_drop(pos, "kristal")


func _gain_xp(n: int, pos: Vector2) -> void:
	GameState.add_xp(n)
	session["xp"] += n
	FX.popup(actors, pos + Vector2(0, -6), "+%d XP" % n, Color(0.6, 1.0, 0.7))


func _on_player_hurt(amount: int) -> void:
	session["lives_lost"] += amount
	_refresh_hud()
	var tw := create_tween()
	tw.tween_property(cam, "offset", Vector2(2, -1), 0.04)
	tw.tween_property(cam, "offset", Vector2(-2, 1), 0.04)
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.04)


func _on_player_died() -> void:
	if level_done:
		return
	level_done = true
	_refresh_hud()
	hud.banner("Kamu kalah...", 3.0, Color(1.0, 0.4, 0.4))
	Sfx.play("lose")
	music.stop()
	await _wait(1.4)
	level_lost.emit(_result())


func _win() -> void:
	if level_done:
		return
	level_done = true
	player.input_enabled = false
	_gain_xp(40, player.global_position)
	GameState.unlocked_level = maxi(GameState.unlocked_level, mini(level_id + 1, GameState.LEVELS.size()))
	GameState.save_game()
	Sfx.play("win")
	hud.banner("LEVEL SELESAI!", 3.0, Color(0.6, 1.0, 0.7))
	await _wait(1.2)
	level_won.emit(_result())


func _result() -> Dictionary:
	var r: Dictionary = session.duplicate()
	r["level_id"] = level_id
	r["lives_left"] = player.lives
	return r


func _on_gate_entered() -> void:
	_win()


func _open_gate() -> void:
	if gate_opened:
		return
	gate_opened = true
	gate.set_open(true)
	Sfx.play("gate_open")
	hud.banner("Gerbang terbuka! Masuk lewat atas.", 3.0, Color(0.6, 1.0, 0.7))


func _on_story_closed() -> void:
	get_tree().paused = false
	pause_menu.enabled = true
	await _wait(0.2)
	overlay_open = false
	player.input_enabled = true
	started = true
	if level_id == 2:
		_start_wave(1)
	elif level_id == 3:
		_start_boss_round(1)


# --------------------------------------------------------- Level 2: gelombang

func _start_wave(w: int) -> void:
	wave = w
	wave_active = true
	wave_transition = false
	var cnt: int = randi_range(3, 5) + (w - 1)
	hud.banner("Gelombang %d / %d!" % [w, TOTAL_WAVES], 2.0, Color(1.0, 0.7, 0.4))
	Sfx.play("alarm")
	for i in cnt:
		if level_done:
			return
		var sp: Vector2 = spawn_points[i % spawn_points.size()] + Vector2(randf_range(-8, 8), randf_range(-8, 8))
		FX.burst(actors, sp + Vector2(0, -5), Color(0.8, 0.4, 1.0), 10)
		_spawn_pig(sp, 2, 42.0, 999.0, true)
		await _wait(0.15)


# ------------------------------------------------------------ Level 3: bos

func _start_boss_round(r: int) -> void:
	if level_done or boss == null or boss.dead:
		return
	boss_round = r
	boss.vulnerable = false
	boss_round_active = true
	var cnt: int = randi_range(3, 5)
	hud.banner("RONDE %d / 3!" % r, 2.0, Color(1.0, 0.7, 0.4))
	Sfx.play("alarm")
	for i in cnt:
		if level_done:
			return
		var sp: Vector2 = spawn_points[i % spawn_points.size()] + Vector2(randf_range(-8, 8), randf_range(-8, 8))
		FX.burst(actors, sp + Vector2(0, -5), Color(0.8, 0.4, 1.0), 10)
		_spawn_pig(sp, 2, 40.0, 999.0, true)
		await _wait(0.15)


func _on_boss_hp(e) -> void:
	var threshold: int = BOSS_HP - BOSS_ROUND_HP * boss_round
	if e.hp > 0 and e.hp <= threshold and boss_round_active:
		e.vulnerable = false
		boss_round_active = false
		hud.banner("Segel kembali! Ronde %d selesai." % boss_round, 2.5, Color(0.5, 0.9, 1.0))
		Sfx.play("shield")
		if boss_round < 3:
			var next_round := boss_round + 1
			await _wait(3.0)
			_start_boss_round(next_round)


# ------------------------------------------------------------------ Per frame

func _process(delta: float) -> void:
	if level_done:
		return
	chakra = minf(chakra + CHAKRA_REGEN * delta, float(max_chakra))
	hud.set_chakra(chakra, max_chakra)
	_collect_pickups()
	check_t -= delta
	if check_t <= 0.0:
		check_t = 0.25
		if started:
			_check_progress()
		_refresh_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jurus") and not event.is_echo():
		open_panel()


func _collect_pickups() -> void:
	for n in get_tree().get_nodes_in_group("pickup"):
		var p = n
		if is_instance_valid(p) and p.global_position.distance_to(player.global_position) < 11.0:
			_collect(p)


func _collect(p) -> void:
	var kind: String = p.kind
	var pos: Vector2 = p.global_position
	p.remove_from_group("pickup")
	p.queue_free()
	GameState.add_item(kind, 1)
	session[kind] += 1
	match kind:
		"koin":
			Sfx.play("coin")
			FX.popup(actors, pos, "+1 Koin", Color(1.0, 0.85, 0.3))
		"gulungan":
			Sfx.play("gulungan")
			FX.popup(actors, pos, "+1 Gulungan", Color(1.0, 0.9, 0.7))
		"kristal":
			Sfx.play("kristal")
			chakra = minf(chakra + 3.0, float(max_chakra))
			FX.popup(actors, pos, "+3 Chakra", Color(0.5, 0.9, 1.0))


func _check_progress() -> void:
	match level_id:
		1:
			if not gate_opened and _count("crate") == 0 and _count("enemy") == 0:
				_open_gate()
		2:
			if wave_active and not wave_transition and _count("enemy") == 0:
				wave_transition = true
				if wave < TOTAL_WAVES:
					hud.banner("Gelombang %d selesai!" % wave, 2.0, Color(0.6, 1.0, 0.7))
					var next_wave := wave + 1
					await _wait(2.5)
					_start_wave(next_wave)
				else:
					wave_active = false
					_open_gate()
		3:
			if boss_round_active and boss != null and not boss.dead and not boss.vulnerable:
				if _count("enemy") <= 1:
					boss.vulnerable = true
					hud.banner("Segel pecah! Serang Raja Babi!", 2.5, Color(1.0, 0.9, 0.5))
					Sfx.play("break")


func _count(group: String) -> int:
	return get_tree().get_nodes_in_group(group).size()


func _refresh_hud() -> void:
	hud.set_lives(player.lives, player.max_lives)
	hud.set_stats(GameState.koin, GameState.xp, GameState.gulungan, GameState.kristal, GameState.rank_name())
	hud.set_objective(_objective_text())


func _objective_text() -> String:
	var t: String = "LEVEL %d: %s\n" % [level_id, data["nama"]]
	match level_id:
		1:
			t += "Peti %d/%d   Babi %d/%d" % [total_crates - _count("crate"), total_crates, total_pigs - _count("enemy"), total_pigs]
			if gate_opened:
				t += "\nMasuk gerbang!"
		2:
			t += "Gelombang %d/%d" % [maxi(wave, 1), TOTAL_WAVES]
			if boosters["mata"]:
				t += "\nMusuh: %d" % _count("enemy")
			else:
				t += "\nMusuh: ?"
			if gate_opened:
				t += "\nMasuk gerbang!"
		_:
			if boss != null and not boss.dead:
				t += "Ronde %d/3   Bos HP %d/%d" % [maxi(boss_round, 1), boss.hp, BOSS_HP]
				t += "\nSegel aktif" if not boss.vulnerable else "\nSegel PECAH!"
			else:
				t += "Bos kalah!"
	return t


# --------------------------------------------------------------- Panel jurus

func open_panel() -> void:
	if overlay_open or running_jurus or level_done or not started or player.dead:
		return
	if get_tree().paused:
		return
	overlay_open = true
	get_tree().paused = true
	pause_menu.enabled = false
	player.input_enabled = false
	var conds: Array = []
	if level_id >= 2:
		conds = ALL_CONDS
	var counts := {}
	if boosters["mata"]:
		counts = {"peti": _count("crate"), "musuh": _targetable_enemy_count()}
	panel.open({
		"types": data["tipe"],
		"conds": conds,
		"max_n": GameState.max_loop_n(),
		"chakra": int(chakra),
		"perisai": GameState.booster_perisai,
		"counts": counts,
	})


func _on_panel_closed() -> void:
	get_tree().paused = false
	pause_menu.enabled = true
	overlay_open = false
	if pending_cfg.size() > 0:
		var c: Dictionary = pending_cfg
		pending_cfg = {}
		run_jurus(c)
		return
	await _wait(0.2)
	if not level_done and not running_jurus and not overlay_open:
		player.input_enabled = true


# ------------------------------------------------------ Eksekusi jurus (loop)

func run_jurus(cfg: Dictionary) -> void:
	if running_jurus:
		return
	running_jurus = true
	player.auto_mode = true
	player.input_enabled = false
	session["loops"] += 1
	Sfx.play("jurus_start")
	hud.set_code(cfg["code"], "Jurus dimulai...")
	match cfg["type"]:
		"for":
			await _run_for(cfg)
		"while":
			await _inner_while(cfg, "")
		"nested":
			await _run_nested(cfg)
	if not level_done:
		hud.set_loop_info("Jurus selesai.")
	player.auto_mode = false
	player.auto_active = false
	running_jurus = false
	if not level_done and not player.dead:
		player.input_enabled = true
	await _wait(1.0)
	if not running_jurus:
		hud.clear_code()


func _jurus_alive() -> bool:
	return is_inside_tree() and not level_done and not player.dead


func _run_for(cfg: Dictionary) -> void:
	var n: int = cfg["n"]
	for i in range(n):
		if not _jurus_alive():
			return
		if not _spend_chakra():
			hud.banner("Chakra habis! Jurus berhenti.", 2.0, Color(1.0, 0.5, 0.4))
			return
		hud.set_loop_info("for i = %d  | iterasi %d dari %d" % [i, i + 1, n])
		await _do_action(cfg["action"])


func _run_nested(cfg: Dictionary) -> void:
	var outer: int = cfg["n"]
	for r in range(outer):
		if not _jurus_alive():
			return
		if not _spend_chakra():
			hud.banner("Chakra habis! Jurus berhenti.", 2.0, Color(1.0, 0.5, 0.4))
			return
		hud.set_loop_info("for ronde = %d  | ronde %d dari %d" % [r, r + 1, outer])
		await _wait_round_start()
		if not _jurus_alive():
			return
		var res: int = await _inner_while(cfg, "[ronde %d] " % (r + 1))
		if res == 2:
			return


## 0 = selesai normal, 1 = berhenti karena break, 2 = dibatalkan/dikutuk
func _inner_while(cfg: Dictionary, prefix: String) -> int:
	var iter := 0
	while _eval_cond(cfg["cond"]):
		if not _jurus_alive():
			return 2
		if _eval_break(cfg["brk"]):
			hud.banner("break! Perulangan dihentikan.", 2.0, Color(0.6, 1.0, 0.7))
			Sfx.play("break")
			return 1
		if iter >= MAX_WHILE_ITER:
			hud.banner("Batas aman iterasi tercapai.", 2.0)
			return 2
		if not _spend_chakra():
			await _infinite_curse()
			return 2
		iter += 1
		hud.set_loop_info("%swhile %s  | iterasi %d" % [prefix, cfg["cond_label"], iter])
		await _do_action(cfg["action"])
	return 0


func _wait_round_start() -> void:
	if level_id != 3:
		return
	var t := 0.0
	while t < 6.0 and _jurus_alive():
		if boss == null or boss.dead:
			return
		if boss_round_active and _targetable_enemy_count() > 0:
			return
		await _wait(0.1)
		t += 0.1


func _do_action(action: String) -> void:
	var group := "crate" if action == "peti" else "enemy"
	var target = _nearest_target(group)
	if target == null:
		Sfx.play("empty")
		FX.popup(actors, player.global_position, "iterasi kosong!", Color(1.0, 0.6, 0.5))
		await _wait(0.35)
		return
	var to: Vector2 = target.global_position - player.global_position
	player.auto_move_to(target.global_position - to.normalized() * 13.0)
	await player.arrived
	if not _jurus_alive():
		return
	if is_instance_valid(target):
		player.jurus_strike(target, player.damage * 2)
	await _wait(0.3)


func _nearest_target(group: String):
	var best = null
	var best_d := 1.0e9
	for n in get_tree().get_nodes_in_group(group):
		var node = n
		if not is_instance_valid(node):
			continue
		if group == "enemy" and not node.can_be_targeted():
			continue
		var d: float = node.global_position.distance_to(player.global_position)
		if d < best_d:
			best_d = d
			best = node
	return best


func _targetable_enemy_count() -> int:
	var c := 0
	for e in get_tree().get_nodes_in_group("enemy"):
		var en = e
		if is_instance_valid(en) and en.can_be_targeted():
			c += 1
	return c


func _eval_cond(key: String) -> bool:
	match key:
		"ada_musuh":
			return _targetable_enemy_count() > 0
		"ada_peti":
			return _count("crate") > 0
		"true":
			return true
		"chakra_gt3":
			return chakra > 3.0
		"nyawa_gt2":
			return player.lives > 2
	return false


func _eval_break(key: String) -> bool:
	match key:
		"nyawa_le2":
			return player.lives <= 2
		"chakra_le2":
			return chakra <= 2.0
	return false


func _spend_chakra() -> bool:
	if chakra < 1.0:
		return false
	chakra -= 1.0
	Sfx.play("tick")
	hud.set_chakra(chakra, max_chakra)
	return true


func _infinite_curse() -> void:
	if GameState.use_perisai():
		hud.banner("Perisai Break menghentikan infinite loop!", 2.5, Color(0.5, 1.0, 0.7))
		Sfx.play("break")
		return
	session["curse"] = true
	hud.banner("KUTUKAN INFINITE LOOP! Syaratnya tak pernah salah.", 3.0, Color(1.0, 0.4, 0.4))
	Sfx.play("alarm")
	player.curse()
	await _wait(1.0)
