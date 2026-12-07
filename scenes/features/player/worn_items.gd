extends Node3D

@onready var worn_items_positions: Dictionary[String, Node3D] = {
	"head": $WornItemsPositions/Head
}


## Wears all items in PlayerInformation.currently_worn_items,
## used when loading the game
func rewear_items() -> void:
	print(PlayerInformation.currently_worn_items.keys())
	for item_position in PlayerInformation.currently_worn_items.keys():
		wear_item(item_position, PlayerInformation.currently_worn_items[item_position])


## Replaces the node at the position with the new node,
## removing any previous worn item
func wear_item(item_position: String, item_file: String) -> void:
	if item_file == "":
		return
	
	# TODO temp here
	if item_position != "head":
		print("Item position: " + str(item_position))
		return
	
	if PlayerInformation.currently_worn_items[item_position] != "":
		clear_items(item_position)
		
	
	var item_res: PackedScene = load(item_file)
	if item_res.can_instantiate() == false:
		printerr("Invalid file " + item_file + " attempted to wear")
		return
	var item: Node3D = item_res.instantiate()
	item.process_mode = Node.PROCESS_MODE_DISABLED
	item.position = Vector3.ZERO
	
	worn_items_positions.get(item_position).add_child(item)
	PlayerInformation.currently_worn_items[item_position] = item_file
	PlayerInformation.save()
	
	
func clear_items(item_position: String) -> void:
	var target_node: Node3D = worn_items_positions.get(item_position)
	if target_node == null:
		printerr("Invalid parameter to remove item")
		return
	for child: Node in target_node.get_children():
		child.queue_free()
		
	PlayerInformation.currently_worn_items[item_position] = ""
	PlayerInformation.save()
