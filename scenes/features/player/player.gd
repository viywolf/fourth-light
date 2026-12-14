extends CharacterBody3D

@onready var glider_model: Node3D = $PlayerModel/GliderModel

var is_movement_disabled: bool = false

var player_model_animation_player: AnimationPlayer
var playing_jump_anim: bool = false

var movement_direction: Vector3
var camera_direction: Vector3

var current_camera_pov: int = 3

var raw_input: Vector2

var speed: float = 8
var jump_velocity: float = 22

var rotation_speed: float = 12

var gravity: float = 110

var acceleration: float = 25
var deceleration: float = 50

var last_move_direction: Vector3 = Vector3.BACK
var last_travelled_position: Vector3

var saved_position: Vector3

#region - Jumping Variables

var jump_held_time: float = 0
var min_jump_hold_multiplier: float = 0.2
var max_jump_hold_multiplier: float = 1.5

## To limit how much holding space can go against gravity
var max_jump_hold_velocity_increase: float = jump_velocity
var cur_jump_hold_velocity_increase: float = 0

var jumps_left: int = 1

var jump_timer: float = 0
var jump_cooldown: float = 0.1

var coyote_timer: float = 0
var coyote_time: float = 0.15

#endregion

#region - Gliding Variables

var is_gliding_temp_enabled := false
var is_gliding_enabled := false
var is_gliding := false

var glide_max_speed: float = 35
var glide_starting_speed: float = 5
var glide_speed: float = 10
var glide_speed_y: float = 0
var glide_speed_retainment_rate: float = 0.25
var glide_turning_speed_decrease: float = 150
var glide_gravity: float = 10

var yaw_difference: float = 0
var previous_yaw: float = 0

#endregion

#region - Swimming Variables

var bob_velocity: float = 5

var is_diving := false
var dive_timer: float = 0
var dive_time: float = 1
var dive_speed: float = 15

var swim_speed: float = 10
var swim_acceleration: float = 6
var swim_deceleration: float = 8
var swim_rise_speed: float = 1
var swim_sink_speed: float = 0.5
var swim_max_vertical_speed: float = 10

#endregion

#region

var is_hanging_on_ledge: bool = false

#endregion

func _ready() -> void:
	GameStatus.is_paused = false
	PhysicsServer3D.set_active(true)
	ItemInteractions.is_holding_item = false
	PlayerInformation.player = self
	
	player_model_animation_player = $PlayerModel.get_node("AnimationPlayer")
	
	load_data()
	$WornItems.rewear_items()


var player_customisation_scene_res: PackedScene = load("res://scenes/features/player_customisation/player_customisation.tscn")
var player_customisation_scene: Node = null
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("1") and GameStatus.is_important_ui_active == false:
		change_camera(1)
	if Input.is_action_just_pressed("3") and GameStatus.is_important_ui_active == false:
		change_camera(3)
	if Input.is_action_just_pressed("2"):
		if player_customisation_scene == null and GameStatus.is_important_ui_active == false:
			change_camera(3)
			player_customisation_scene = (player_customisation_scene_res.instantiate())
			add_child(player_customisation_scene)
		else:
			if player_customisation_scene != null:
				player_customisation_scene.delete_self()
				
	# TODO : delte this
	if Input.is_action_just_pressed("ui_up"):
		PlayerInformation.coins += 100


func _physics_process(delta: float) -> void:
	if GameStatus.is_paused:
		return
		
	if is_movement_disabled:
		return
		
	if is_gliding == false and PlayerInformation.player_in_water == false:
		saved_position = self.global_position
		
	var current_camera: Camera3D = get_viewport().get_camera_3d()
		
	last_travelled_position = self.global_position
		
	# Get basic inputs
	raw_input = Input.get_vector("left", "right", "forward", "backward")
	var local_forward: Vector3 = current_camera.global_basis.z
	var local_right: Vector3 = current_camera.global_basis.x
	
	camera_direction = -current_camera.global_basis.z
	movement_direction = (local_forward * raw_input.y) + (local_right * raw_input.x)
	yaw_difference = previous_yaw - self.rotation.y
	previous_yaw = self.rotation.y
	
	if self.global_position.y < -50:
		self.global_position.y = 150
	
	# Gliding
	
	if Input.is_action_just_pressed("movement_ability"):
		if is_gliding_enabled or is_gliding_temp_enabled:
			is_gliding = !is_gliding
		if is_gliding == true:
			glider_model.show()
		else:
			stop_gliding()
		glide_speed = glide_starting_speed
		glide_speed_y = 0
		
		
	# Swimming
			
	if Input.is_action_just_pressed("movement_ability") and PlayerInformation.player_in_water:
		is_diving = true
		PlayerInformation.player_on_water = false
		PlayerInformation.player_under_water = true
		dive_timer = dive_time
		
	
	if is_diving:
		print("dive????")
		dive_into_water(delta)
		swim_movement(delta)
	elif PlayerInformation.player_on_water:
		stay_above_water(delta)
		swim_movement(delta)
	elif PlayerInformation.player_in_water:
		swim_movement(delta)
	elif is_gliding:
		glide_movement(delta)
	else:
		ground_movement(delta)
		
	# Rotation towards direction of movement
	
	if current_camera_pov == 1:
		return
	
	if !is_gliding:
		if movement_direction.length() > 0.2:
			last_move_direction = movement_direction
		var target_angle: float = Vector3.BACK.signed_angle_to(last_move_direction, Vector3.UP)
		self.global_rotation.y = lerp_angle(self.global_rotation.y, target_angle, rotation_speed * delta)
	elif is_gliding:
		self.global_rotation.y = current_camera.global_rotation.y + PI


