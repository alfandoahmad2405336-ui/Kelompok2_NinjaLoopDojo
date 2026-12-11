extends Control
## End Session: Ujian Sensei (kuis materi) lalu hasil Menang / Kalah.
## Diisi oleh Main sebelum ditambahkan: mode ("win" / "lose") dan result (dari level_game).

signal retry_requested
signal next_level_requested
signal level_select_requested
signal quit_to_menu_requested

const UI_THEME = preload("res://theme/theme_1/theme_1.tres")
const SimpleButton = preload("res://system/ui/simple_button.gd")
const UiUtil = preload("res://system/ui/ui_util.gd")
const LOSE_TIPS := [
	"Hitung jumlah target dulu sebelum memakai for.",
	"Pakai while saat jumlah musuh tidak diketahui.",
	"Kristal Chakra menjaga jurusmu tidak terhenti.",
	"Beli Ramuan Hati di Toko Sensei untuk nyawa tambahan.",
	"Aksi harus sesuai target: Tebas Peti untuk peti, Serang Musuh untuk babi.",
]

var mode: String = "win"
var result: Dictionary = {}
var quiz: Array = []
var q_index: int = 0
var correct_count: int = 0
var content: Control
var answered: bool = false
var quiz_xp: int = 0
var quiz_koin: int = 0


func _ready() -> void:
	theme = UI_THEME
	size = Vector2(320, 180)
	var bg := ColorRect.new()
	bg.size = Vector2(320, 180)
	bg.color = Color(0.08, 0.11, 0.11) if mode == "win" else Color(0.22, 0.04, 0.06)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	content = Control.new()
	content.size = Vector2(320, 180)
	add_child(content)
	if mode == "win":
		quiz = GameState.level_data(int(result["level_id"]))["quiz"]
		_show_question()
	else:
		_show_result()


func _clear() -> void:
	for c in content.get_children():
		c.queue_free()


