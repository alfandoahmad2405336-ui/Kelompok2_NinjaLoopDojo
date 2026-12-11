extends CanvasLayer
class_name GameOverScreen
## Layar kalah, muncul setelah nyawa pemain habis.


signal retry_requested
signal quit_to_menu_requested

@onready var root: Control = %Root
@onready var retry_button: Button = %RetryButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	for button:Button in [retry_button,menu_button]:
		button.add_theme_stylebox_override("focus",button.get_theme_stylebox("hover"))
	retry_button.pressed.connect(func(): retry_requested.emit())
	menu_button.pressed.connect(func(): quit_to_menu_requested.emit())


func open() -> void:
	if visible:
		return
	visible = true
	get_tree().paused = true
	root.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(root,"modulate:a",1.0,0.6)
	retry_button.grab_focus()
