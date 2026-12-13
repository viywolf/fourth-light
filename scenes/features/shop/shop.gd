extends StaticInteractableBody

@export var items_sold: Array[ShopItem]

func do_interaction() -> bool:
	var new_shop_menu: CanvasLayer = load("res://scenes/ui_scenes/shop_menu.tscn").instantiate()
	new_shop_menu.base_object = self
	new_shop_menu.shop_items_to_buy = items_sold
	add_child(new_shop_menu)
	return true
