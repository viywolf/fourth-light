extends Control

@onready var customise_camera: Camera3D = $CustomCamera

@export var base_object: Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position_camera()
	PlayerInformation.player.is_movement_disabled = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func delete_self() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	PlayerInformation.player.is_movement_disabled = false
	queue_free()


func position_camera() -> void:
	customise_camera.global_basis.z =  base_object.global_basis.z
	customise_camera.global_position = base_object.global_position
	customise_camera.global_position.x += 0.5
	customise_camera.global_position.y += 0.3
	customise_camera.global_position.z += 1
