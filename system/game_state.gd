extends Node
## Data global game (Autoload "GameState"): ekonomi, progres, data level, soal ujian.

signal changed

const SAVE_PATH := "user://ninja_loop_dojo.json"
const BASE_LIVES := 5
const MAX_BONUS_LIVES := 4
const BASE_CHAKRA := 10
const MAX_CHAKRA_CAP := 15

## Harga & hadiah toko (dipakai Toko Sensei)
const PRICE_HEART := 10
const PRICE_GANDA := 15
const PRICE_PERISAI := 12
const PRICE_MATA := 8
const KRISTAL_PER_CHAKRA := 3
const GULUNGAN_PER_XP := 5
const XP_PER_GULUNGAN_TRADE := 50

const LEVELS := [
	{
		"id": 1,
		"nama": "Desa Terlupakan",
		"materi": "Perulangan FOR",
		"tipe": ["for"],
		"musik": "res://audio/music/theme_lost_village.ogg",
		"lantai_a": "#4f7a3a", "lantai_b": "#4a7236",
		"tembok": "#2c2a33", "tembok_tepi": "#6a6580",
		"senjata": "res://content/weapon/club/in_hand.png",
		"tujuan": "Hancurkan 5 peti segel dan kalahkan 4 babi penjaga, lalu masuk gerbang.",
		"cerita": "Desa ini dikuasai Babi Penjaga. Gerbangnya disegel oleh Peti Segel.\n\nSensei Loop berpesan: gunakan FOR saat jumlah ulangan sudah PASTI.\n\nHitung dulu jumlah peti dan babi, lalu susun Gulungan Jurus: for i in range(n). Tekan K atau tombol JURUS.",
		"quiz": [
			{"q": "for i in range(4):\n    tebas()\nBerapa kali tebas() dijalankan?", "opts": ["3 kali", "4 kali", "5 kali"], "ans": 1, "exp": "range(4) menghasilkan 0,1,2,3, jadi 4 iterasi."},
			{"q": "Nilai i pada for i in range(1, 4) adalah...", "opts": ["1, 2, 3", "1, 2, 3, 4", "0, 1, 2, 3"], "ans": 0, "exp": "range(1, 4) mulai dari 1 dan berhenti SEBELUM 4."},
			{"q": "Kapan paling tepat memakai FOR?", "opts": ["Jumlah ulangan sudah diketahui", "Jumlah ulangan tidak diketahui", "Tidak pernah dipakai"], "ans": 0, "exp": "FOR cocok untuk perulangan dengan jumlah pasti."},
		],
		"belajar": "FOR dipakai saat jumlah ulangan pasti. range(n) menghasilkan n iterasi (0 sampai n-1). Variabel i adalah penghitung (counter).",
	},
	{
		"id": 2,
		"nama": "Rawa Kabut",
		"materi": "Perulangan WHILE + break",
		"tipe": ["for", "while"],
		"musik": "res://audio/music/theme_swamp.ogg",
		"lantai_a": "#2f4d46", "lantai_b": "#2b4740",
		"tembok": "#1a2220", "tembok_tepi": "#55706a",
		"senjata": "res://content/weapon/axe/in_hand.png",
		"tujuan": "Bertahan dari 3 gelombang babi (jumlah tiap gelombang acak), lalu masuk gerbang.",
		"cerita": "Di rawa, babi muncul bergelombang dan jumlahnya TIDAK diketahui.\n\nFOR tidak cukup. Pakai WHILE: ulangi SELAMA syarat masih benar.\n\nAwas! Syarat yang selalu benar (while True) menjebakmu dalam infinite loop. Pakai break sebagai pengaman, dan jangan lupa: aksi harus sesuai target.",
		"quiz": [
			{"q": "while True:\n    tebas()\nApa yang terjadi?", "opts": ["Berhenti sendiri setelah 10x", "Infinite loop (tak pernah berhenti)", "Error sintaks"], "ans": 1, "exp": "Syarat True tidak pernah berubah menjadi False, jadi loop tidak berhenti."},
			{"q": "Apa fungsi perintah break di dalam perulangan?", "opts": ["Mengulang dari awal", "Keluar dari perulangan", "Melewati satu iterasi"], "ans": 1, "exp": "break langsung menghentikan perulangan terdekat."},
			{"q": "x = 3\nwhile x > 0:\n    x -= 1\nBerapa iterasi terjadi?", "opts": ["2", "3", "4"], "ans": 1, "exp": "x: 3 lalu 2 lalu 1 lalu 0 (berhenti), jadi 3 iterasi."},
		],
		"belajar": "WHILE dipakai saat jumlah ulangan tidak diketahui. Syaratnya harus bisa berubah menjadi False, kalau tidak terjadi infinite loop. break menghentikan loop lebih awal.",
	},
	{
		"id": 3,
		"nama": "Kuil Mimpi Infinite",
		"materi": "Nested Loop (FOR + WHILE)",
		"tipe": ["for", "while", "nested"],
		"musik": "res://audio/music/theme_dream.ogg",
		"lantai_a": "#5b4a7a", "lantai_b": "#55467a",
		"tembok": "#20172e", "tembok_tepi": "#8a78b0",
		"senjata": "res://content/weapon/big_sword/sprite.png",
		"tujuan": "Kalahkan Raja Babi Infinite dalam 3 ronde.",
		"cerita": "Raja Babi Infinite menyegel Sensei Loop di kuil ini.\n\nIa menyerang dalam 3 RONDE. Tiap ronde ada pasukan babi dengan jumlah acak, dan setelah pasukan habis, segelnya pecah sebentar.\n\nPakai NESTED LOOP: for untuk ronde, while untuk pasukan di dalamnya. Perulangan luar menunggu perulangan dalam selesai.",
		"quiz": [
			{"q": "for a in range(3):\n    for b in range(2):\n        tebas()\nBerapa kali tebas() dijalankan?", "opts": ["5", "6", "3"], "ans": 1, "exp": "Loop dalam (2x) dijalankan di setiap iterasi loop luar (3x): 3 x 2 = 6."},
			{"q": "Pada nested loop, loop mana yang selesai lebih dulu?", "opts": ["Loop luar", "Loop dalam", "Bersamaan"], "ans": 1, "exp": "Loop dalam harus selesai seluruhnya sebelum loop luar lanjut ke iterasi berikutnya."},
			{"q": "break di dalam loop dalam akan...", "opts": ["Menghentikan loop dalam saja", "Menghentikan semua loop", "Tidak berpengaruh"], "ans": 0, "exp": "break hanya keluar dari perulangan terdekat (yang paling dalam)."},
		],
		"belajar": "Nested loop = perulangan di dalam perulangan. Total iterasi = jumlah luar x jumlah dalam. break hanya memutus loop terdalam.",
	},
]

