@abstract class_name StaticInteractableBody
extends AnimatableBody3D

@export var is_interactable: bool = true

@export var object_type: String

var object_id: String

## Remember to add a collision shape for it to be detected and also add it to the group interactables
@abstract func do_interaction() -> bool

func _ready() -> void:
	object_id = str(self)
	if object_type == "":
		printerr("Object " + str(self) + " has no object type")
		
	self.set_collision_layer_value(1, true)
	self.set_collision_layer_value(2, true)
	self.set_collision_layer_value(3, true)
	self.set_collision_mask_value(1, true)
	self.set_collision_mask_value(3, true)
