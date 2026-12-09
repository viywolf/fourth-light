extends StaticInteractableBody

var items_sold: Array[Array] = [
	# name, desc, cost, item, item preview scene
	["item name", "item desc", 0, "item in a global file?", "res://assets/blender/exports/apple.glb"]
]



func do_interaction() -> bool:
	var new_shop_menu: CanvasLayer = load("res://scenes/ui_scenes/shop_menu.tscn").instantiate()
	new_shop_menu.base_object = self
	add_child(new_shop_menu)
	return true
