extends Node

var player: CharacterBody3D
var player_controller: Node3D

enum WearableItems{
	NAME, DESCRIPTION, POSITION, FILE
}


var wearable_items: Array[Array] = [
	["Apple", "It's an apple you found on the ground!", "head", "res://assets/blender/exports/apple.glb"],
	["Name","Description here", "head", "res://assets/blender/exports/apple.glb"],
]


var currently_worn_items: Dictionary[String, Node3D] = {
	"head": null,
}
