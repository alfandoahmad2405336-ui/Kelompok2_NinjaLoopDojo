extends RefCounted
## Efek visual kecil: teks melayang dan ledakan partikel.

const UI_THEME := preload("res://theme/theme_1/theme_1.tres")


static func popup(parent: Node, pos: Vector2, text: String, color: Color = Color.WHITE) -> void:
	var l := Label.new()
	l.theme = UI_THEME
	l.text = text
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	l.add_theme_constant_override("outline_size", 2)
	l.z_index = 100
	parent.add_child(l)
	l.size = Vector2(90, 10)
	l.position = pos + Vector2(-45, -24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 14.0, 0.8)
	tw.tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.4)
	tw.chain().tween_callback(l.queue_free)


static func burst(parent: Node, pos: Vector2, color: Color, amount: int = 10) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.amount = amount
	p.lifetime = 0.45
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 70.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 2.5
	p.color = color
	p.z_index = 50
	parent.add_child(p)
	p.emitting = true
	var t := parent.get_tree().create_timer(1.0, false)
	t.timeout.connect(p.queue_free)
