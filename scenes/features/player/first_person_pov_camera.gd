extends Camera3D

var is_camera_active: bool = false

var camera_input_direction := Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventMouseMotion
		and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED):
			camera_input_direction = event.screen_relative * Settings.mouse_sensitivity
			
			
func _physics_process(delta: float) -> void:
	if is_camera_active:
		self.make_current()
	else:
		self.clear_current()
	
	self.rotation.x -= camera_input_direction.y * delta
	self.rotation.x = clamp(self.rotation.x, -PI / 3.0, PI / 3.0)
	self.rotation.y -= camera_input_direction.x * delta
	camera_input_direction = Vector2.ZERO
