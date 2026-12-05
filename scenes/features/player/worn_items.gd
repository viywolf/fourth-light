extends Node3D

@onready var worn_items_positions: Dictionary[String, Node3D] = {
	"head": $WornItemsPositions/Head
}

## Replaces the node at the position with the new node,
## removing any previous worn item
func wear_item(item_position: String, item_file: String) -> void:
	if PlayerInformation.currently_worn_items[item_position] != null:
		clear_items(item_position)
	
	var item_res: PackedScene = load(item_file)
	if item_res.can_instantiate() == false:
		printerr("Invalid file " + item_file + " attempted to wear")
		return
	var item: Node3D = item_res.instantiate()
	item.process_mode = Node.PROCESS_MODE_DISABLED
	item.position = worn_items_positions[item_position].position
	
	self.add_child(item)
	
	
func clear_items(item_position: String) -> void:
	var target_node = worn_items_positions.get(item_position)
	if target_node == null:
		printerr("Invalid parameter to remove item")
		return
	for child: Node in target_node:
		child.queue_free()
