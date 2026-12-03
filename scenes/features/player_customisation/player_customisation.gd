extends CanvasLayer

@onready var customise_camera: Camera3D = $CustomiseCamera

var player: CharacterBody3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player = PlayerInformation.player


func position_camera() -> void:
	var camera_direction = -%Camera.global_basis.z
	customise_camera.global_basis.z = camera_direction
	customise_camera.global_position = player.global_position
	customise_camera.global_position.x += 2
	customise_camera.global_position.y += 1
	
