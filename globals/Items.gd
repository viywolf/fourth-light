extends Node


enum WearableItems{
	NAME, DESCRIPTION, POSITION, FILE
}


const WEARABLE_ITEMS: Array[Array] = [
	["Apple", "A round, red and yellow apple. You can wear it if you want.", "head", "res://assets/blender/exports/apple.glb"],
	["Straw Hat", "A hat that claims to be made of straw, but suspiciously looks like mud.", "head", "res://assets/blender/exports/straw_hat.glb"],
	["Name","Description here", "head", "res://assets/blender/exports/apple.glb"],
]

var unlocked_wearable_items: Array[int] = [
	0,
]


func save() -> Dictionary:
	return {
		"filename": self.scene_file_path,
		"unlocked_wearable_items": unlocked_wearable_items,
	}


func load_data() -> void:
	var data: Dictionary = SaveFile.get_save_data(self.scene_file_path)[0]
	for key in data.keys():
		match key:
			"unlocked_wearable_items": 
				unlocked_wearable_items = data[key]
