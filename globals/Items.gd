extends Node


enum WearableItems{
	NAME, DESCRIPTION, POSITION, FILE
}


const WEARABLE_ITEMS: Array[Array] = [
	["Apple", "A round, red and yellow apple. You can wear it if you want.", "head", "res://assets/blender/exports/apple.glb"],
	["Straw Hat", "A hat that claims to be made of straw, but suspiciously looks like mud.", "head", "res://assets/blender/exports/straw_hat.glb"],
	["Name","Description here", "head", "res://assets/blender/exports/apple.glb"],
]

var unlocked_wearable_items: Array = [
	0,
]


func convert_saved_unlocked_items_array_to_int() -> void:
	for i in range(unlocked_wearable_items.size()):
		unlocked_wearable_items[i] = int(unlocked_wearable_items[i])


func save() -> Dictionary:
	return {
		"filename": "Items",
		"unlocked_wearable_items": unlocked_wearable_items,
	}


func load_data() -> void:
	var data: Dictionary = SaveFile.get_save_data("Items")[0]
	for key in data.keys():
		match key:
			"unlocked_wearable_items": 
				unlocked_wearable_items = data[key]
	convert_saved_unlocked_items_array_to_int()
