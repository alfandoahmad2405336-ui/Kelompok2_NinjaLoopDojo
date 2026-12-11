extends RefCounted
## Bantuan tampilan: tombol ringkas dengan gaya sendiri (StyleBoxFlat),
## supaya ukuran tombol pasti dan teks tepat di tengah kotak.


static func _box(bg: Color, border: Color = Color(0.12, 0.08, 0.08)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_border_width_all(1)
	sb.border_color = border
	sb.content_margin_left = 4.0
	sb.content_margin_right = 4.0
	sb.content_margin_top = 1.0
	sb.content_margin_bottom = 1.0
	return sb


static func compact(b: Button, font_size: int = 10) -> void:
	b.add_theme_stylebox_override("normal", _box(Color(0.82, 0.32, 0.15)))
	b.add_theme_stylebox_override("hover", _box(Color(0.98, 0.52, 0.2), Color(1.0, 0.85, 0.4)))
	b.add_theme_stylebox_override("pressed", _box(Color(0.6, 0.2, 0.1)))
	b.add_theme_stylebox_override("disabled", _box(Color(0.3, 0.25, 0.22), Color(0.2, 0.17, 0.15)))
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_border_width_all(1)
	focus.border_color = Color(1.0, 0.9, 0.4)
	b.add_theme_stylebox_override("focus", focus)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color(1, 1, 1))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", Color(1, 0.9, 0.7))
	b.add_theme_color_override("font_focus_color", Color(1, 1, 1))
	b.add_theme_color_override("font_disabled_color", Color(0.7, 0.65, 0.6))
	b.add_theme_color_override("font_outline_color", Color(0.15, 0.06, 0.04))
	b.add_theme_constant_override("outline_size", 2)
	b.clip_text = true
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER


## Kecilkan font label sampai seluruh teks (setelah dibungkus) muat dalam tinggi max_h.
## Label harus sudah ada di scene tree.
static func fit_label(l: Label, max_h: float, start: int = 10, min_size: int = 7, spacing: int = -3) -> void:
	l.add_theme_constant_override("line_spacing", spacing)
	var fs: int = start
	while true:
		l.add_theme_font_size_override("font_size", fs)
		var lines: int = l.get_line_count()
		var lh: float = l.get_line_height() + float(spacing)
		if fs <= min_size or float(lines) * lh <= max_h:
			break
		fs -= 1
