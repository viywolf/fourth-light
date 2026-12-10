extends CanvasLayer

enum{
	NAME, DESC, COST, ITEM_FILE, ITEM_PREVIEW_FILE
}


@onready var grid_container: GridContainer = $ShopItemsContainer/ScrollContainer/VBoxContainer/GridContainer
@onready var item_information_container: Panel = $ItemInformationContainer
@onready var name_label: Label = $ItemInformationContainer/HBoxContainer/VBoxContainer/NameLabel
@onready var desc_label: Label = $ItemInformationContainer/HBoxContainer/VBoxContainer/DescLabel
@onready var buy_button: Button = $ItemInformationContainer/HBoxContainer/BuyButton

@onready var customise_camera: Camera3D = $CustomCamera

@export var base_object: Node3D

var player: CharacterBody3D
var is_initial_camera_animation_complete: bool = false


var shop_items: Array[ShopItem]


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameStatus.is_important_ui_active = true
	player = PlayerInformation.player
	player.is_movement_disabled = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	fill_shop_items_slots()
	do_starting_camera_animation()
	$CoinsLabel.text = "Coins: " + str(PlayerInformation.coins)
	

## Captures the mouse, enables player movement, and queue itself to be freed
func delete_self() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.is_movement_disabled = false
	GameStatus.is_important_ui_active = false
	queue_free()


func do_starting_camera_animation() -> void:
	customise_camera.global_transform = get_viewport().get_camera_3d().global_transform
	customise_camera.make_current()
	
	var tween := get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(customise_camera, "global_position", get_camera_position(), 5)
	tween.parallel().tween_property(customise_camera, "global_rotation", Vector3(0, 0, 0), 5)
	tween.parallel().tween_property(player, "global_rotation:y", PI/4, 5)
	
	player.play_animation_idle()
	
	is_initial_camera_animation_complete = true



func get_camera_position() -> Vector3:
	var target_pos: Vector3 =  base_object.global_position
	target_pos.x += 0.5
	target_pos.y += 0.3
	target_pos.z += 1
	
	return target_pos
	
	

func fill_shop_items_slots() -> void:
	# Add other unlocked wearables
	for i in range(shop_items.size()):
		var cur_item: ShopItem = shop_items[i]
		var new_button = Button.new()
		new_button.text = cur_item.item_name
		
		new_button.size_flags_horizontal = Control.SIZE_FILL
		new_button.size_flags_vertical = Control.SIZE_FILL
		
		new_button.custom_minimum_size = Vector2(140, 140)
		
		new_button.pressed.connect(show_item_information.bind(cur_item))
		
		grid_container.add_child(new_button)


func show_item_information(item: ShopItem) -> void:
	item_information_container.show()
	
	name_label.text = item.item_name + ": " + str(item.item_cost) + " coins"
	desc_label.text = item.item_description
	
	buy_button.pressed.connect(buy_item.bind())



func buy_item(some_property) -> void:
	if true:
		# do stuff blah
		PlayerInformation.unlocked_wearable_items.push_back(PlayerInformation.WEARABLE_ITEMS[0])
	

func _on_back_button_pressed() -> void:
	delete_self()
