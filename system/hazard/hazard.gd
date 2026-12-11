extends Area2D
class_name Hazard
## Rintangan dasar. Melukai Hitbox apa pun (kecuali satu tim) yang menyentuhnya.
## Dicek tiap frame fisika, jadi pemain yang berdiri di dalamnya tetap kena
## lagi begitu masa kebalnya habis.


const HITBOX_LAYER := 3
const ENEMY_TEAM := preload("res://content/team/enemy_team.tres")

@export var damage:ResourceDamage
@export var team:ResourceDamageTeam = ENEMY_TEAM
## Hanya melukai saat aktif
@export var active := true:
	set(v):
		active = v
		if is_inside_tree():
			set_deferred("monitoring",active)


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(HITBOX_LAYER,true)
	monitorable = false
	monitoring = active
	if !damage:
		damage = ResourceDamage.new()
		damage.amount = 2
		damage.push_force = 150


func _physics_process(_delta: float) -> void:
	if !monitoring:
		return
	for area in get_overlapping_areas():
		if area is Hitbox:
			hurt(area)


func hurt(target:Hitbox) -> void:
	if target.team and team:
		if target.team == team or target.team.is_ally(team):
			return
	target.take_damage(damage,global_position)
