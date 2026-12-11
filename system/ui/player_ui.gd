extends Control
class_name PlayerUi


const UI_THEME := preload("res://theme/theme_1/theme_1.tres")

@onready var receptacle_bar: Control = %ReceptacleBar


var resource_life:ResourceLife:
	set(v):
		resource_life = v
		if !resource_life:
			return
		receptacle_bar.max_life = int(resource_life.max_life)
		receptacle_bar.life = int(resource_life.life)
		if !resource_life.life_changed.is_connected(on_life_changed):
			resource_life.life_changed.connect(on_life_changed)


func _ready() -> void:
	create_controls_hint()


func on_life_changed():
	receptacle_bar.life = int(resource_life.life)


## Petunjuk tombol di pojok kiri bawah, menghilang sendiri setelah beberapa detik
func create_controls_hint() -> void:
	var hint := Label.new()
	hint.theme = UI_THEME
	hint.text = "Spasi/J: Tebas   Esc/P: Jeda"
	hint.position = Vector2(3,164)
	hint.add_theme_constant_override("outline_size",2)
	hint.add_theme_color_override("font_outline_color",Color(0.08,0.1,0.1))
	add_child(hint)
	var tween := create_tween()
	tween.tween_interval(7.0)
	tween.tween_property(hint,"modulate:a",0.0,1.0)
	tween.tween_callback(hint.queue_free)
