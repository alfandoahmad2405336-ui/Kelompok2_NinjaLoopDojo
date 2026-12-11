extends CanvasLayer
## HUD game: nyawa, chakra, koin/XP/item, tujuan, kode jurus yang sedang berjalan, banner, cerita.
## Layar virtual 320x180 diperbesar 4x (sama seperti menu lain).

signal jurus_pressed
signal story_closed

const UI_THEME := preload("res://theme/theme_1/theme_1.tres")
const SimpleButton = preload("res://system/ui/simple_button.gd")
const UiUtil = preload("res://system/ui/ui_util.gd")
const CHAKRA_W := 68.0


class HeartRow extends Control:
	const HEART_TEX := preload("res://content/ui/heart.png")
	var lives: int = 0
	var max_lives: int = 0

	func set_values(l: int, m: int) -> void:
		lives = l
		max_lives = m
		custom_minimum_size = Vector2(m * 13, 16)
		queue_redraw()

	func _draw() -> void:
		for i in max_lives:
			var frame := 4 if i < lives else 0
			draw_texture_rect_region(HEART_TEX, Rect2(i * 13, 0, 16, 16), Rect2(frame * 16, 0, 16, 16))


var root: Control
var heart_row: HeartRow
var stats_label: Label
var chakra_fill: ColorRect
var chakra_label: Label
var objective_label: Label
var code_bg: ColorRect
var code_label: Label
var info_label: Label
var banner_label: Label
var jurus_button: Control
var banner_tween: Tween
var story_layer: Control


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.theme = UI_THEME
	root.size = Vector2(320, 180)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	heart_row = HeartRow.new()
	heart_row.position = Vector2(3, 2)
	heart_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(heart_row)

	stats_label = _make_label(Vector2(3, 19), Vector2(200, 10), 8)
	root.add_child(stats_label)

	var bar_bg := ColorRect.new()
	bar_bg.color = Color(0.05, 0.08, 0.15, 0.85)
	bar_bg.position = Vector2(3, 30)
	bar_bg.size = Vector2(CHAKRA_W + 2, 9)
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar_bg)
	chakra_fill = ColorRect.new()
	chakra_fill.color = Color(0.3, 0.7, 1.0)
	chakra_fill.position = Vector2(4, 31)
	chakra_fill.size = Vector2(CHAKRA_W, 7)
	chakra_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(chakra_fill)
	chakra_label = _make_label(Vector2(3, 29), Vector2(CHAKRA_W + 2, 10), 7)
	chakra_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(chakra_label)

	objective_label = _make_label(Vector2(150, 2), Vector2(167, 40), 8)
	objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(objective_label)

	jurus_button = SimpleButton.new()
	jurus_button.text = "JURUS [K]"
	jurus_button.position = Vector2(253, 44)
	jurus_button.size = Vector2(64, 16)
	jurus_button.focus_mode = Control.FOCUS_NONE
	jurus_button.add_theme_font_size_override("font_size", 9)
	jurus_button.pressed.connect(func(): jurus_pressed.emit())
	root.add_child(jurus_button)
	jurus_button.font_size = 9

	code_bg = ColorRect.new()
	code_bg.color = Color(0.03, 0.05, 0.1, 0.78)
	code_bg.position = Vector2(66, 100)
	code_bg.size = Vector2(188, 78)
	code_bg.visible = false
	code_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(code_bg)
	code_label = _make_label(Vector2(70, 102), Vector2(180, 60), 9)
	code_label.add_theme_color_override("font_color", Color(0.7, 1.0, 0.8))
	code_label.visible = false
	root.add_child(code_label)
	info_label = _make_label(Vector2(70, 164), Vector2(180, 12), 9)
	info_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	info_label.visible = false
	root.add_child(info_label)

	banner_label = _make_label(Vector2(0, 72), Vector2(320, 20), 12)
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.modulate.a = 0.0
	root.add_child(banner_label)


func _make_label(pos: Vector2, sz: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = pos
	l.size = sz
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_constant_override("outline_size", 2)
	l.add_theme_color_override("font_outline_color", Color(0.06, 0.08, 0.1))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func set_lives(lives: int, max_lives: int) -> void:
	heart_row.set_values(lives, max_lives)


func set_chakra(value: float, max_value: int) -> void:
	var ratio: float = clampf(value / float(max_value), 0.0, 1.0)
	chakra_fill.size.x = CHAKRA_W * ratio
	chakra_label.text = "CHAKRA %d/%d" % [int(value), max_value]
	chakra_fill.color = Color(0.3, 0.7, 1.0) if value >= 3.0 else Color(1.0, 0.45, 0.35)


func set_stats(koin: int, xp: int, gulungan: int, kristal: int, rank: String) -> void:
	stats_label.text = "Koin %d  XP %d (%s)  Gulungan %d  Kristal %d" % [koin, xp, rank, gulungan, kristal]


func set_objective(text: String) -> void:
	objective_label.text = text


func set_code(code: String, info: String) -> void:
	code_bg.visible = true
	code_label.visible = true
	info_label.visible = true
	code_label.text = code
	UiUtil.fit_label(code_label, 60.0, 9, 7)
	info_label.text = info


func set_loop_info(info: String) -> void:
	info_label.text = info


func clear_code() -> void:
	code_bg.visible = false
	code_label.visible = false
	info_label.visible = false


func banner(text: String, secs: float = 2.0, color: Color = Color(1, 0.9, 0.5)) -> void:
	banner_label.text = text
	banner_label.add_theme_color_override("font_color", color)
	banner_label.modulate.a = 1.0
	if banner_tween:
		banner_tween.kill()
	banner_tween = create_tween()
	banner_tween.tween_interval(secs)
	banner_tween.tween_property(banner_label, "modulate:a", 0.0, 0.5)


## Panel cerita / informasi. Game di-pause sampai pemain menekan tombol.
func show_story(title: String, body: String, button_text: String) -> void:
	if story_layer:
		story_layer.queue_free()
	story_layer = Control.new()
	story_layer.size = Vector2(320, 180)
	root.add_child(story_layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.78)
	dim.size = Vector2(320, 180)
	story_layer.add_child(dim)
	var panel := Panel.new()
	panel.position = Vector2(14, 8)
	panel.size = Vector2(292, 164)
	story_layer.add_child(panel)
	var t := _make_label(Vector2(0, 6), Vector2(292, 16), 12)
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(1, 0.78, 0.4))
	panel.add_child(t)
	var b := Label.new()
	b.position = Vector2(14, 26)
	b.size = Vector2(264, 104)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.text = body.replace("\n\n", "\n")
	panel.add_child(b)
	UiUtil.fit_label(b, 104.0, 10, 7)
	var btn := SimpleButton.new()
	btn.text = button_text
	btn.position = Vector2(96, 144)
	btn.size = Vector2(100, 15)
	panel.add_child(btn)
	btn.font_size = 10
	btn.pressed.connect(func():
		story_layer.queue_free()
		story_layer = null
		Sfx.play("click")
		story_closed.emit())
	btn.grab_focus()


func is_story_open() -> bool:
	return story_layer != null
