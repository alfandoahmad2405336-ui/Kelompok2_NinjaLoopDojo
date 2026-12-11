extends Control
## Layar About: nama, NIM, peran, dan foto tim pengembang.
## Ganti foto dengan foto asli (ukuran bebas, persegi lebih baik) di res://content/about/.

signal closed

const UI_THEME = preload("res://theme/theme_1/theme_1.tres")
const SimpleButton = preload("res://system/ui/simple_button.gd")
const UiUtil = preload("res://system/ui/ui_util.gd")
const MUSIC = preload("res://audio/music/theme_plain.ogg")

const TIM := [
	{"nama": "Alfando Ahmad Ghani", "nim": "NIM 240533603655", "peran": "Programmer", "foto": "res://content/about/alfando.png"},
	{"nama": "Amarul Roziqin", "nim": "NIM 240533607754", "peran": "UI/UX", "foto": "res://content/about/amarul.png"},
	{"nama": "Fadlilah Aditya Ahmad", "nim": "NIM 240533609382", "peran": "Artist", "foto": "res://content/about/fadlilah.png"},
]


func _ready() -> void:
	theme = UI_THEME
	size = Vector2(320, 180)

	var sky := ColorRect.new()
	sky.color = Color(0.0784314, 0.105882, 0.105882)
	sky.size = Vector2(320, 180)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sky)

	var title := Label.new()
	title.text = "TENTANG GAME"
	title.position = Vector2(0, 5)
	title.size = Vector2(320, 20)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1, 0.78, 0.4))
	title.add_theme_color_override("font_outline_color", Color(0.25, 0.07, 0.05))
	title.add_theme_constant_override("outline_size", 3)
	add_child(title)

	for i in TIM.size():
		_person(TIM[i], Vector2(30, 32 + i * 40))

	var back := SimpleButton.new()
	back.text = "Kembali"
	back.position = Vector2(120, 158)
	back.size = Vector2(80, 16)
	add_child(back)
	back.font_size = 11
	back.pressed.connect(func(): closed.emit())
	back.grab_focus()

	var music := AudioStreamPlayer.new()
	music.bus = "Music"
	music.stream = MUSIC
	add_child(music)
	music.play()


func _person(d: Dictionary, pos: Vector2) -> void:
	var frame := ColorRect.new()
	frame.color = Color(1, 0.78, 0.4)
	frame.position = pos
	frame.size = Vector2(34, 34)
	add_child(frame)
	var photo := TextureRect.new()
	photo.position = pos + Vector2(1, 1)
	photo.size = Vector2(32, 32)
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var path: String = d["foto"]
	if ResourceLoader.exists(path):
		photo.texture = load(path)
	add_child(photo)

	var nm := _text(d["nama"], pos + Vector2(42, 0), Vector2(250, 13), 11, Color(1, 1, 1))
	add_child(nm)
	var nim := _text(d["nim"], pos + Vector2(42, 15), Vector2(250, 11), 10, Color(0.8, 0.9, 0.8))
	add_child(nim)
	var role := _text("Sebagai " + str(d["peran"]), pos + Vector2(42, 26), Vector2(250, 11), 10, Color(1, 0.78, 0.4))
	add_child(role)


func _text(t: String, pos: Vector2, sz: Vector2, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = t
	l.position = pos
	l.size = sz
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.06, 0.08, 0.1))
	l.add_theme_constant_override("outline_size", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not event.is_echo():
		get_viewport().set_input_as_handled()
		closed.emit()
