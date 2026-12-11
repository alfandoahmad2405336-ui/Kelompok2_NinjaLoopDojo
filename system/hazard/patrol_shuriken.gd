extends Hazard
class_name PatrolShuriken
## Shuriken raksasa yang berputar sambil bolak-balik di antara dua titik.


const CENTER := Vector2(0,-4)
const RADIUS := 6.0

@export var travel_speed := 40.0

var spin := 0.0


func _ready() -> void:
	super()
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = RADIUS - 1.0
	shape.shape = circle
	shape.position = CENTER
	add_child(shape)


## Bolak-balik dari from_pos ke to_pos (posisi lokal parent)
func start_patrol(from_pos:Vector2,to_pos:Vector2) -> void:
	position = from_pos
	var duration := maxf(from_pos.distance_to(to_pos)/travel_speed,0.1)
	var tween := create_tween().set_loops()
	tween.tween_property(self,"position",to_pos,duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self,"position",from_pos,duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _process(delta: float) -> void:
	spin += 12.0*delta
	queue_redraw()


func _draw() -> void:
	# Bayangan di tanah
	draw_circle(Vector2(0,3),3.5,Color(0,0,0,0.25))
	# Bintang 4 sudut yang berputar
	var points := PackedVector2Array()
	for i in 8:
		var r := RADIUS if i % 2 == 0 else RADIUS*0.38
		points.append(CENTER + Vector2.from_angle(spin + i*PI/4.0)*r)
	draw_colored_polygon(points,Color(0.6,0.63,0.7))
	points.append(points[0])
	draw_polyline(points,Color(0.17,0.18,0.24),1.0)
	draw_circle(CENTER,1.6,Color(0.75,0.2,0.2))
