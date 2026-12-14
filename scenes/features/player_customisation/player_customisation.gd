extends CanvasLayer

@onready var customise_camera: Camera3D = $CustomiseCamera
@onready var grid_container: GridContainer = $Control/InventoryItemsContainer/ScrollContainer/VBoxContainer/GridContainer

@onready var item_information_container: Panel = $Control/ItemInformationContainer
@onready var name_label: Label = $Control/ItemInformationContainer/HBoxContainer/VBoxContainer/NameLabel
@onready var desc_label: Label = $Control/ItemInformationContainer/HBoxContainer/VBoxContainer/DescLabel
@onready var preview_texture_rect: TextureRect = $Control/ItemInformationContainer/HBoxContainer/VBoxContainer2/PreviewTextureRect
@onready var wear_button: Button = $Control/ItemInformationContainer/HBoxContainer/VBoxContainer2/WearButton

# Use this to preview images before wearing it
# Maybe also add a wear indication on the item slot
var saved_item_and_pos: Array = []

var is_initial_camera_animation_complete: bool = false

var player: CharacterBody3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameStatus.is_important_ui_active = true
	player = PlayerInformation.player
	player.is_movement_disabled = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	fill_wearable_items_slots()
	do_starting_camera_animation()
	

## Captures the mouse, enables player movement, and queue itself to be freed
func delete_self() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.is_movement_disabled = false
	GameStatus.is_important_ui_active = false
	queue_free()


## TODO: When rotating the player to face the camera, if you
## exit out the menu too quickly it will continue rotating despite you moving
func do_starting_camera_animation() -> void:
	customise_camera.global_transform = get_viewport().get_camera_3d().global_transform
	customise_camera.make_current()
	
	var tween := get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_ELASTIC)
	
	tween.tween_property(customise_camera, "global_position", get_camera_position(), 2)
	tween.parallel().tween_property(customise_camera, "global_rotation", Vector3.ZERO, 2)
	tween.parallel().tween_property(player, "global_rotation:y", PI/4, 2)
	
	player.play_animation_idle()
	
	is_initial_camera_animation_complete = true



func get_camera_position() -> Vector3:
	var target_pos: Vector3 =  player.global_position
	target_pos.x += 0.5
	target_pos.y += 0.3
	target_pos.z += 1
	
	return target_pos
	
	
## Adds all unlocked items (and remove button) to the UI
func fill_wearable_items_slots() -> void:
	
	# Add remove button
	var new_button := Button.new()
	new_button.text = "Clear Items"
	
	new_button.size_flags_horizontal = Control.SIZE_FILL
	new_button.size_flags_vertical = Control.SIZE_FILL
	
	new_button.custom_minimum_size = Vector2(140, 140)
	
	new_button.pressed.connect(clear_items.bind("head"))
	
	grid_container.add_child(new_button)
	
	# Add other unlocked wearables
	for i in range(Items.unlocked_wearable_items.size()):
		var cur_item: Array = Items.WEARABLE_ITEMS[Items.unlocked_wearable_items[i]]
		new_button = Button.new()
		new_button.text = cur_item[Items.WearableItems.NAME]
		
		new_button.size_flags_horizontal = Control.SIZE_FILL
		new_button.size_flags_vertical = Control.SIZE_FILL
		
		new_button.custom_minimum_size = Vector2(140, 140)
		
		new_button.pressed.connect(show_item_information.bind(cur_item))
		
		grid_container.add_child(new_button)


## Shows the item information section and fills it accordingly
func show_item_information(item_array: Array) -> void:
	item_information_container.show()
	
	name_label.text = item_array[Items.WearableItems.NAME]
	desc_label.text = item_array[Items.WearableItems.DESCRIPTION]
	
	if wear_button.has_connections("pressed"):
		wear_button.pressed.disconnect(wear_item)
	wear_button.pressed.connect(wear_item.bind(item_array[Items.WearableItems.POSITION], item_array[Items.WearableItems.FILE]))


## Calls the wear_item function on player's WornItems node
func wear_item(item_position: String, item_file: String) -> void:
	PlayerInformation.player.get_node("WornItems").wear_item(item_position, item_file)


func clear_items(item_position: String) -> void:
	PlayerInformation.player.get_node("WornItems").clear_items(item_position)


func _on_back_button_pressed() -> void:
	delete_self()
