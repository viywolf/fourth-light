## Base class for creatures
class_name Creature
extends CharacterBody3D

@export var max_velocity := Vector3(10, 10, 10)
@export var base_speed: float = 20
@export var gravity: float = 10
@export var jump_velocity: float = 4

@export var default_noise_file: AudioStream = load("res://assets/audio/sfx/click.mp3")

var objects_in_sense_area: Dictionary[Node3D, bool] 

func _ready() -> void:
	$AudioStreamPlayer.stream = default_noise_file

func _physics_process(delta: float) -> void:
	self.velocity.x += randf_range(-base_speed, base_speed) * delta
	self.velocity.z += randf_range(-base_speed, base_speed) * delta
	
	self.velocity.y -= gravity * delta
	if self.is_on_floor():
		self.velocity.y = 0
	
	handle_sensing(delta)
	
	self.velocity.x = clampf(self.velocity.x, -max_velocity.x, max_velocity.x)
	self.velocity.z = clampf(self.velocity.z, -max_velocity.z, max_velocity.z)

	# Rotate to movement direction
	var facing_angle = atan2(velocity.x, velocity.z)
	self.rotation.y = lerp_angle(rotation.y, facing_angle, 10 * delta)
	
	move_and_slide()
	


func _on_sensing_area_body_entered(body: Node3D) -> void:
	objects_in_sense_area[body] = true


func _on_sensing_area_body_exited(body: Node3D) -> void:
	objects_in_sense_area.erase(body)


## Currently makes the creature "panic" when the player is in range
## can also be extened to other stuff (maybe this should be abstract function)
func handle_sensing(delta: float) -> void:
	if objects_in_sense_area.get(PlayerInformation.player) != null:
		accel_quickly(delta)
		if randf() > 0.99 and self.is_on_floor():
			jump()
	else:
		return_to_normal_speed()


func slow_to_a_stop(delta: float) -> void:
	self.velocity.x = lerpf(self.velocity.x, 0, 10 * delta)
	self.velocity.z = lerpf(self.velocity.x, 0, 10 * delta)
	
	
func accel_quickly(delta: float) -> void:
	max_velocity = Vector3(10, 10, 10)
	self.velocity.x += randf_range(-5, self.velocity.x + 5) * delta
	self.velocity.z += randf_range(-5, self.velocity.z + 5) * delta


func return_to_normal_speed() -> void:
	max_velocity = Vector3(3, 3, 3)


func jump() -> void:
	self.velocity.y += jump_velocity + randf_range(-1, 1)
	
	
func spin() -> void:
	pass


func play_default_noise() -> void:
	$AudioStreamPlayer.play()


func _on_noise_timer_timeout() -> void:
	play_default_noise()
	$AudioStreamPlayer/NoiseTimer.start(randf_range(3, 8))
