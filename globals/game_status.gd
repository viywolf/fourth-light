extends Node

var is_paused: bool = false

var is_middle_mouse_pressed: bool = false

var is_talking_to_npc: bool = false

var is_important_ui_active: bool = false

## The player node, which should be automatically set 
## in the player controller _ready()
var player: CharacterBody3D

func get_player_node() -> void:
	player = get_tree().get_first_node_in_group("player")


func pause_game() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameStatus.is_paused = true
	PhysicsServer3D.set_active(false)
	for node in get_tree().get_nodes_in_group("ui"):
		node.hide()
	for node: Timer in get_tree().get_nodes_in_group("timer"):
		node.paused = true
	
	
func resume_game() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	GameStatus.is_paused = false
	PhysicsServer3D.set_active(true)
	for node in get_tree().get_nodes_in_group("ui"):
		node.show()
	for node: Timer in get_tree().get_nodes_in_group("timer"):
		node.paused = false