# Movement

func ground_movement(delta: float) -> void:
	movement_direction.y = 0.0
	movement_direction = movement_direction.normalized()
	
	var sprint_multiplier: float = 1
	if Input.is_action_pressed("shift"):
		sprint_multiplier = 1.5
	
	if raw_input != Vector2.ZERO:
		self.velocity = velocity.move_toward(movement_direction * speed * sprint_multiplier, acceleration * delta)
	else:
		self.velocity = velocity.move_toward(Vector3.ZERO, deceleration * delta)
		
	if PlayerInformation.player_in_water:
		self.velocity /= 5
	
	if is_on_floor() == false:
		self.velocity.y = move_toward(self.velocity.y, -gravity, gravity * delta)
		coyote_timer -= delta
		play_animation_jump_fall()
	else:
		coyote_timer = coyote_time
		jumps_left = 1
		jump_timer -= delta
		jump_held_time = 0
		cur_jump_hold_velocity_increase = 0
		playing_jump_anim = false
		
	set_animation_speed(sprint_multiplier)
		
	if is_on_floor() and not self.velocity.is_equal_approx(Vector3.ZERO):
		if $AudioStreamPlayer3D.playing == false:
			$AudioStreamPlayer3D.play()
		if ItemInteractions.is_holding_item:
			play_animation_run_hold()
		else:
			play_animation_run()
	else:
		$AudioStreamPlayer3D.stop()
		if ItemInteractions.is_holding_item:
			play_animation_idle_hold()
		else:
			play_animation_idle()
		
	var is_starting_jump: bool = (
		Input.is_action_pressed("jump") 
		and coyote_timer > 0
		and jumps_left > 0
		and jump_timer <= 0
		)
		
	var is_ending_jump: bool = Input.is_action_just_released("jump")
	
	var is_holding_jump: bool = Input.is_action_pressed("jump") 
	
	if jump_held_time > max_jump_hold_multiplier:
		is_ending_jump = true
	
	if is_starting_jump:
		jumps_left -= 1
		jump_timer = jump_cooldown
		self.velocity.y += jump_velocity
		play_animation_jump_start()
		playing_jump_anim = true
		
	if is_holding_jump and cur_jump_hold_velocity_increase <= max_jump_hold_velocity_increase:
		jump_held_time += delta
		# Limit the jump held time multiple
		jump_held_time += min_jump_hold_multiplier
		jump_held_time = clampf(jump_held_time, min_jump_hold_multiplier, max_jump_hold_multiplier)
		self.velocity.y += jump_held_time
		cur_jump_hold_velocity_increase += jump_held_time
		play_animation_jump_rise()
		
	if is_ending_jump:
		jump_held_time = 0
	
		
	move_and_slide()
	

func glide_movement(delta: float) -> void:
	if is_on_floor():
		stop_gliding()
		
	play_animation_glide()
		
	var face_direction_up = Vector3.UP.dot(camera_direction)
	var face_direction_down = Vector3.DOWN.dot(camera_direction)
	if face_direction_up > 0: #Looking above the horizon
		# Glide speed decreases towards 0
		var glide_speed_diff: float = glide_speed - move_toward(glide_speed, 0, gravity * delta * glide_speed_retainment_rate * face_direction_up)
		glide_speed = move_toward(glide_speed, 0, gravity * delta * glide_speed_retainment_rate * face_direction_up)
		glide_speed_y -= glide_speed_diff / glide_speed_retainment_rate * delta
	else:
		# Glide speed increases based on how much it is facing down (0 to 1)
		glide_speed += face_direction_down * delta * (glide_max_speed)
		if glide_speed > 2:
			glide_speed_y = move_toward(glide_speed_y, 0, gravity * delta * glide_speed_retainment_rate)
		else:
			glide_speed_y -= gravity * delta * glide_speed_retainment_rate
	
	glide_speed = clampf(glide_speed, 0, glide_max_speed)
	if glide_speed < 2:
		glide_speed_y -= glide_gravity * delta
		glide_speed_y = clampf(glide_speed_y, -glide_gravity, glide_speed_y)
	
	self.velocity = velocity.move_toward(camera_direction * glide_speed, acceleration * delta)
	self.velocity.y += glide_speed_y / 5
	self.velocity.y = clampf(self.velocity.y, -glide_gravity, self.velocity.y)
	
	if is_equal_approx(self.velocity.y, -gravity):
		stop_gliding()
	move_and_slide()
	
	