## Ekonomi (disimpan)
var koin := 0
var xp := 0
var gulungan := 0
var kristal := 0
var bonus_lives := 0
var max_chakra := BASE_CHAKRA
var booster_ganda := 0
var booster_perisai := 0
var booster_mata := 0
## Progres (disimpan)
var unlocked_level := 1
var stars := [0, 0, 0]

## Level yang sedang/akan dimainkan
var current_level := 1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()
	load_game()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		toggle_fullscreen()


func toggle_fullscreen() -> void:
	var w := get_window()
	var before: int = w.mode
	if w.mode == Window.MODE_FULLSCREEN or w.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
		w.mode = Window.MODE_WINDOWED
	else:
		w.mode = Window.MODE_FULLSCREEN
	await get_tree().create_timer(0.3, true).timeout
	if w.mode == before:
		show_toast("Layar penuh tidak didukung di jendela embed editor. Jalankan di jendela terpisah atau versi Web.")


func show_toast(text: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var l := Label.new()
	l.theme = preload("res://theme/theme_1/theme_1.tres")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = text
	l.position = Vector2(8, 150)
	l.size = Vector2(304, 26)
	l.add_theme_font_size_override("font_size", 9)
	l.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 3)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(l)
	await get_tree().create_timer(4.0, true).timeout
	layer.queue_free()


func _setup_input() -> void:
	# Aksi "jurus" (K atau Q) dibuat lewat kode agar project.godot tidak perlu diubah
	if not InputMap.has_action("jurus"):
		InputMap.add_action("jurus")
		for code in [KEY_K, KEY_Q]:
			var ev := InputEventKey.new()
			ev.physical_keycode = code
			InputMap.action_add_event("jurus", ev)


func level_data(id: int) -> Dictionary:
	return LEVELS[clampi(id, 1, LEVELS.size()) - 1]


func rank_name() -> String:
	if xp >= 250:
		return "Jonin"
	if xp >= 100:
		return "Chunin"
	return "Genin"


## Batas maksimum n pada range(n), naik seiring pangkat
func max_loop_n() -> int:
	if xp >= 250:
		return 12
	if xp >= 100:
		return 9
	return 6


func add_koin(n: int) -> void:
	koin += n
	changed.emit()


func add_xp(n: int) -> void:
	xp += n
	changed.emit()


