extends CanvasLayer
## Panel "Gulungan Jurus": pemain menyusun kode perulangan (for / while / nested) lalu menjalankannya.

signal run_requested(cfg)
signal closed

const UI_THEME := preload("res://theme/theme_1/theme_1.tres")
const SimpleButton = preload("res://system/ui/simple_button.gd")
const UiUtil = preload("res://system/ui/ui_util.gd")

const ACTIONS := [
	{"key": "peti", "label": "Tebas Peti", "fn": "tebas_peti()"},
	{"key": "musuh", "label": "Serang Musuh", "fn": "serang_musuh()"},
]
const CONDS := [
	{"key": "ada_musuh", "label": "ada_musuh"},
	{"key": "ada_peti", "label": "ada_peti"},
	{"key": "true", "label": "True"},
	{"key": "chakra_gt3", "label": "chakra > 3"},
	{"key": "nyawa_gt2", "label": "nyawa > 2"},
]
const BREAKS := [
	{"key": "none", "label": "tidak ada", "code": ""},
	{"key": "nyawa_le2", "label": "nyawa <= 2", "code": "nyawa <= 2"},
	{"key": "chakra_le2", "label": "chakra <= 2", "code": "chakra <= 2"},
]

var root: Control
var tab_buttons := {}
var code_label: Label
var info_label: Label
var msg_label: Label
var n_minus: Control
var n_plus: Control
var n_label: Label
var action_btn: Control
var cond_btn: Control
var brk_btn: Control
var run_btn: Control

var allowed_types: Array = ["for"]
var allowed_conds: Array = []
var max_n: int = 6
var chakra: int = 10
var counts: Dictionary = {}
var perisai: int = 0

var type: String = "for"
var n: int = 3
var action_idx: int = 0
var cond_idx: int = 0
var brk_idx: int = 0


func _ready() -> void:
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	root = Control.new()
	root.theme = UI_THEME
	root.size = Vector2(320, 180)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.08, 0.88)
	dim.size = Vector2(320, 180)
	root.add_child(dim)

	var title := _label(Vector2(0, 3), Vector2(320, 14), 12)
	title.text = "GULUNGAN JURUS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1, 0.78, 0.4))
	root.add_child(title)

	var tab_defs := [["for", "FOR", 10], ["while", "WHILE", 84], ["nested", "NESTED", 158]]
	for d in tab_defs:
		var b := SimpleButton.new()
		b.text = d[1]
		b.position = Vector2(d[2], 19)
		b.size = Vector2(70, 16)
		var key: String = d[0]
		b.pressed.connect(func(): _set_type(key))
		root.add_child(b)
		b.font_size = 10
		tab_buttons[key] = b

	var code_bg := ColorRect.new()
	code_bg.color = Color(0.03, 0.05, 0.1, 0.95)
	code_bg.position = Vector2(8, 39)
	code_bg.size = Vector2(150, 84)
	root.add_child(code_bg)
	code_label = _label(Vector2(12, 42), Vector2(144, 78), 10)
	code_label.add_theme_color_override("font_color", Color(0.7, 1.0, 0.8))
	root.add_child(code_label)

	info_label = _label(Vector2(8, 126), Vector2(150, 24), 9)
	info_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	root.add_child(info_label)

	n_minus = _button("-", Vector2(164, 39), Vector2(26, 16))
	n_minus.pressed.connect(func(): _change_n(-1))
	n_label = _label(Vector2(192, 41), Vector2(90, 12), 10)
	n_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(n_label)
	n_plus = _button("+", Vector2(286, 39), Vector2(26, 16))
	n_plus.pressed.connect(func(): _change_n(1))

	action_btn = _button("", Vector2(164, 59), Vector2(148, 16))
	action_btn.pressed.connect(func():
		action_idx = (action_idx + 1) % ACTIONS.size()
		_refresh())
	cond_btn = _button("", Vector2(164, 79), Vector2(148, 16))
	cond_btn.pressed.connect(func():
		_next_cond()
		_refresh())
	brk_btn = _button("", Vector2(164, 99), Vector2(148, 16))
	brk_btn.pressed.connect(func():
		brk_idx = (brk_idx + 1) % BREAKS.size()
		_refresh())

	msg_label = _label(Vector2(164, 118), Vector2(148, 30), 10)
	msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg_label.add_theme_color_override("font_color", Color(1.0, 0.5, 0.45))
	root.add_child(msg_label)

	run_btn = _button("JALANKAN", Vector2(52, 154), Vector2(100, 18))
	run_btn.pressed.connect(_on_run)
	var close_btn := _button("TUTUP (Esc)", Vector2(168, 154), Vector2(100, 18))
	close_btn.pressed.connect(close)


