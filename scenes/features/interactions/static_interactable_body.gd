@abstract class_name StaticInteractableBody
extends Node3D

@export var is_interactable: bool = true

@export var object_type: String

var object_id: String

@abstract func do_interaction() -> bool

func _ready() -> void:
	object_id = str(self)
	if object_type == "":
		printerr("Object " + str(self) + " has no object type")
