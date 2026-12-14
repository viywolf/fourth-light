## Base class for creatures
class_name Creature
extends CharacterBody3D

@export var max_velocity := Vector3(3, 3, 3)


func _physics_process(delta: float) -> void:
	self.velocity.x += randf_range(-3, 3) * delta
	self.velocity.z += randf_range(-3, 3) * delta
	self.velocity.x = clampf(self.velocity.x, -max_velocity.x, max_velocity.x)
	self.velocity.z = clampf(self.velocity.z, -max_velocity.z, max_velocity.z)

	var facing_angle = atan2(velocity.x, velocity.z)
	self.rotation.y = lerp_angle(rotation.y, facing_angle, delta)
	
	move_and_slide()
