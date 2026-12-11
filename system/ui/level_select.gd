extends Control
## Layar Pilih Level + Toko Sensei (in-game economy). Layar virtual 320x180.

signal level_chosen(id)
signal quit_to_menu_requested

const UI_THEME = preload("res://theme/theme_1/theme_1.tres")
const SimpleButton = preload("res://system/ui/simple_button.gd")
const MUSIC = preload("res://audio/music/theme_plain.ogg")
const UiUtil = preload("res://system/ui/ui_util.gd")

var cards: Array[Button] = []
var stats_label: Label
var stats_label2: Label
var shop_button: Control
var back_button: Control
var shop_layer: Control
var shop_msg: Label
var shop_info: Label
var card_box: HBoxContainer


func _ready() -> void:
	theme = UI_THEME
	size = Vector2(320, 180)

	var sky := ColorRect.new()
	sky.color = Color(0.0784314, 0.105882, 0.105882)
	sky.size = Vector2(320, 180)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sky)
	var ground := ColorRect.new()
	ground.color = Color(0.141176, 0.215686, 0.164706)
	ground.position = Vector2(0, 150)
	ground.size = Vector2(320, 30)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)

	var title := _label("PILIH LEVEL", Vector2(0, 4), Vector2(320, 24), 18)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1, 0.78, 0.4))
	title.add_theme_color_override("font_outline_color", Color(0.25, 0.07, 0.05))
	title.add_theme_constant_override("outline_size", 3)
	add_child(title)

	var fs_button := SimpleButton.new()
	fs_button.text = "Layar Penuh"
	fs_button.position = Vector2(244, 4)
	fs_button.size = Vector2(72, 14)
	fs_button.focus_mode = Control.FOCUS_NONE
	add_child(fs_button)
	fs_button.font_size = 8
	fs_button.pressed.connect(func(): GameState.toggle_fullscreen())

	stats_label = _label("", Vector2(0, 28), Vector2(320, 13), 10)
	stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(stats_label)
	stats_label2 = _label("", Vector2(0, 40), Vector2(320, 12), 9)
	stats_label2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_label2.add_theme_color_override("font_color", Color(0.75, 0.85, 0.75))
	add_child(stats_label2)

	card_box = HBoxContainer.new()
	card_box.position = Vector2(10, 55)
	card_box.size = Vector2(300, 80)
	card_box.add_theme_constant_override("separation", 6)
	add_child(card_box)
	for i in GameState.LEVELS.size():
		_build_card(i)

	shop_button = SimpleButton.new()
	shop_button.text = "Toko Sensei"
	shop_button.position = Vector2(50, 139)
	shop_button.size = Vector2(100, 16)
	add_child(shop_button)
	shop_button.font_size = 10
	shop_button.pressed.connect(_open_shop)

	back_button = SimpleButton.new()
	back_button.text = "Kembali"
	back_button.position = Vector2(170, 139)
	back_button.size = Vector2(100, 16)
	add_child(back_button)
	back_button.font_size = 10
	back_button.pressed.connect(func(): quit_to_menu_requested.emit())

	var hint := _label("Pilih level, atau beli booster di Toko Sensei", Vector2(0, 162), Vector2(320, 14), 9)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.75, 0.8, 0.75))
	add_child(hint)

	var music := AudioStreamPlayer.new()
	music.bus = "Music"
	music.stream = MUSIC
	add_child(music)
	music.play()

	_refresh()
	_focus_first()


