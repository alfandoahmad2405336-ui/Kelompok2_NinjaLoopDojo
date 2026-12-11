@icon("../character/icon_character.png")
extends CharacterBody2D
class_name Character


enum State{IDLE,ATTACK,HURT,DEAD}

const WEAPON_SCENE := preload("res://system/weapon/weapon.tscn")
## Lama karakter terpental/tidak bisa digerakkan setelah terkena damage
const HURT_TIME := 0.25

signal teleported
signal damaged(amount)
signal died

@export_category("physics")
@export var speed = 100.0
@export var acceleration = 1000.0
@export var deceleration = 800.0

@export var actor_scene:PackedScene:
	set(v):
		actor_scene = v
		if !is_inside_tree():
			await ready
		if actor:
			actor.queue_free()
		actor = actor_scene.instantiate()

@export var team:ResourceDamageTeam:
	set(v):
		team = v

@export_category("combat")
## Lama kebal (karakter berkedip) setelah terkena damage
@export var invincibility_time := 1.2


var actor:ActorSprite
var move_vector := Vector2.ZERO:
	set(v):
		move_vector = v
		if move_vector.length():
			sprite.direction = move_vector.normalized()
var state:State
var just_teleport := false
## Hanya diisi untuk karakter yang punya nyawa (pemain), lihat setup_life()
var life:ResourceLife
var weapon:Weapon
var invincible_time := 0.0
var hurt_time := 0.0

@onready var sprite: SpriteCharacter = $Sprite
@onready var hitbox: Hitbox = $Hitbox


func _ready() -> void:
	# Hitbox bawaan scene bertim netral; samakan dengan tim karakter
	# supaya aturan teman/lawan (friendly fire) bekerja.
	if team:
		hitbox.team = team
	hitbox.damage_received.connect(take_damage)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	update_invincibility(delta)
	match state:
		State.IDLE:
			if move_vector.length():
				sprite.anim = SpriteCharacter.Anim.MOVING
				velocity = velocity.move_toward(move_vector*speed,acceleration*delta)
			else:
				sprite.anim = SpriteCharacter.Anim.IDLE
				velocity = velocity.move_toward(Vector2.ZERO,deceleration*delta)
		State.HURT:
			hurt_time -= delta
			velocity = velocity.move_toward(Vector2.ZERO,deceleration*delta)
			if hurt_time <= 0.0:
				state = State.IDLE
		State.ATTACK, State.DEAD:
			velocity = velocity.move_toward(Vector2.ZERO,deceleration*delta)
	move_and_slide()


# ---------------------------------------------------------------- Serangan

func equip_weapon(resource_weapon:ResourceWeapon) -> void:
	if !weapon:
		weapon = WEAPON_SCENE.instantiate()
		# Titik pusat badan (sprite karakter digeser 6px ke atas dari kaki)
		weapon.position = Vector2(0,-5)
		add_child(weapon)
		weapon.slash_finished.connect(on_slash_finished)
	weapon.team = team
	weapon.resource_weapon = resource_weapon


## Tebas ke arah hadap karakter. Dipanggil manual oleh pemain (HumanController).
func attack() -> void:
	if state != State.IDLE or !weapon or !weapon.resource_weapon:
		return
	state = State.ATTACK
	var dir := snap_direction(sprite.direction)
	sprite.direction = dir
	sprite.anim = SpriteCharacter.Anim.ATTACK
	weapon.slash(dir)


func on_slash_finished() -> void:
	if state == State.ATTACK:
		state = State.IDLE


## Bulatkan arah ke 4 arah, sama seperti pemilihan frame sprite karakter
func snap_direction(dir:Vector2) -> Vector2:
	if dir.length() < 0.1:
		return Vector2.DOWN
	var quarter:int = posmod(int(round(rad_to_deg(dir.angle())/90.0)),4)
	match quarter:
		0:
			return Vector2.RIGHT
		1:
			return Vector2.DOWN
		2:
			return Vector2.LEFT
		_:
			return Vector2.UP


# ------------------------------------------------------------------- Nyawa

## Beri karakter ini nyawa sehingga bisa terluka dan mati
func setup_life(resource_life:ResourceLife) -> void:
	life = resource_life


func take_damage(damage:ResourceDamage,from_pos := Vector2.ZERO) -> void:
	if !life or !damage:
		return
	if state == State.DEAD or invincible_time > 0.0:
		return
	life.damage(damage.amount)
	damaged.emit(damage.amount)
	if !life.is_alive():
		die()
		return
	invincible_time = invincibility_time
	if weapon:
		weapon.cancel()
	state = State.HURT
	hurt_time = HURT_TIME
	if damage.push_force:
		velocity = from_pos.direction_to(global_position)*damage.push_force
	flash_hit()


func die() -> void:
	if state == State.DEAD:
		return
	state = State.DEAD
	if weapon:
		weapon.cancel()
	sprite.anim = SpriteCharacter.Anim.DEAD
	sprite.modulate.a = 1.0
	sprite.self_modulate = Color.WHITE
	hitbox.set_deferred("monitorable",false)
	died.emit()


func flash_hit() -> void:
	sprite.self_modulate = Color(3.0,0.6,0.6)
	var tween := create_tween()
	tween.tween_property(sprite,"self_modulate",Color.WHITE,0.25)


## Berkedip selama kebal
func update_invincibility(delta:float) -> void:
	if invincible_time <= 0.0:
		return
	invincible_time -= delta
	if invincible_time <= 0.0:
		invincible_time = 0.0
		sprite.modulate.a = 1.0
		return
	sprite.modulate.a = 0.35 if int(invincible_time*16.0) % 2 == 0 else 1.0


# ---------------------------------------------------------------- Teleport

func teleport(target_teleporter:Teleporter,offset_position:Vector2):
	if just_teleport:
		return
	global_position = target_teleporter.global_position+offset_position+(target_teleporter.direction*Vector2(25,25))
	just_teleport = true
	for camera in get_tree().get_nodes_in_group("camera"):
		camera.teleport_to(global_position)
	await get_tree().create_timer(0.1,false).timeout
	just_teleport = false
	teleported.emit()
