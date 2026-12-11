extends Control
## Tombol buatan sendiri (digambar lewat kode) dengan ukuran PASTI sesuai `size`.
## Tidak memakai gaya tombol bawaan tema, jadi tulisan selalu pas di tengah kotak.

signal pressed

var text: String = "":
	set(v):
		text = v
		queue_redraw()
var font_size: int = 10:
	set(v):
		font_size = v
		queue_redraw()
var disabled: bool = false:
	set(v):
		disabled = v
		queue_redraw()
var hovering: bool = false
var down: bool = false


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_MOUSE_ENTER:
			hovering = true
			queue_redraw()
		NOTIFICATION_MOUSE_EXIT:
			hovering = false
			down = false
			queue_redraw()
		NOTIFICATION_FOCUS_ENTER, NOTIFICATION_FOCUS_EXIT:
			queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if disabled:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			down = true
			queue_redraw()
		else:
			var inside: bool = Rect2(Vector2.ZERO, size).has_point(event.position)
			var was_down: bool = down
			down = false
			queue_redraw()
			if was_down and inside:
				pressed.emit()
		accept_event()
	elif event.is_action_pressed("ui_accept") and not event.is_echo():
		pressed.emit()
		accept_event()


func _draw() -> void:
	var border := Color(0.12, 0.08, 0.08)
	var bg := Color(0.82, 0.32, 0.15)
	var txt := Color(1, 1, 1)
	if disabled:
		bg = Color(0.3, 0.25, 0.22)
		txt = Color(0.7, 0.65, 0.6)
	elif down:
		bg = Color(0.6, 0.2, 0.1)
	elif hovering or has_focus():
		bg = Color(0.98, 0.52, 0.2)
	draw_rect(Rect2(Vector2.ZERO, size), border)
	draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), bg)
	if has_focus() and not disabled:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.9, 0.4), false, 1.0)
	var font: Font = get_theme_font("font", "Button")
	var ascent: float = font.get_ascent(font_size)
	var descent: float = font.get_descent(font_size)
	var baseline: float = (size.y - (ascent + descent)) / 2.0 + ascent
	var origin := Vector2(2, baseline)
	var w: float = size.x - 4.0
	draw_string_outline(font, origin, text, HORIZONTAL_ALIGNMENT_CENTER, w, font_size, 2, Color(0.15, 0.06, 0.04))
	draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_CENTER, w, font_size, txt)
