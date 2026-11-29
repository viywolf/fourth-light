extends Node3D

@onready var apple_scene: PackedScene = preload("res://scenes/features/interactions/interactable_objects/apple.tscn")

func _ready() -> void:
	load_data()

func save() -> Array[Dictionary]:
	var save_dictionary: Array[Dictionary]
	
	var all_nodes: Array[Node] = ItemInteractions.find_item_node_from_type("apple")
	for i in range(all_nodes.size()):
		var cur_node_save_values: Dictionary = {
			"filename": all_nodes[i].scene_file_path,
			"id": i,
			"position_x": all_nodes[i].global_position.x,
			"position_y": all_nodes[i].global_position.y,
			"position_z": all_nodes[i].global_position.z,
			"rotation_x": all_nodes[i].rotation.x,
			"rotation_y": all_nodes[i].rotation.y,
			"rotation_z": all_nodes[i].rotation.z,
		}
		save_dictionary.push_back(cur_node_save_values)
		
	return save_dictionary


func load_data() -> void:
	var data: Array[Dictionary] = SaveFile.get_save_data("res://scenes/features/interactions/interactable_objects/apple.tscn")
	print("Object spawner: ")
	print(data)
	for dict: Dictionary in data:
		print(dict)
		if dict.has("id") == false:
			continue
		var new_apple: MoveableInteractableObject = apple_scene.instantiate()
		add_sibling.call_deferred(new_apple)
		await get_tree().process_frame
		for key in dict.keys():
			match key:
				"position_x":
					new_apple.global_position.x = dict[key]
				"position_y":
					new_apple.global_position.y = dict[key]
				"position_z":
					new_apple.global_position.z = dict[key]
				"rotation_x": 
					new_apple.rotation.x = dict[key]
				"rotation_y": 
					new_apple.rotation.y = dict[key]
				"rotation_z": 
					new_apple.rotation.z = dict[key]
