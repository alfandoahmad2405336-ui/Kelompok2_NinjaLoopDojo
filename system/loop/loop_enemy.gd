extends CharacterBody2D
## Babi musuh (juga dipakai untuk bos Raja Babi Infinite).

signal killed(enemy)
signal hp_changed(enemy)

const FX := preload("res://system/loop/loop_fx.gd")
const PIG_TEX := preload("res://content/character/pig/pig.png")
const SHADOW_TEX := preload("res://content/character/Shadow.png")

var hp: int = 2
var max_hp: int = 2
var speed: float = 35.0
var aggro: float = 80.0
var always_aggro: bool = false
var is_boss: bool = false
var vulnerable: bool = true
var base_color: Color = Color.WHITE
var player: Node2D
var dead: bool = false
var knock: Vector2 = Vector2.ZERO
var knock_t: float = 0.0
var contact_cd: float = 0.0
var anim_t: float = 0.0
var sprite: Sprite2D
var shield_t: float = 0.0


func configure(p_player: Node2D, p_hp: int, p_speed: float, p_aggro: float, p_always: bool = false, p_boss: bool = false) -> Node:
	player = p_player
	hp = p_hp
	max_hp = p_hp
	speed = p_speed
	aggro = p_aggro
	always_aggro = p_always
	is_boss = p_boss
	return self


func _ready() -> void:
	add_to_group("enemy")
	add_to_group("hittable")
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var k := 3.0 if is_boss else 1.0

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0 * k
	shape.shape = circle
	add_child(shape)

	var shadow := Sprite2D.new()
	shadow.texture = SHADOW_TEX
	shadow.scale = Vector2(k, k)
	add_child(shadow)

	sprite = Sprite2D.new()
	sprite.texture = PIG_TEX
	sprite.hframes = 2
	sprite.offset = Vector2(0, -5)
	sprite.scale = Vector2(k, k)
	if is_boss:
		base_color = Color(0.85, 0.55, 1.0)
	sprite.modulate = base_color
	add_child(sprite)
	vulnerable = not is_boss


func _physics_process(delta: float) -> void:
	if dead:
		return
	anim_t += delta
	contact_cd = maxf(contact_cd - delta, 0.0)
	var chasing := false
	if knock_t > 0.0:
		knock_t -= delta
		velocity = knock
	elif is_instance_valid(player) and not player.dead:
		var to: Vector2 = player.global_position - global_position
		if always_aggro or to.length() < aggro:
			velocity = to.normalized() * speed
			chasing = true
			if absf(to.x) > 1.0:
				sprite.flip_h = to.x > 0.0
		else:
			velocity = Vector2.ZERO
	else:
		velocity = Vector2.ZERO
	sprite.frame = int(anim_t * 6.0) % 2 if chasing else 0
	move_and_slide()
	# Serangan sentuh
	if is_instance_valid(player) and not player.dead and contact_cd <= 0.0:
		var reach := 17.0 if is_boss else 11.0
		if global_position.distance_to(player.global_position) < reach:
			player.take_damage(1, global_position)
			contact_cd = 0.9
	if is_boss:
		queue_redraw()


func _draw() -> void:
	if is_boss and not vulnerable and not dead:
		var pulse := 1.0 + sin(Time.get_ticks_msec() / 120.0) * 0.05
		draw_arc(Vector2(0, -8), 22.0 * pulse, 0.0, TAU, 32, Color(0.4, 0.9, 1.0, 0.9), 2.0)


func can_be_targeted() -> bool:
	return not dead and (not is_boss or vulnerable)


func hit(dmg: int, from_pos: Vector2) -> void:
	if dead:
		return
	if is_boss and not vulnerable:
		FX.popup(get_parent(), global_position + Vector2(0, -10), "KEBAL!", Color(0.5, 0.9, 1.0))
		Sfx.play("shield")
		return
	hp -= dmg
	Sfx.play("hit")
	sprite.modulate = Color(3, 3, 3)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", base_color, 0.2)
	FX.burst(get_parent(), global_position + Vector2(0, -5), Color(1.0, 0.6, 0.6), 6)
	if not is_boss:
		knock = from_pos.direction_to(global_position) * 110.0
		knock_t = 0.12
	hp_changed.emit(self)
	if hp <= 0:
		die()


func die() -> void:
	if dead:
		return
	dead = true
	remove_from_group("enemy")
	remove_from_group("hittable")
	collision_layer = 0
	Sfx.play("pig_die")
	FX.burst(get_parent(), global_position + Vector2(0, -5), Color(1.0, 0.85, 0.5), 14)
	killed.emit(self)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate:a", 0.0, 0.35)
	tw.tween_callback(queue_free)
