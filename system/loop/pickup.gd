extends Node2D
## Item yang bisa dikumpulkan: koin, gulungan (scroll kode), kristal chakra.
## Gambar dibuat lewat kode (_draw), jadi tidak butuh file gambar.

var kind: String = "koin"
var t: float = 0.0
var life: float = 25.0


func _ready() -> void:
	add_to_group("pickup")
	t = randf() * 6.0


func _process(delta: float) -> void:
	t += delta
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	visible = life > 4.0 or int(life * 8.0) % 2 == 0
	queue_redraw()


func _draw() -> void:
	var y := sin(t * 4.0) * 1.5 - 4.0
	draw_circle(Vector2(0, 1), 3.0, Color(0, 0, 0, 0.25))
	match kind:
		"koin":
			draw_circle(Vector2(0, y), 4.0, Color(0.55, 0.38, 0.05))
			draw_circle(Vector2(0, y), 3.2, Color(1.0, 0.82, 0.2))
			draw_rect(Rect2(-0.5, y - 2.0, 1.0, 4.0), Color(0.75, 0.55, 0.1))
			draw_circle(Vector2(-1.2, y - 1.2), 0.8, Color(1, 1, 0.8))
		"gulungan":
			draw_rect(Rect2(-5, y - 3, 10, 6), Color(0.93, 0.85, 0.65))
			draw_rect(Rect2(-5, y - 3, 10, 6), Color(0.45, 0.28, 0.12), false, 1.0)
			draw_rect(Rect2(-6, y - 4, 2, 8), Color(0.6, 0.15, 0.15))
			draw_rect(Rect2(4, y - 4, 2, 8), Color(0.6, 0.15, 0.15))
			draw_line(Vector2(-2.5, y - 1), Vector2(2.5, y - 1), Color(0.3, 0.2, 0.1), 1.0)
			draw_line(Vector2(-2.5, y + 1), Vector2(1.0, y + 1), Color(0.3, 0.2, 0.1), 1.0)
		"kristal":
			var pts := PackedVector2Array([Vector2(0, y - 5), Vector2(3.5, y), Vector2(0, y + 5), Vector2(-3.5, y)])
			draw_colored_polygon(pts, Color(0.35, 0.85, 1.0))
			draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), Color(0.9, 1.0, 1.0), 1.0)
			draw_line(Vector2(0, y - 5), Vector2(0, y + 5), Color(0.6, 0.95, 1.0), 1.0)
