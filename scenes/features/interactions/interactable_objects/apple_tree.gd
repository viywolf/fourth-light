extends StaticInteractableBody

@onready var apple_scene: PackedScene = preload("res://scenes/features/interactions/interactable_objects/apple.tscn")
@onready var mesh_size: Vector3 = $MeshInstance3D.mesh.get_aabb().size * $MeshInstance3D.scale

func do_interaction() -> bool:
	shake_tree()
	PlayerInformation.player_controller.get_node("InteractionUI").add_interactable_button(self.object_id, str(self), self.object_type)
	return true


func shake_tree() -> void:
	var tween := get_tree().create_tween()
	tween.tween_property(self, "scale", Vector3(0.95, 1.15, 0.95), 0.3)
	tween.tween_property(self, "scale", Vector3(1.15, 0.95, 1.15), 0.2)
	tween.tween_property(self, "scale", Vector3(0.95, 1.15, 0.95), 0.3)
	tween.tween_property(self, "scale", Vector3(1.15, 0.95, 1.15), 0.2)
	tween.tween_property(self, "scale", Vector3(1, 1, 1), 0.2)
	spawn_new_apple()


func spawn_new_apple() -> void:
	var new_apple: RigidBody3D = apple_scene.instantiate()
	get_parent().add_sibling(new_apple)
	new_apple.global_position = self.global_position
	new_apple.global_position.x -= randf_range(0, mesh_size.x / 2)
	new_apple.global_position.y += randf_range(0, mesh_size.y / 2)
	new_apple.global_position.z += randf_range(0, mesh_size.z / 2)
	print(new_apple.global_position)
