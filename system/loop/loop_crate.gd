extends StaticBody2D
## Peti segel: dihancurkan dengan tebasan manual atau jurus perulangan.

signal destroyed(crate)

const FX := preload("res://system/loop/loop_fx.gd")
const CRATE_TEX := preload("res://content/destroyable/crate.png")

var hp: int = 1
var sprite: Sprite2D
var dead: bool = false
## Isi peti: "", "koin", "gulungan", "kristal"
var content: String = ""


func _ready() -> void:
	add_to_group("crate")
	add_to_group("hittable")
	collision_layer = 1
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12, 8)
	shape.shape = rect
	shape.position = Vector2(0, -4)
	add_child(shape)
	sprite = Sprite2D.new()
	sprite.texture = CRATE_TEX
	sprite.offset = Vector2(0, -7)
	add_child(sprite)


func hit(dmg: int, _from_pos: Vector2) -> void:
	if dead:
		return
	hp -= dmg
	sprite.modulate = Color(3, 3, 3)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color.WHITE, 0.15)
	Sfx.play("hit", 1.3)
	if hp <= 0:
		dead = true
		remove_from_group("crate")
		remove_from_group("hittable")
		collision_layer = 0
		FX.burst(get_parent(), global_position + Vector2(0, -6), Color(0.75, 0.52, 0.3), 12)
		destroyed.emit(self)
		sprite.visible = false
		await get_tree().create_timer(0.1, false).timeout
		queue_free()
