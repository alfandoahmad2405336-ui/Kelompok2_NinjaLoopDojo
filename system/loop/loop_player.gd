extends CharacterBody2D
## Ninja pemain. Bergerak manual (WASD/panah/sentuh) atau otomatis saat Jurus Perulangan berjalan.

signal arrived
signal hurt(amount)
signal died

const FX := preload("res://system/loop/loop_fx.gd")
const SHADOW_TEX := preload("res://content/character/Shadow.png")
const SPEED := 90.0
const AUTO_SPEED := 190.0

var sprite: SpriteCharacter
var hitbox: Hitbox
var weapon_tex: Texture2D
var facing: Vector2 = Vector2.DOWN
var lives: int = 5
var max_lives: int = 5
var dead: bool = false
var input_enabled: bool = false
var auto_mode: bool = false
var auto_active: bool = false
var auto_target: Vector2 = Vector2.ZERO
var auto_time: float = 0.0
var invincible: float = 0.0
var stunned: float = 0.0
var attack_cd: float = 0.0
var knock: Vector2 = Vector2.ZERO
var knock_t: float = 0.0
var damage: int = 1
var aura_t: float = 0.0


func _ready() -> void:
	add_to_group("player")
	collision_layer = 16
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 4.5
	shape.shape = circle
	add_child(shape)

	var shadow := Sprite2D.new()
	shadow.texture = SHADOW_TEX
	add_child(shadow)

	sprite = SpriteCharacter.new()
	sprite.texture = CharacterRoster.sprite_of(CharacterRoster.selected_index)
	sprite.hframes = 4
	sprite.vframes = 7
	sprite.offset = Vector2(0, -6)
	add_child(sprite)

	hitbox = Hitbox.new()
	var hshape := CollisionShape2D.new()
	var hcircle := CircleShape2D.new()
	hcircle.radius = 5.0
	hshape.shape = hcircle
	hshape.position = Vector2(0, -5)
	hitbox.add_child(hshape)
	add_child(hitbox)
	hitbox.damage_received.connect(_on_hitbox_damage)


func _physics_process(delta: float) -> void:
	if dead:
		velocity = Vector2.ZERO
		return
	attack_cd = maxf(attack_cd - delta, 0.0)
	_update_invincibility(delta)
	var move := Vector2.ZERO
	if knock_t > 0.0:
		knock_t -= delta
		velocity = knock
	elif stunned > 0.0:
		stunned -= delta
		velocity = Vector2.ZERO
	elif auto_active:
		_auto_step(delta)
	elif input_enabled and not auto_mode:
		move = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		velocity = move * SPEED
		if move.length() > 0.1:
			facing = snap_direction(move)
		if Input.is_action_just_pressed("attack"):
			attack()
	else:
		velocity = Vector2.ZERO
	_update_anim(move)
	move_and_slide()
	if auto_mode:
		aura_t += delta
		queue_redraw()
	elif aura_t > 0.0:
		aura_t = 0.0
		queue_redraw()


func _draw() -> void:
	if auto_mode:
		var r := 10.0 + sin(aura_t * 8.0) * 1.2
		draw_arc(Vector2(0, -5), r, 0.0, TAU, 24, Color(0.4, 0.85, 1.0, 0.9), 1.5)


func _update_anim(move: Vector2) -> void:
	if stunned > 0.0:
		sprite.anim = SpriteCharacter.Anim.DEAD
		return
	sprite.direction = facing
	if attack_cd > 0.16:
		sprite.anim = SpriteCharacter.Anim.ATTACK
	elif move.length() > 0.1 or velocity.length() > 20.0:
		sprite.anim = SpriteCharacter.Anim.MOVING
	else:
		sprite.anim = SpriteCharacter.Anim.IDLE


func _update_invincibility(delta: float) -> void:
	if invincible <= 0.0:
		return
	invincible -= delta
	if invincible <= 0.0:
		invincible = 0.0
		sprite.modulate.a = 1.0
	else:
		sprite.modulate.a = 0.35 if int(invincible * 16.0) % 2 == 0 else 1.0


