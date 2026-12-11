@icon("../weapon/icon_weapon.png")
extends Node2D
class_name Weapon
## Senjata yang dipegang karakter. Tidak melukai apa pun sampai slash() dipanggil.
## Saat menebas, area damage aktif sebentar di depan karakter lalu mati lagi,
## jadi rumput hanya terpotong kalau pemain benar-benar menekan tombol serang.


signal slash_started
signal slash_finished

enum State {BACK,ATTACK,PROJECTED,ON_FLOOR}

## Lebar ayunan (radian, +-150 derajat)
const SLASH_ARC := 2.6
const WINDUP_TIME := 0.04
const SWING_TIME := 0.16
const RECOVERY_TIME := 0.12
## Jarak pusat area damage dari tubuh karakter
const REACH := 14.0

@export var resource_weapon:ResourceWeapon:
	set(v):
		resource_weapon = v
		if !is_inside_tree():
			await ready
		if !resource_weapon:
			sprite.texture = null
			damage_area.damage = null
			return
		sprite.texture = resource_weapon.sprite_in_hand
		damage_area.damage = resource_weapon.damage
		update_weapon()
@export var team:ResourceDamageTeam:
	set(v):
		team = v
		if !is_inside_tree():
			await ready
		damage_area.team = team

var direction:= Vector2.DOWN:
	set(v):
		direction = v
		update_weapon()

var state:State = State.BACK:
	set(v):
		state = v
		update_weapon()

var slashing := false
var hit_window_open := false
var hit_list:Array = []
var tween:Tween

@onready var sprite: Sprite2D = $Sprite
@onready var damage_area: DamageArea = $DamageArea


func _ready() -> void:
	# Area damage hanya aktif saat menebas dan hit-nya diatur di bawah,
	# jadi sinyal bawaan area_entered dilepas supaya tidak terhitung dua kali.
	damage_area.monitoring = false
	if damage_area.area_entered.is_connected(damage_area.on_area_entered):
		damage_area.area_entered.disconnect(damage_area.on_area_entered)


func _physics_process(_delta: float) -> void:
	if !hit_window_open:
		return
	# Cek tumpang tindih tiap frame, tiap target hanya kena sekali per tebasan
	for area in damage_area.get_overlapping_areas():
		if area is Hitbox and !hit_list.has(area):
			hit_list.append(area)
			damage_area.on_area_entered(area)


func update_weapon() -> void:
	if !resource_weapon:
		return
	match state:
		State.BACK:
			sprite.visible = false
		_:
			sprite.visible = true


## Mulai satu tebasan ke arah dir (sudah dibulatkan ke 4 arah oleh karakter)
func slash(dir:Vector2) -> void:
	if slashing or !resource_weapon:
		return
	var texture := resource_weapon.sprite
	if !texture:
		texture = resource_weapon.sprite_in_hand
	if !texture:
		return
	slashing = true
	direction = dir
	state = State.ATTACK
	sprite.texture = texture
	# Pegangan senjata di titik pivot, kepala senjata mengarah ke luar
	sprite.offset = Vector2(0.0, -texture.get_height() / 2.0)
	sprite.position = dir * 3.0
	var base_angle := dir.angle() + PI / 2.0
	sprite.rotation = base_angle - SLASH_ARC / 2.0
	damage_area.position = dir * REACH
	damage_area.rotation = dir.angle()
	slash_started.emit()
	tween = create_tween()
	tween.tween_interval(WINDUP_TIME)
	tween.tween_callback(_begin_hit_window)
	tween.tween_property(sprite, "rotation", base_angle + SLASH_ARC / 2.0, SWING_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_end_hit_window)
	tween.tween_interval(RECOVERY_TIME)
	tween.finished.connect(_finish_slash)


## Batalkan tebasan di tengah jalan (misalnya karakter terkena damage)
func cancel() -> void:
	if !slashing:
		return
	if tween:
		tween.kill()
	_end_hit_window()
	_finish_slash()


func _begin_hit_window() -> void:
	hit_list.clear()
	hit_window_open = true
	damage_area.monitoring = true


func _end_hit_window() -> void:
	hit_window_open = false
	damage_area.monitoring = false


func _finish_slash() -> void:
	slashing = false
	state = State.BACK
	slash_finished.emit()


func use_weapon() -> void:
	slash(direction)
