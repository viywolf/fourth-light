extends Node

var player: CharacterBody3D
var player_controller: Node3D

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


var currently_worn_items: Dictionary[String, String] = {
	"head": "",
}


var player_in_water: bool = false
var player_under_water: bool = false
var player_on_water: bool = false
var player_head_under_water: bool = false

var coins: int = 50


func save() -> Dictionary:
	return {
		"filename": self.scene_file_path,
		"coins": coins,
		"currently_worn_item_head": currently_worn_items["head"],
	}


func load_data() -> void:
	var data: Dictionary = SaveFile.get_save_data(self.scene_file_path)[0]
	print(data)
	for key in data.keys():
		match key:
			"currently_worn_item_head":
				self.currently_worn_items["head"] = data[key]
			"coins": 
				coins = data[key]
