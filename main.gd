extends Node
## Pengatur alur layar: Judul -> Pilih Karakter -> Pilih Level -> Game Session -> End Session.
## Juga: About. Semua layar baru dibuat lewat kode (lihat folder system/ui dan system/loop).

const TITLE_SCENE := "res://content/menu/title_screen.tscn"
const SELECT_SCENE := "res://content/menu/character_select.tscn"
const LevelSelectScript = preload("res://system/ui/level_select.gd")
const AboutScript = preload("res://system/ui/about_screen.gd")
const EndScript = preload("res://system/ui/end_session.gd")
const LevelScript = preload("res://system/loop/level_game.gd")

var current_scene: Node = null


func _ready() -> void:
	show_title()


func show_title() -> void:
	launch(load(TITLE_SCENE).instantiate())


func show_character_select() -> void:
	launch(load(SELECT_SCENE).instantiate())


func show_level_select() -> void:
	launch(LevelSelectScript.new())


func show_about() -> void:
	launch(AboutScript.new())


func start_level(id: int) -> void:
	GameState.current_level = id
	var level = LevelScript.new()
	level.level_id = id
	launch(level)


func show_end(mode: String, result: Dictionary) -> void:
	var end = EndScript.new()
	end.mode = mode
	end.result = result
	launch(end)


func launch(scene: Node) -> void:
	get_tree().paused = false
	if current_scene:
		current_scene.queue_free()
		current_scene = null
	current_scene = scene
	add_child(scene)
	_connect_signals(scene)


func _connect(scene: Node, sig: String, callable: Callable) -> void:
	if scene.has_signal(sig):
		scene.connect(sig, callable)


func _connect_signals(s: Node) -> void:
	# Layar judul
	_connect(s, "character_select_requested", show_character_select)
	_connect(s, "about_requested", show_about)
	# Pilih karakter
	_connect(s, "start_game_requested", show_level_select)
	# Umum
	_connect(s, "quit_to_menu_requested", show_title)
	_connect(s, "closed", show_title)
	# Pilih level
	_connect(s, "level_chosen", start_level)
	# Game session
	_connect(s, "level_won", func(r): show_end("win", r))
	_connect(s, "level_lost", func(r): show_end("lose", r))
	_connect(s, "restart_requested", func(): start_level(GameState.current_level))
	_connect(s, "level_select_requested", show_level_select)
	# End session
	_connect(s, "retry_requested", func(): start_level(GameState.current_level))
	_connect(s, "next_level_requested", func(): start_level(mini(GameState.current_level + 1, GameState.LEVELS.size())))
