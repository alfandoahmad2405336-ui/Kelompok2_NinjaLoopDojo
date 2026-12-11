extends Node
class_name HumanController


@export var active := true:
	set(v):
		active = v
		update_process()

@export var action_left := "move_left"
@export var action_right := "move_right"
@export var action_up := "move_up"
@export var action_down := "move_down"
@export var action_attack := "attack"

var parent:Character


func _ready() -> void:
	parent = get_parent()
	update_process()


func update_process():
	if active:
		process_mode = Node.PROCESS_MODE_INHERIT
	else:
		process_mode = Node.PROCESS_MODE_DISABLED


func _process(delta: float) -> void:
	parent.move_vector = Input.get_vector(action_left,action_right,action_up,action_down)


## Tebasan hanya terjadi saat tombol ditekan (bukan ditahan), jadi sepenuhnya manual
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(action_attack) and !event.is_echo():
		parent.attack()
