extends CanvasLayer
class_name PauseMenu
## Menu jeda. Esc / P membuka dan menutup. Memakai process_mode ALWAYS
## supaya tetap bisa dipakai saat game (get_tree().paused) berhenti.


signal resumed
signal restart_requested
signal quit_to_menu_requested

## Diset false oleh World saat game over supaya jeda tidak bisa dibuka
var enabled := true

@onready var resume_button: Button = %ResumeButton
@onready var restart_button: Button = %RestartButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	for button:Button in [resume_button,restart_button,menu_button]:
		# Tema bawaan tidak punya tampilan fokus; pakai tampilan hover supaya
		# pilihan lewat keyboard terlihat.
		button.add_theme_stylebox_override("focus",button.get_theme_stylebox("hover"))
	resume_button.pressed.connect(close)
	restart_button.pressed.connect(func(): restart_requested.emit())
	menu_button.pressed.connect(func(): quit_to_menu_requested.emit())


func _unhandled_input(event: InputEvent) -> void:
	if !enabled or !event.is_action_pressed("pause") or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	if visible:
		close()
	else:
		open()


func open() -> void:
	if visible:
		return
	visible = true
	get_tree().paused = true
	resume_button.grab_focus()


func close() -> void:
	if !visible:
		return
	visible = false
	get_tree().paused = false
	resumed.emit()
