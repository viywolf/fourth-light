extends CanvasLayer

enum{
	NAME, DESC, COST, ITEM_FILE, ITEM_PREVIEW_FILE
}

@onready var items_to_buy_grid_container: GridContainer = $ShopItemsContainer/ScrollContainer/VBoxContainer/ItemsToBuyGridContainer
@onready var sell_label: Label = $ShopItemsContainer/ScrollContainer/VBoxContainer/SellLabel
@onready var items_to_sell_grid_container: GridContainer = $ShopItemsContainer/ScrollContainer/VBoxContainer/ItemsToSellGridContainer
@onready var item_information_container: Panel = $ItemInformationContainer
@onready var name_label: Label = $ItemInformationContainer/HBoxContainer/ScrollContainer/VBoxContainer/NameLabel
@onready var desc_label: Label = $ItemInformationContainer/HBoxContainer/ScrollContainer/VBoxContainer/DescLabel
@onready var buy_button: Button = $ItemInformationContainer/HBoxContainer/BuyButton
@onready var coins_label: Label = $CoinsLabel

@onready var custom_camera: Camera3D = $CustomCamera

@export var base_object: Node3D

var player: CharacterBody3D
var is_initial_camera_animation_complete: bool = false


var shop_items_to_buy: Array[ShopItem]
var shop_item_bought: Array[bool]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameStatus.is_important_ui_active = true
	player = PlayerInformation.player
	player.is_movement_disabled = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	fill_shop_items_slots()
	do_starting_camera_animation()
	update_coins_amount()
	
	if shop_items_to_buy.size() > 0:
		show_item_information(shop_items_to_buy[0])
	else:
		print(" Theres nothing in the shop maybe ad d aplehlde r text or somethign")
		
	if ItemInteractions.is_holding_item:
		var new_button = Button.new()
		new_button.text = ItemInteractions.held_item.name
		
		new_button.size_flags_horizontal = Control.SIZE_FILL
		new_button.size_flags_vertical = Control.SIZE_FILL
		
		new_button.custom_minimum_size = Vector2(140, 140)
		
		var item_sell_cost: int = 5
		new_button.pressed.connect(show_sell_item_information.bind(item_sell_cost))
		
		items_to_sell_grid_container.add_child(new_button)
	else:
		sell_label.hide()
		items_to_sell_grid_container.hide()
	

## Captures the mouse, enables player movement, and queue itself to be freed
func delete_self() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.is_movement_disabled = false
	GameStatus.is_important_ui_active = false
	queue_free()


func do_starting_camera_animation() -> void:
	custom_camera.global_position = get_camera_position()
	custom_camera.global_rotation = Vector3.ZERO
	#custom_camera.global_transform = get_viewport().get_camera_3d().global_transform
	custom_camera.make_current()
	
	var tween := get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	
	tween.tween_property(custom_camera, "global_position", get_camera_position(), 5)
	tween.parallel().tween_property(custom_camera, "global_rotation", Vector3(0, 0, 0), 5)
	
	player.play_animation_idle()
	
	is_initial_camera_animation_complete = true



## Gets a suitable camera position in relation to the shop
## mesh. This may need adjusting depending on the shop mesh and location
## (also does not take in account rotation)
func get_camera_position() -> Vector3:
	var target_pos: Vector3 =  base_object.global_position
	target_pos.x += 3.5
	target_pos.y += 1.3
	target_pos.z += 5
	
	return target_pos
	
	

func fill_shop_items_slots() -> void:
	# Add other unlocked wearables
	for i in range(shop_items_to_buy.size()):
		var cur_item: ShopItem = shop_items_to_buy[i]
		var new_button = Button.new()
		new_button.text = cur_item.item_name
		
		new_button.size_flags_horizontal = Control.SIZE_FILL
		new_button.size_flags_vertical = Control.SIZE_FILL
		
		new_button.custom_minimum_size = Vector2(140, 140)
		
		new_button.pressed.connect(show_item_information.bind(cur_item))
		
		items_to_buy_grid_container.add_child(new_button)


func show_item_information(item: ShopItem) -> void:
	item_information_container.show()
	buy_button.text = "Buy"
	
	name_label.text = item.item_name + ": " + str(item.item_cost) + " coins"
	desc_label.text = item.item_description
	
	if buy_button.has_connections("pressed"):
		if buy_button.pressed.is_connected(buy_item):
			buy_button.pressed.disconnect(buy_item)
		if buy_button.pressed.is_connected(sell_item):
			buy_button.pressed.disconnect(sell_item)
	buy_button.pressed.connect(buy_item.bind(item))


## show_item_information() clone but specifically for 
## selling the singular item you are holding (ItemInteractions)
func show_sell_item_information(sell_cost: int) -> void:
	item_information_container.show()
	buy_button.text = "Sell"
	
	name_label.text = ItemInteractions.held_item.object_type
	desc_label.text = "Sell for " + str(sell_cost) + " coins"
	
	if buy_button.has_connections("pressed"):
		if buy_button.pressed.is_connected(buy_item):
			buy_button.pressed.disconnect(buy_item)
		if buy_button.pressed.is_connected(sell_item):
			buy_button.pressed.disconnect(sell_item)
	buy_button.pressed.connect(sell_item.bind(sell_cost))


enum WearableItems{
	NAME, DESCRIPTION, POSITION, FILE
}

func get_wearable_items_index(item_name: String) -> int:
	for i in range(Items.WEARABLE_ITEMS.size()):
		var item = Items.WEARABLE_ITEMS[i]
		if item[Items.WearableItems.NAME] == item_name:
			return i
	printerr(item_name + " not found in items array")
	return -1

func buy_item(item: ShopItem) -> void:
	if PlayerInformation.coins >= item.item_cost:
		PlayerInformation.coins -= item.item_cost
		#var item_info_array: Array = [item.item_name, item.item_description, item.item_type, item.item_file]
		Items.unlocked_wearable_items.push_back(get_wearable_items_index(item.item_name))
		update_coins_amount()
	

func sell_item(sell_amount: int) -> void:
	if ItemInteractions.is_holding_item:
		ItemInteractions.delete_held_item(ItemInteractions.held_item)
		PlayerInformation.coins += sell_amount
		update_coins_amount()
		for child: Node in items_to_sell_grid_container.get_children():
			child.queue_free()
		item_information_container.hide()
	else:
		printerr("Not holding anything?")



func _on_back_button_pressed() -> void:
	delete_self()


func update_coins_amount() -> void:
	coins_label.text = "Coins: " + str(PlayerInformation.coins)