func _label(text: String, pos: Vector2, sz: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = text
	l.position = pos
	l.size = sz
	l.add_theme_font_size_override("font_size", font_size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _build_card(i: int) -> void:
	var d: Dictionary = GameState.LEVELS[i]
	var id: int = d["id"]
	var unlocked: bool = id <= GameState.unlocked_level
	var card := Button.new()
	card.custom_minimum_size = Vector2(96, 80)
	card.focus_mode = Control.FOCUS_ALL
	card_box.add_child(card)
	card.add_theme_stylebox_override("focus", card.get_theme_stylebox("hover"))

	var l1 := _label("LEVEL %d" % id, Vector2(0, 5), Vector2(96, 13), 10)
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l1.add_theme_color_override("font_color", Color(1, 0.78, 0.4))
	card.add_child(l1)
	var l2 := _label(d["nama"], Vector2(6, 19), Vector2(84, 26), 10)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(l2)
	var l3 := _label(d["materi"], Vector2(6, 46), Vector2(84, 24), 9)
	l3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l3.add_theme_color_override("font_color", Color(0.6, 1.0, 0.7))
	card.add_child(l3)
	var stars: int = GameState.stars[i]
	var star_text: String = "Bintang: %d/3" % stars if unlocked else "TERKUNCI"
	var l4 := _label(star_text, Vector2(0, 65), Vector2(96, 12), 9)
	l4.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l4.add_theme_color_override("font_color", Color(1, 0.9, 0.4) if unlocked else Color(1, 0.5, 0.45))
	card.add_child(l4)

	card.disabled = not unlocked
	card.pressed.connect(func():
		Sfx.play("click")
		GameState.current_level = id
		level_chosen.emit(id))
	cards.append(card)


func _focus_first() -> void:
	for c in cards:
		if not c.disabled:
			c.grab_focus()
			return
	shop_button.grab_focus()


func _refresh() -> void:
	stats_label.text = "Koin %d   Gulungan %d   Kristal %d   XP %d (%s)" % [GameState.koin, GameState.gulungan, GameState.kristal, GameState.xp, GameState.rank_name()]
	stats_label2.text = "Nyawa awal %d   Chakra maks %d   Ganda %d   Perisai %d   Mata %d" % [GameState.start_lives(), GameState.max_chakra, GameState.booster_ganda, GameState.booster_perisai, GameState.booster_mata]
	if shop_info:
		shop_info.text = "Koin %d   Kristal %d   Gulungan %d   XP %d" % [GameState.koin, GameState.kristal, GameState.gulungan, GameState.xp]


# --------------------------------------------------------------- Toko Sensei

func _open_shop() -> void:
	if shop_layer:
		return
	Sfx.play("click")
	shop_layer = Control.new()
	shop_layer.size = Vector2(320, 180)
	add_child(shop_layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.8)
	dim.size = Vector2(320, 180)
	shop_layer.add_child(dim)
	var panel := Panel.new()
	panel.position = Vector2(30, 6)
	panel.size = Vector2(260, 168)
	shop_layer.add_child(panel)

	var t := _label("TOKO SENSEI", Vector2(0, 3), Vector2(260, 14), 12)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(1, 0.78, 0.4))
	panel.add_child(t)
	shop_info = _label("", Vector2(0, 18), Vector2(260, 12), 9)
	shop_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(shop_info)

	var items := [
		["hati", "Ramuan Hati (%d koin): +1 nyawa awal" % GameState.PRICE_HEART],
		["chakra", "%d Kristal jadi Chakra maks +1" % GameState.KRISTAL_PER_CHAKRA],
		["xp", "%d Gulungan jadi +%d XP" % [GameState.GULUNGAN_PER_XP, GameState.XP_PER_GULUNGAN_TRADE]],
		["ganda", "Jurus Ganda (%d koin): serangan 2x" % GameState.PRICE_GANDA],
		["perisai", "Perisai Break (%d koin): stop loop" % GameState.PRICE_PERISAI],
		["mata", "Mata Elang (%d koin): lihat target" % GameState.PRICE_MATA],
	]
	var y := 33.0
	var first: Control = null
	for it in items:
		var b := SimpleButton.new()
		b.text = it[1]
		b.position = Vector2(14, y)
		b.size = Vector2(232, 15)
		panel.add_child(b)
		b.font_size = 10
		var item_id: String = it[0]
		b.pressed.connect(func():
			shop_msg.text = GameState.buy(item_id)
			_refresh())
		if first == null:
			first = b
		y += 18.0
	shop_msg = _label("Pilih barang untuk dibeli.", Vector2(0, 143), Vector2(260, 12), 9)
	shop_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shop_msg.add_theme_color_override("font_color", Color(0.6, 1.0, 0.7))
	panel.add_child(shop_msg)
	var close := SimpleButton.new()
	close.text = "Tutup"
	close.position = Vector2(95, 153)
	close.size = Vector2(70, 13)
	panel.add_child(close)
	close.font_size = 9
	close.pressed.connect(_close_shop)
	_refresh()
	first.grab_focus()


func _close_shop() -> void:
	if shop_layer:
		shop_layer.queue_free()
		shop_layer = null
		shop_info = null
		shop_msg = null
	Sfx.play("click")
	_refresh()
	shop_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not event.is_echo():
		get_viewport().set_input_as_handled()
		if shop_layer:
			_close_shop()
		else:
			quit_to_menu_requested.emit()