# ------------------------------------------------------------ Gerak otomatis

func auto_move_to(pos: Vector2) -> void:
	auto_target = pos
	auto_time = 1.8
	auto_active = true


func _auto_step(delta: float) -> void:
	auto_time -= delta
	var to: Vector2 = auto_target - global_position
	if to.length() < 4.0 or auto_time <= 0.0:
		auto_active = false
		velocity = Vector2.ZERO
		arrived.emit()
		return
	velocity = to.normalized() * AUTO_SPEED
	facing = snap_direction(to)


func face(dir: Vector2) -> void:
	if dir.length() > 0.1:
		facing = snap_direction(dir)


# ------------------------------------------------------------------ Serangan

func attack() -> void:
	if attack_cd > 0.0 or dead or stunned > 0.0:
		return
	attack_cd = 0.32
	slash_visual()
	Sfx.play("slash")
	await get_tree().create_timer(0.08, false).timeout
	if dead:
		return
	var origin: Vector2 = global_position + facing * 10.0
	for n in get_tree().get_nodes_in_group("hittable"):
		var node = n
		if is_instance_valid(node) and node.global_position.distance_to(origin) < 19.0:
			node.hit(damage, global_position)


func slash_visual() -> void:
	if weapon_tex == null:
		return
	var w := Sprite2D.new()
	w.texture = weapon_tex
	w.position = Vector2(0, -5) + facing * 3.0
	w.offset = Vector2(0, -weapon_tex.get_height() / 2.0)
	var base_angle: float = facing.angle() + PI / 2.0
	w.rotation = base_angle - 1.3
	add_child(w)
	var tw := w.create_tween()
	tw.tween_property(w, "rotation", base_angle + 1.3, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(w.queue_free)


## Tebasan jurus: mengarah ke target tertentu
func jurus_strike(target: Node2D, dmg: int) -> void:
	face(target.global_position - global_position)
	attack_cd = 0.3
	slash_visual()
	Sfx.play("slash", 0.8)
	if is_instance_valid(target) and target.global_position.distance_to(global_position) < 34.0:
		target.hit(dmg, global_position)


func snap_direction(dir: Vector2) -> Vector2:
	if dir.length() < 0.1:
		return Vector2.DOWN
	var quarter: int = posmod(int(round(rad_to_deg(dir.angle()) / 90.0)), 4)
	match quarter:
		0:
			return Vector2.RIGHT
		1:
			return Vector2.DOWN
		2:
			return Vector2.LEFT
		_:
			return Vector2.UP


# --------------------------------------------------------------------- Nyawa

func _on_hitbox_damage(dmg: ResourceDamage, at_pos: Vector2) -> void:
	take_damage(dmg.amount, at_pos, float(dmg.push_force))


func take_damage(amount: int, from_pos: Vector2 = Vector2.ZERO, push: float = 90.0) -> void:
	if dead or invincible > 0.0:
		return
	lives = maxi(lives - amount, 0)
	invincible = 1.2
	Sfx.play("hurt")
	sprite.self_modulate = Color(3.0, 0.6, 0.6)
	var tw := create_tween()
	tw.tween_property(sprite, "self_modulate", Color.WHITE, 0.25)
	if from_pos != Vector2.ZERO and push > 0.0:
		knock = from_pos.direction_to(global_position) * push
		knock_t = 0.15
	hurt.emit(amount)
	if lives <= 0:
		die()


## Kutukan infinite loop: kehilangan 1 nyawa dan pingsan sebentar
func curse() -> void:
	invincible = 0.0
	take_damage(1, Vector2.ZERO, 0.0)
	if not dead:
		stunned = 1.6
		auto_active = false


func die() -> void:
	if dead:
		return
	dead = true
	auto_active = false
	sprite.anim = SpriteCharacter.Anim.DEAD
	sprite.modulate.a = 1.0
	hitbox.set_deferred("monitorable", false)
	died.emit()
	arrived.emit()