func add_item(kind: String, n: int = 1) -> void:
	match kind:
		"koin":
			koin += n
		"gulungan":
			gulungan += n
		"kristal":
			kristal += n
	changed.emit()


func start_lives() -> int:
	return BASE_LIVES + bonus_lives


## Dipanggil saat level dimulai: bonus nyawa terpakai, booster aktif dipilih
func consume_level_start() -> Dictionary:
	var info := {"ganda": false, "mata": false}
	bonus_lives = 0
	if booster_ganda > 0:
		booster_ganda -= 1
		info["ganda"] = true
	if booster_mata > 0:
		booster_mata -= 1
		info["mata"] = true
	changed.emit()
	return info


func use_perisai() -> bool:
	if booster_perisai > 0:
		booster_perisai -= 1
		changed.emit()
		return true
	return false


# ------------------------------------------------------------- Toko Sensei

## Mengembalikan teks hasil (dipakai sebagai pesan di toko)
func buy(item: String) -> String:
	var msg := ""
	match item:
		"hati":
			if bonus_lives >= MAX_BONUS_LIVES:
				msg = "Nyawa awal sudah maksimal."
			elif koin < PRICE_HEART:
				msg = "Koin kurang."
			else:
				koin -= PRICE_HEART
				bonus_lives += 1
				msg = "+1 nyawa awal untuk level berikutnya!"
		"chakra":
			if max_chakra >= MAX_CHAKRA_CAP:
				msg = "Chakra maks sudah maksimal."
			elif kristal < KRISTAL_PER_CHAKRA:
				msg = "Kristal kurang."
			else:
				kristal -= KRISTAL_PER_CHAKRA
				max_chakra += 1
				msg = "Chakra maksimum +1!"
		"xp":
			if gulungan < GULUNGAN_PER_XP:
				msg = "Gulungan kurang."
			else:
				gulungan -= GULUNGAN_PER_XP
				xp += XP_PER_GULUNGAN_TRADE
				msg = "+%d XP! Pangkat: %s" % [XP_PER_GULUNGAN_TRADE, rank_name()]
		"ganda":
			if koin < PRICE_GANDA:
				msg = "Koin kurang."
			else:
				koin -= PRICE_GANDA
				booster_ganda += 1
				msg = "Jurus Ganda siap dipakai di level berikutnya."
		"perisai":
			if koin < PRICE_PERISAI:
				msg = "Koin kurang."
			else:
				koin -= PRICE_PERISAI
				booster_perisai += 1
				msg = "Perisai Break dibeli."
		"mata":
			if koin < PRICE_MATA:
				msg = "Koin kurang."
			else:
				koin -= PRICE_MATA
				booster_mata += 1
				msg = "Mata Elang siap dipakai di level berikutnya."
	if msg.begins_with("+") or msg.ends_with("dibeli.") or msg.contains("siap"):
		Sfx.play("buy")
	else:
		Sfx.play("wrong")
	changed.emit()
	save_game()
	return msg


# -------------------------------------------------------------- Simpan data

func save_game() -> void:
	var data := {
		"koin": koin, "xp": xp, "gulungan": gulungan, "kristal": kristal,
		"bonus_lives": bonus_lives, "max_chakra": max_chakra,
		"ganda": booster_ganda, "perisai": booster_perisai, "mata": booster_mata,
		"unlocked": unlocked_level, "stars": stars,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	koin = int(parsed.get("koin", 0))
	xp = int(parsed.get("xp", 0))
	gulungan = int(parsed.get("gulungan", 0))
	kristal = int(parsed.get("kristal", 0))
	bonus_lives = int(parsed.get("bonus_lives", 0))
	max_chakra = clampi(int(parsed.get("max_chakra", BASE_CHAKRA)), BASE_CHAKRA, MAX_CHAKRA_CAP)
	booster_ganda = int(parsed.get("ganda", 0))
	booster_perisai = int(parsed.get("perisai", 0))
	booster_mata = int(parsed.get("mata", 0))
	unlocked_level = clampi(int(parsed.get("unlocked", 1)), 1, LEVELS.size())
	var s = parsed.get("stars", [0, 0, 0])
	if typeof(s) == TYPE_ARRAY and s.size() == 3:
		stars = [int(s[0]), int(s[1]), int(s[2])]


func reset_progress() -> void:
	koin = 0
	xp = 0
	gulungan = 0
	kristal = 0
	bonus_lives = 0
	max_chakra = BASE_CHAKRA
	booster_ganda = 0
	booster_perisai = 0
	booster_mata = 0
	unlocked_level = 1
	stars = [0, 0, 0]
	save_game()
	changed.emit()
