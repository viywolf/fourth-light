## This is connected to the player!!!
extends Area3D

## This is connected to player_controller.gd's manage_new_interactable_object
signal object_passed_interaction_zone(object_name: String, object_id: String, entered_zone: bool, object_type: String)


func _on_body_entered(body: Node3D) -> void:
	var body_is_interactable_value: Variant = body.get("is_interactable")
	if body_is_interactable_value == false or body_is_interactable_value == null:
		return
	if body is MoveableInteractableObject or body is StaticInteractableBody:
		object_passed_interaction_zone.emit(body.name, str(body.object_id), true, body.object_type)
	if body is NPC:
		object_passed_interaction_zone.emit(body.npc_name, str(body), true, body.npc_name)


func _on_body_exited(body: Node3D) -> void:
	var body_is_interactable_value: Variant = body.get("is_interactable")
	if body_is_interactable_value == false or body_is_interactable_value == null:
		return
	if body is MoveableInteractableObject or body is StaticInteractableBody:
		object_passed_interaction_zone.emit(body.name, str(body.object_id), false, body.object_type)
	if body is NPC:
		object_passed_interaction_zone.emit(body.npc_name, str(body), false, body.npc_name)


# This doesnt do anything anyways
func _on_area_entered(area: Area3D) -> void:
	print(area)
	print("ajsof")
	print(type_string(typeof(area.get_parent())))
	if area.get_parent() is StaticInteractableBody:
		print("Found a static interactable body")
		var body: StaticInteractableBody = area.get_parent()
		var body_is_interactable_value: bool = body.get("is_interactable")
		if body_is_interactable_value == false:
			return
		object_passed_interaction_zone.emit(body.name, str(body.object_id), true, body.object_type)


func _on_area_exited(area: Area3D) -> void:
	if area.get_parent() is StaticInteractableBody:
		var body: StaticInteractableBody = area.get_parent()
		var body_is_interactable_value: bool = body.get("is_interactable")
		if body_is_interactable_value == false:
			return
		object_passed_interaction_zone.emit(body.name, str(body.object_id), false, body.object_type)
