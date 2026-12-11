extends Node


enum WearableItems{
	NAME, DESCRIPTION, POSITION, FILE
}


const WEARABLE_ITEMS: Array[Array] = [
	["Apple", "It's an apple you found on the ground!", "head", "res://assets/blender/exports/apple.glb"],
	["Name","Description here", "head", "res://assets/blender/exports/apple.glb"],
]

var unlocked_wearable_items: Array[Array] = [
	["Apple", "It's an apple you found on the ground!", "head", "res://assets/blender/exports/apple.glb"],
]
