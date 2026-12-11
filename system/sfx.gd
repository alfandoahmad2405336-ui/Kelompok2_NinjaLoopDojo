extends Node
## Pemutar efek suara sederhana (Autoload "Sfx").
## Semua file ada di res://audio/sfx/<nama>.wav (dibuat sendiri dengan sintesis).

const POOL_SIZE := 8

var players: Array[AudioStreamPlayer] = []
var cache := {}
var next_index := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "Sound"
		add_child(p)
		players.append(p)


func play(sfx_name: String, pitch: float = 1.0) -> void:
	var path := "res://audio/sfx/%s.wav" % sfx_name
	if not cache.has(path):
		if ResourceLoader.exists(path):
			cache[path] = load(path)
		else:
			cache[path] = null
	var stream = cache[path]
	if stream == null:
		return
	var p: AudioStreamPlayer = players[next_index]
	next_index = (next_index + 1) % POOL_SIZE
	p.stream = stream
	p.pitch_scale = pitch
	p.play()