func _label(pos: Vector2, sz: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = pos
	l.size = sz
	l.add_theme_font_size_override("font_size", font_size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _button(text: String, pos: Vector2, sz: Vector2) -> Control:
	var b := SimpleButton.new()
	b.text = text
	b.position = pos
	b.size = sz
	root.add_child(b)
	b.font_size = 9
	return b


## info: types, max_n, chakra, conds (daftar key), counts, perisai
func open(info: Dictionary) -> void:
	allowed_types = info.get("types", ["for"])
	allowed_conds = info.get("conds", [])
	max_n = int(info.get("max_n", 6))
	chakra = int(info.get("chakra", 10))
	counts = info.get("counts", {})
	perisai = int(info.get("perisai", 0))
	n = clampi(n, 1, max_n)
	if not allowed_types.has(type):
		type = allowed_types[0]
	if allowed_conds.size() > 0 and not _cond_allowed(CONDS[cond_idx]["key"]):
		_next_cond()
	msg_label.text = ""
	visible = true
	_refresh()
	Sfx.play("click")
	run_btn.grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause") and not event.is_echo():
		get_viewport().set_input_as_handled()
		close()


func _cond_allowed(key: String) -> bool:
	return allowed_conds.has(key)


func _next_cond() -> void:
	for i in CONDS.size():
		cond_idx = (cond_idx + 1) % CONDS.size()
		if _cond_allowed(CONDS[cond_idx]["key"]):
			return


func _set_type(t: String) -> void:
	if not allowed_types.has(t):
		return
	type = t
	msg_label.text = ""
	Sfx.play("click")
	_refresh()


func _change_n(delta: int) -> void:
	n = clampi(n + delta, 1, max_n)
	Sfx.play("tick")
	_refresh()


func _refresh() -> void:
	for key in tab_buttons:
		var b: Control = tab_buttons[key]
		var ok: bool = allowed_types.has(key)
		b.disabled = not ok
		b.text = key.to_upper() if ok else "TERKUNCI"
		b.modulate = Color(1, 1, 1) if key == type else Color(0.65, 0.65, 0.7)
	var uses_n: bool = type == "for" or type == "nested"
	var uses_cond: bool = type == "while" or type == "nested"
	n_minus.visible = uses_n
	n_plus.visible = uses_n
	n_label.visible = uses_n
	cond_btn.visible = uses_cond
	brk_btn.visible = uses_cond
	n_label.text = ("ronde = %d" if type == "nested" else "n = %d") % n
	action_btn.text = "Aksi: " + ACTIONS[action_idx]["label"]
	cond_btn.text = "Selama: " + CONDS[cond_idx]["label"]
	brk_btn.text = "Break jika: " + BREAKS[brk_idx]["label"]
	code_label.text = build_code()
	UiUtil.fit_label(code_label, 78.0, 10, 7)
	var target_text := "Hitung target di layar!"
	if counts.size() > 0:
		target_text = "Target: %d peti, %d musuh" % [counts.get("peti", 0), counts.get("musuh", 0)]
	var extra := ""
	if perisai > 0:
		extra = "  Perisai: %d" % perisai
	info_label.text = "Chakra: %d  Maks n: %d%s\n%s" % [chakra, max_n, extra, target_text]


func build_code() -> String:
	var act: String = ACTIONS[action_idx]["fn"]
	var cond: String = CONDS[cond_idx]["label"]
	var brk_code: String = BREAKS[brk_idx]["code"]
	var s := ""
	match type:
		"for":
			s = "for i in range(%d):\n    %s" % [n, act]
		"while":
			s = "while %s:\n" % cond
			if brk_code != "":
				s += "    if %s:\n        break\n" % brk_code
			s += "    %s" % act
		"nested":
			s = "for ronde in range(%d):\n    while %s:\n" % [n, cond]
			if brk_code != "":
				s += "        if %s:\n            break\n" % brk_code
			s += "        %s" % act
	return s


func _on_run() -> void:
	if chakra < 1:
		msg_label.text = "Chakra habis! Tunggu chakra pulih atau ambil kristal."
		Sfx.play("wrong")
		return
	var cfg := {
		"type": type,
		"n": n,
		"action": ACTIONS[action_idx]["key"],
		"cond": CONDS[cond_idx]["key"],
		"cond_label": CONDS[cond_idx]["label"],
		"brk": BREAKS[brk_idx]["key"],
		"code": build_code(),
	}
	visible = false
	run_requested.emit(cfg)
	closed.emit()
