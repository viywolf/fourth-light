extends StaticInteractableBody

@onready var apple_scene: PackedScene = preload("res://scenes/features/interactions/interactable_objects/apple.tscn")
@onready var mesh_size: Vector3 = $MeshInstance3D.mesh.get_aabb().size * $MeshInstance3D.scale

@export var apples_left: int = 5

func do_interaction() -> bool:
	shake_tree()
	return false


func shake_tree() -> void:
	var tween := get_tree().create_tween()
	tween.tween_property(self, "scale", Vector3(0.95, 1.15, 0.95), 0.2)
	tween.tween_property(self, "scale", Vector3(1.15, 0.95, 1.15), 0.1)
	tween.tween_property(self, "scale", Vector3(0.98, 1.1, 0.98), 0.25)
	tween.tween_property(self, "scale", Vector3(1.1, 0.98, 1.1), 0.15)
	tween.tween_property(self, "scale", Vector3(1, 1, 1), 0.2)
	
	if apples_left > 0:
		spawn_new_apple()
		apples_left -= 1
		
	await tween.finished
	PlayerInformation.player_controller.get_node("InteractionUI").add_interactable_button(self.object_id, str(self), self.object_type)
	


func spawn_new_apple() -> void:
	var new_apple: RigidBody3D = apple_scene.instantiate()
	new_apple.add_to_group("interactables")
	get_parent().add_sibling(new_apple)
	new_apple.global_position = $SpawnPositions.get_children().pick_random().global_position
