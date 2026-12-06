extends Node3D

var bodies_in_range: Dictionary[Node3D, bool]


func _physics_process(delta: float) -> void:
	for body in bodies_in_range.keys():
		body.global_position.y += 10 * delta


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == PlayerInformation.player and PlayerInformation.player.is_gliding:
		print("Player in range")
		bodies_in_range[body] = true
	

func _on_area_3d_body_exited(body: Node3D) -> void:
	bodies_in_range.erase(body)
