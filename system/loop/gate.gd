extends Node2D
## Gerbang keluar level. Tertutup (disegel) sampai semua tujuan selesai.

signal entered

var is_open: bool = false
var trigger: Area2D
var t: float = 0.0


func _ready() -> void:
	trigger = Area2D.new()
	trigger.collision_layer = 0
	trigger.collision_mask = 16
	trigger.monitoring = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, 18)
	shape.shape = rect
	shape.position = Vector2(0, 10)
	trigger.add_child(shape)
	add_child(trigger)
	trigger.body_entered.connect(_on_body_entered)


func set_open(value: bool) -> void:
	is_open = value
	trigger.set_deferred("monitoring", value)
	queue_redraw()


func _process(delta: float) -> void:
	t += delta
	if is_open:
		queue_redraw()


func _on_body_entered(body: Node) -> void:
	if is_open and body.is_in_group("player"):
		entered.emit()


func _draw() -> void:
	if is_open:
		var glow := 0.55 + sin(t * 5.0) * 0.15
		draw_rect(Rect2(-20, -12, 40, 26), Color(0.05, 0.1, 0.05))
		draw_rect(Rect2(-16, -10, 32, 22), Color(0.3, 1.0, 0.5, glow))
		draw_rect(Rect2(-10, -6, 20, 14), Color(0.8, 1.0, 0.85, glow))
		draw_rect(Rect2(-20, -12, 40, 26), Color(0.5, 0.9, 0.6), false, 1.0)
	else:
		draw_rect(Rect2(-20, -12, 40, 26), Color(0.12, 0.08, 0.1))
		draw_rect(Rect2(-18, -10, 17, 22), Color(0.35, 0.2, 0.15))
		draw_rect(Rect2(1, -10, 17, 22), Color(0.35, 0.2, 0.15))
		draw_rect(Rect2(-18, -10, 36, 22), Color(0.75, 0.15, 0.2), false, 1.0)
		draw_line(Vector2(-6, -4), Vector2(6, 6), Color(0.9, 0.2, 0.25), 2.0)
		draw_line(Vector2(6, -4), Vector2(-6, 6), Color(0.9, 0.2, 0.25), 2.0)