func stop_gliding() -> void:
	is_gliding = false
	glider_model.hide()


func stay_above_water(delta: float) -> void:
	if PlayerInformation.player_on_water:
		self.velocity.y = 0
	if PlayerInformation.player_head_under_water and PlayerInformation.player_under_water == false:
		self.velocity.y = bob_velocity * delta
	play_animation_swim_idle()


func dive_into_water(delta: float) -> void:
	self.velocity.y = -dive_speed
	dive_timer -= delta
	if dive_timer <= 0:
		is_diving = false

	
func swim_movement(delta: float) -> void:
	movement_direction = movement_direction.normalized()
	if raw_input != Vector2.ZERO:
		self.velocity = velocity.move_toward(movement_direction * swim_speed, swim_acceleration * delta)
		play_animation_swim_move()
	else:
		self.velocity = velocity.move_toward(Vector3.ZERO, swim_deceleration * delta)
		play_animation_swim_idle()
	
	if PlayerInformation.player_under_water:
		if Input.is_action_pressed("jump"):
			self.velocity.y += swim_rise_speed
		elif Input.is_action_pressed("shift"):
			self.velocity.y -= swim_sink_speed
		
	self.velocity.y = clampf(self.velocity.y, -swim_max_vertical_speed, swim_max_vertical_speed)
		
	move_and_slide()
	


# Animations


func set_animation_speed(new_speed: float) -> void:
	player_model_animation_player.speed_scale = new_speed


func play_animation_idle() -> void:
	if playing_jump_anim: return
	player_model_animation_player.play("idle")

func play_animation_idle_hold() -> void:
	if playing_jump_anim: return
	player_model_animation_player.play("idle_hold")

func play_animation_run() -> void:
	if playing_jump_anim: return
	player_model_animation_player.play("run")

func play_animation_run_hold() -> void:
	if playing_jump_anim: return
	player_model_animation_player.play("run_hold")

func play_animation_jump_start() -> void:
	player_model_animation_player.play("jump_start")

func play_animation_jump_rise() -> void:
	if player_model_animation_player.current_animation != "jump_start":
		player_model_animation_player.play("jump_up")

func play_animation_jump_fall() -> void:
	player_model_animation_player.play("jump_fall")
	
func play_animation_swim_idle() -> void:
	player_model_animation_player.play("swim_idle")

func play_animation_swim_move() -> void:
	player_model_animation_player.play("swim_move")
	
func play_animation_glide() -> void:
	player_model_animation_player.play("glide")


func _on_ledge_collider_is_on_ledge(is_on_ledge: bool) -> void:
	if is_on_ledge:
		is_hanging_on_ledge = true
		# TODO Do ledge stuff
	else:
		is_hanging_on_ledge = false



func save() -> Dictionary:
	return {
		"filename": self.scene_file_path,
		"position_x": self.saved_position.x,
		"position_y": self.saved_position.y,
		"position_z": self.saved_position.z,
		"is_gliding_enabled": self.is_gliding_enabled,
	}


func load_data() -> void:
	var data: Dictionary = SaveFile.get_save_data(self.scene_file_path)[0]
	for key in data.keys():
		match key:
			"position_x":
				self.global_position.x = data[key]
			"position_y":
				self.global_position.y = data[key]
			"position_z":
				self.global_position.z = data[key]
			"is_gliding_enabled":
				self.is_gliding_enabled = data[key]


func change_camera(camera_pov: int) -> void:
	current_camera_pov = camera_pov
	if camera_pov == 1:
		$FirstPersonPOVCamera.is_camera_active = true
		$PlayerModel.hide()
	elif camera_pov == 3:
		$FirstPersonPOVCamera.is_camera_active = false
		$PlayerModel.show()


func get_head_position() -> Node3D:
	return $HeadPosition