func _label(text: String, pos: Vector2, sz: Vector2, font_size: int, color: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = text
	l.position = pos
	l.size = sz
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(l)
	return l


func _button(text: String, pos: Vector2, sz: Vector2) -> Control:
	var b := SimpleButton.new()
	b.text = text
	b.position = pos
	b.size = sz
	content.add_child(b)
	b.font_size = 10
	return b


# ------------------------------------------------------------ Ujian Sensei

func _show_question() -> void:
	_clear()
	answered = false
	var q: Dictionary = quiz[q_index]
	var t := _label("UJIAN SENSEI  (%d/%d)" % [q_index + 1, quiz.size()], Vector2(0, 2), Vector2(320, 14), 11, Color(1, 0.78, 0.4))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var box := ColorRect.new()
	box.color = Color(0.03, 0.05, 0.1, 0.9)
	box.position = Vector2(14, 15)
	box.size = Vector2(292, 70)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(box)
	var ql := _label(q["q"], Vector2(18, 17), Vector2(284, 66), 11, Color(0.7, 1.0, 0.8))
	UiUtil.fit_label(ql, 66.0, 11, 8)
	var feedback := _label("", Vector2(14, 138), Vector2(292, 22), 9, Color(1, 0.9, 0.5))
	var next_btn := _button("Lanjut", Vector2(110, 162), Vector2(100, 14))
	next_btn.visible = false
	next_btn.pressed.connect(func():
		Sfx.play("click")
		q_index += 1
		if q_index >= quiz.size():
			_finish_quiz()
		else:
			_show_question())
	var buttons: Array[Control] = []
	var opts: Array = q["opts"]
	for i in opts.size():
		var b := _button(opts[i], Vector2(14, 89 + i * 16), Vector2(292, 14))
		b.font_size = 11
		buttons.append(b)
		var idx: int = i
		b.pressed.connect(func():
			if answered:
				return
			answered = true
			var right: bool = idx == int(q["ans"])
			if right:
				correct_count += 1
				quiz_xp += 15
				quiz_koin += 3
				GameState.add_xp(15)
				GameState.add_koin(3)
				Sfx.play("correct")
				feedback.text = "BENAR! +15 XP +3 koin. " + str(q["exp"])
				feedback.add_theme_color_override("font_color", Color(0.6, 1.0, 0.7))
			else:
				Sfx.play("wrong")
				feedback.text = "Kurang tepat. " + str(q["exp"])
				feedback.add_theme_color_override("font_color", Color(1.0, 0.6, 0.5))
			for ob in buttons:
				ob.disabled = true
			next_btn.visible = true
			next_btn.grab_focus())
	buttons[0].grab_focus()


func _finish_quiz() -> void:
	var id: int = int(result["level_id"])
	var stars: int = 1
	if correct_count >= 2:
		stars += 1
	if int(result["lives_lost"]) <= 1:
		stars += 1
	result["stars"] = stars
	GameState.stars[id - 1] = maxi(int(GameState.stars[id - 1]), stars)
	GameState.save_game()
	_show_result()


# --------------------------------------------------------------------- Hasil

func _show_result() -> void:
	_clear()
	if mode == "win":
		_result_win()
	else:
		_result_lose()


func _result_win() -> void:
	var id: int = int(result["level_id"])
	var final_level: bool = id >= GameState.LEVELS.size()
	var title_text := "TAMAT! SENSEI LOOP BEBAS!" if final_level else "LEVEL %d SELESAI!" % id
	var t := _label(title_text, Vector2(0, 8), Vector2(320, 20), 18, Color(0.6, 1.0, 0.7))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var stars: int = int(result.get("stars", 1))
	var s := _label("Bintang: %d/3   (Nyawa hilang: %d, Ujian benar: %d/%d)" % [stars, int(result["lives_lost"]), correct_count, quiz.size()], Vector2(0, 32), Vector2(320, 10), 10, Color(1, 0.9, 0.4))
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var r := _label("Didapat: Koin +%d   Gulungan +%d   Kristal +%d   XP +%d" % [int(result["koin"]) + quiz_koin, int(result["gulungan"]), int(result["kristal"]), int(result["xp"]) + quiz_xp], Vector2(0, 44), Vector2(320, 10), 10)
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rank := _label("Pangkat: %s   Total XP: %d" % [GameState.rank_name(), GameState.xp], Vector2(0, 56), Vector2(320, 10), 10, Color(0.75, 0.85, 0.75))
	rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var lvl: Dictionary = GameState.level_data(id)
	_label("Yang kamu pelajari: " + str(lvl["belajar"]), Vector2(16, 72), Vector2(288, 40), 10, Color(0.7, 1.0, 0.8))
	if final_level:
		_label("Kamu menguasai FOR, WHILE, dan NESTED LOOP. Raja Babi Infinite telah dikalahkan!", Vector2(16, 108), Vector2(288, 24), 10, Color(1, 0.85, 0.5))
	var first: Control = null
	if not final_level:
		first = _button("Level Berikutnya", Vector2(10, 146), Vector2(96, 18))
		first.pressed.connect(func(): next_level_requested.emit())
	var sel := _button("Pilih Level", Vector2(112, 146), Vector2(96, 18))
	sel.pressed.connect(func(): level_select_requested.emit())
	var menu := _button("Menu Utama", Vector2(214, 146), Vector2(96, 18))
	menu.pressed.connect(func(): quit_to_menu_requested.emit())
	if first == null:
		first = sel
	first.grab_focus()


func _result_lose() -> void:
	var t := _label("KAMU KALAH", Vector2(0, 22), Vector2(320, 30), 27, Color(1, 0.33, 0.3))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var hint: String = LOSE_TIPS[randi() % LOSE_TIPS.size()]
	if bool(result.get("curse", false)):
		hint = "Kamu terkena Kutukan Infinite Loop! Pastikan syarat while bisa berubah menjadi False, atau pakai break."
	var s := _label("Nyawa ninja sudah habis...", Vector2(0, 62), Vector2(320, 12), 10)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h := _label("Petunjuk: " + hint, Vector2(30, 82), Vector2(260, 30), 10, Color(1, 0.9, 0.5))
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var retry := _button("Coba Lagi", Vector2(10, 136), Vector2(96, 18))
	retry.pressed.connect(func(): retry_requested.emit())
	var sel := _button("Pilih Level", Vector2(112, 136), Vector2(96, 18))
	sel.pressed.connect(func(): level_select_requested.emit())
	var menu := _button("Menu Utama", Vector2(214, 136), Vector2(96, 18))
	menu.pressed.connect(func(): quit_to_menu_requested.emit())
	retry.grab_focus()
