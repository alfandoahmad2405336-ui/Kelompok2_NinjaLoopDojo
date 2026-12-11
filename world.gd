extends Node2D


signal restart_requested
signal quit_to_menu_requested

const PLAYER_MAX_LIFE := 12
## Jeda sebelum layar kalah muncul setelah pemain mati
const GAME_OVER_DELAY := 1.3

@export var starting_map:PackedScene
@export var stating_weapon:ResourceWeapon

var map:Map
var player:Character

@onready var rain: GPUParticles2D = %Rain
@onready var snow: GPUParticles2D = %Snow
@onready var cloud: GPUParticles2D = %Cloud
@onready var leaf: GPUParticles2D = %Leaf
@onready var raylight: GPUParticles2D = %Raylight
@onready var fog: TextureRect = %Fog

@onready var transition: ColorRect = %Transition
@onready var music: AudioStreamPlayer = %Music
@onready var color_correction: ColorRect = %ColorCorrection
@onready var camera_grid: CameraGrid = %CameraGrid
@onready var pivot: Node2D = %Pivot
@onready var player_ui: PlayerUi = %PlayerUi
@onready var pause_menu: PauseMenu = %PauseMenu
@onready var game_over_screen: GameOverScreen = %GameOverScreen


func _ready():
	generate_map(starting_map)
	camera_grid.animation_finished.connect(on_camera_animation_finished)
	setup_player()
	HazardSpawner.populate(map.tilemap,player.global_position)

	pause_menu.restart_requested.connect(func(): restart_requested.emit())
	pause_menu.quit_to_menu_requested.connect(func(): quit_to_menu_requested.emit())
	game_over_screen.retry_requested.connect(func(): restart_requested.emit())
	game_over_screen.quit_to_menu_requested.connect(func(): quit_to_menu_requested.emit())


func on_camera_animation_finished():
	pivot.position = camera_grid.global_position


func generate_map(map_scene:PackedScene):
	if map:
		map.queue_free()
	map = starting_map.instantiate()
	add_child(map)
	map.environment_area.environment_changed.connect(apply_environment)


## Beri pemain nyawa, senjata awal, dan hubungkan ke HUD
func setup_player():
	player = get_tree().get_first_node_in_group("player")
	# Pakai karakter yang dipilih di layar pilih karakter
	CharacterRoster.apply_to(player)
	var life := ResourceLife.new()
	life.max_life = PLAYER_MAX_LIFE
	player.setup_life(life)
	player.equip_weapon(stating_weapon)
	player.died.connect(on_player_died)
	player_ui.resource_life = life


func on_player_died():
	# Matikan menu jeda lalu tampilkan layar kalah setelah animasi mati sempat terlihat
	pause_menu.enabled = false
	await get_tree().create_timer(GAME_OVER_DELAY).timeout
	game_over_screen.open()


func apply_environment(resource_environment:ResourceEnvironment):
	# METEO
	if !resource_environment:
		return
	rain.emitting = ResourceEnvironment.Meteo.RAIN in resource_environment.meteo_list
	snow.emitting = ResourceEnvironment.Meteo.SNOW in resource_environment.meteo_list
	cloud.emitting = ResourceEnvironment.Meteo.CLOUD in resource_environment.meteo_list
	leaf.emitting = ResourceEnvironment.Meteo.LEAF in resource_environment.meteo_list
	fog.active = ResourceEnvironment.Meteo.FOG in resource_environment.meteo_list
	raylight.emitting = ResourceEnvironment.Meteo.RAY in resource_environment.meteo_list
	# MUSIC
	if resource_environment.music:
		music.change_music(resource_environment.music)
	else:
		music.stop_music()
	
	# GRADIENT
	color_correction.gradient = resource_environment.color_gradient


func play_transition(type:Transition.Type):
	transition
