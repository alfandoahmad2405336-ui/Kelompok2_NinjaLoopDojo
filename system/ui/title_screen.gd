extends Control
class_name TitleScreen
## Layar judul. Layar virtual 320x180 diperbesar 4x (sama seperti HUD game).


signal character_select_requested
signal about_requested

const GRASS_TEXTURE := preload("res://content/destroyable/grass.png")
const SCREEN_WIDTH := 320.0
const GROUND_Y := 88.0
const RUN_SPEED := 55.0

@onready var start_button: Button = %StartButton
@onready var quit_button: Button = %QuitButton
@onready var title_label: Label = %TitleLabel
@onready var runner: SpriteCharacter = %Runner
@onready var fade: ColorRect = %Fade

var starting := false


func _ready() -> void:
	# Karakter terpilih berlari di atas deretan rumput
	runner.texture = CharacterRoster.sprite_of(CharacterRoster.selected_index)
	runner.anim = SpriteCharacter.Anim.MOVING
	runner.direction = Vector2.RIGHT
	runner.position = Vector2(-20.0,GROUND_Y)
	for i in int(SCREEN_WIDTH/16.0)+1:
		var grass := Sprite2D.new()
		grass.texture = GRASS_TEXTURE
		grass.position = Vector2(i*16.0+8.0,GROUND_Y-2.0)
		add_child(grass)
		move_child(grass,runner.get_index())

	# Tombol Tentang (About) ditambahkan lewat kode
	var about_button := Button.new()
	about_button.text = "Tentang"
	start_button.get_parent().add_child(about_button)
	start_button.get_parent().move_child(about_button,1)
	about_button.pressed.connect(func(): about_requested.emit())
	var fs_button = load("res://system/ui/simple_button.gd").new()
	fs_button.text = "Layar Penuh"
	fs_button.position = Vector2(244,4)
	fs_button.size = Vector2(72,14)
	fs_button.focus_mode = Control.FOCUS_NONE
	add_child(fs_button)
	fs_button.font_size = 8
	fs_button.pressed.connect(func(): GameState.toggle_fullscreen())
	for button:Button in [start_button,about_button,quit_button]:
		button.add_theme_stylebox_override("focus",button.get_theme_stylebox("hover"))
	start_button.pressed.connect(start_game)
	quit_button.pressed.connect(func(): get_tree().quit())
	# Tombol keluar tidak berguna di web
	quit_button.visible = !OS.has_feature("web")
	start_button.grab_focus()

	# Judul bergoyang pelan
	var tween := create_tween().set_loops()
	tween.tween_property(title_label,"position:y",title_label.position.y+3.0,1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(title_label,"position:y",title_label.position.y,1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _process(delta: float) -> void:
	runner.position.x += RUN_SPEED*delta
	if runner.position.x > SCREEN_WIDTH+20.0:
		runner.position.x = -20.0


func start_game() -> void:
	if starting:
		return
	starting = true
	start_button.disabled = true
	quit_button.disabled = true
	var tween := create_tween()
	tween.tween_property(fade,"color:a",1.0,0.5)
	await tween.finished
	character_select_requested.emit()
