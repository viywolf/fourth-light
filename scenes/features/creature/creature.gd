## Base class for creatures
class_name Creature
extends CharacterBody3D

@export var max_velocity := Vector3(10, 10, 10)
@export var base_speed: float = 5
@export var gravity: float = 3


var objects_in_sense_area: Dictionary[Node3D, bool] = {
	
}

func _physics_process(delta: float) -> void:
	self.velocity.x += randf_range(-base_speed, base_speed) * delta
	self.velocity.z += randf_range(-base_speed, base_speed) * delta
	
	handle_sensing(delta)
	
	self.velocity.x = clampf(self.velocity.x, -max_velocity.x, max_velocity.x)
	self.velocity.z = clampf(self.velocity.z, -max_velocity.z, max_velocity.z)
	
	self.position.y -= gravity * delta

	# Rotate to movement direction if velocity is high enough
	if self.velocity.x > 0.001 or self.velocity.z > 0.001:
		var facing_angle = atan2(velocity.x, velocity.z)
		self.rotation.y = lerp_angle(rotation.y, facing_angle, 10 * delta)
	
	move_and_slide()
	
	handle_sensing(delta)


func _on_sensing_area_body_entered(body: Node3D) -> void:
	objects_in_sense_area[body] = true


func _on_sensing_area_body_exited(body: Node3D) -> void:
	objects_in_sense_area.erase(body)


func handle_sensing(delta: float) -> void:
	if objects_in_sense_area.get(PlayerInformation.player) != null:
		accel_quickly(delta)
	else:
		return_to_normal_speed()


func slow_to_a_stop(delta: float) -> void:
	self.velocity.x = lerpf(self.velocity.x, 0, 10 * delta)
	self.velocity.z = lerpf(self.velocity.x, 0, 10 * delta)
	
	
func accel_quickly(delta: float) -> void:
	max_velocity = Vector3(10, 10, 10)
	self.velocity.x += randf_range(self.velocity.x - 5, self.velocity.x + 5) * delta
	self.velocity.z += randf_range(self.velocity.z - 5, self.velocity.z + 5) * delta


func return_to_normal_speed() -> void:
	max_velocity = Vector3(3, 3, 3)
