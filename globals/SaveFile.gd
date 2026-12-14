extends Node

"""
Save code template


func save() -> Dictionary:
	return {
		"filename": self.scene_file_path,
		"blah_property": 5,
	}


func load_data() -> void:
	var data: Dictionary = SaveFile.get_save_data(self.scene_file_path)[0]
	for key in data.keys():
		match key:
			"blah_property":
				self.blah_property = data[key]


"""


const SAVE_FILE_PATH = "user://save_file.json"

func save_game() -> void:
	print("Saving game")
	
	var save_file = FileAccess.open(SAVE_FILE_PATH, FileAccess.WRITE)
	var save_nodes = get_tree().get_nodes_in_group("saveables")
	
	for node: Node in save_nodes:
		if node.has_method("save"):
			var node_data = node.call("save")
			if node_data is Array:
				for i in range(node_data.size()):
					var json_string: String = JSON.stringify(node_data[i])
					save_file.store_line(json_string)
			elif node_data is Dictionary:
				var json_string: String = JSON.stringify(node_data)
				save_file.store_line(json_string)
			else:
				printerr("Invalid save() return on " + str(node))
		else:
			printerr("Node " + str(node) + " in saveables group does not have save() method")
			
	# Add global data separately
	# Remember to change the SaveFile.get_save_data(get_file_path_i_forgot_the_name)[0] to SaveFile.get_save_data("settings")[0]
	var cur_data = Settings.save()
	var json_string_data = JSON.stringify(cur_data)
	save_file.store_line(json_string_data)
	
	cur_data = PlayerInformation.save()
	json_string_data = JSON.stringify(cur_data)
	save_file.store_line(json_string_data)
	
	cur_data = Items.save()
	json_string_data = JSON.stringify(cur_data)
	save_file.store_line(json_string_data)

func load_game() -> void:
	Settings.load_data()
	PlayerInformation.load_data()
	Items.load_data()
	
	
func get_save_data(scene_path: String = "") -> Array[Dictionary]:
	var save_data: Array[Dictionary] = []
	
	if FileAccess.file_exists(SAVE_FILE_PATH) == false:
		print("No save file exists")
		save_data.push_back({})
		return save_data
		
	var save_file = FileAccess.open(SAVE_FILE_PATH, FileAccess.READ)
	while save_file.get_position() < save_file.get_length():
		var json_string: String = save_file.get_line()
		var json := JSON.new()
		
		var parse_result: Error = json.parse(json_string)
		if not parse_result == OK:
			printerr("JSON parse error: " + str(json.get_error_message()) + " at line " + str(json.get_error_line()))
			continue
			
		var node_data: Dictionary = json.data
		
		# If the data corresponding to the scene path has been found
		if node_data.has("filename") and node_data.get("filename") == scene_path:
			save_data.push_back(node_data)
		
	if save_data.size() == 0:
		save_data.push_back({})
		
	return save_data

func reset_save_data() -> void:
	DirAccess.remove_absolute(SAVE_FILE_PATH)
