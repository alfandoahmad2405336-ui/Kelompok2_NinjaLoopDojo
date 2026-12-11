extends Hazard
class_name SpikeTrap
## Jebakan duri di lantai: diam -> berkedip merah (peringatan) -> duri keluar -> kembali masuk.


enum Phase {RETRACTED,WARNING,EXTENDED}

@export var retracted_time := 1.4
@export var warning_time := 0.5
@export var extended_time := 0.7

var phase:Phase = Phase.RETRACTED
var phase_time := 0.0
var blink := false


func _ready() -> void:
	super()
	z_index = -1
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12,12)
	shape.shape = rect
	add_child(shape)
	set_phase(Phase.RETRACTED)
	# Fase awal diacak supaya semua jebakan tidak serempak
	phase_time = randf()*retracted_time


func _physics_process(delta: float) -> void:
	phase_time += delta
	match phase:
		Phase.RETRACTED:
			if phase_time >= retracted_time:
				set_phase(Phase.WARNING)
		Phase.WARNING:
			var new_blink := int(phase_time*14.0) % 2 == 0
			if new_blink != blink:
				blink = new_blink
				queue_redraw()
			if phase_time >= warning_time:
				set_phase(Phase.EXTENDED)
		Phase.EXTENDED:
			if phase_time >= extended_time:
				set_phase(Phase.RETRACTED)
	super(delta)


func set_phase(new_phase:Phase) -> void:
	phase = new_phase
	phase_time = 0.0
	active = phase == Phase.EXTENDED
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-7,-7,14,14),Color(0.17,0.15,0.18))
	draw_rect(Rect2(-7,-7,14,14),Color(0.36,0.31,0.34),false,1.0)
	for ox in [-3.5,3.5]:
		for oy in [-3.5,3.5]:
			var p := Vector2(ox,oy)
			match phase:
				Phase.RETRACTED:
					draw_circle(p,1.0,Color(0.05,0.05,0.07))
				Phase.WARNING:
					var col := Color(1.0,0.3,0.25) if blink else Color(0.45,0.2,0.2)
					draw_colored_polygon(PackedVector2Array([p+Vector2(-1.5,1.0),p+Vector2(1.5,1.0),p+Vector2(0,-2.5)]),col)
				Phase.EXTENDED:
					draw_colored_polygon(PackedVector2Array([p+Vector2(-2.0,2.5),p+Vector2(2.0,2.5),p+Vector2(0,-6.0)]),Color(0.86,0.88,0.92))
					draw_line(p+Vector2(0,2.5),p+Vector2(0,-6.0),Color(0.55,0.58,0.65),1.0)
