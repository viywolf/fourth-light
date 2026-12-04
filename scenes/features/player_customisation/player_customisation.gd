extends CanvasLayer

@onready var customise_camera: Camera3D = $CustomiseCamera

var is_initial_camera_animation_complete: bool = false

var player: CharacterBody3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player = PlayerInformation.player
	player.is_movement_disabled = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _physics_process(delta: float) -> void:
	if is_initial_camera_animation_complete:
		position_camera()


func delete_self() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.is_movement_disabled = false
	queue_free()


func position_camera() -> void:
	#customise_camera.global_basis.z = player.global_basis.z
	customise_camera.global_position = player.global_position
	customise_camera.global_position.x += 0.5
	customise_camera.global_position.y += 0.3
	customise_camera.global_position.z += 1
	
	# Position player
	
	player.global_rotation.y = (PI/4)
	
