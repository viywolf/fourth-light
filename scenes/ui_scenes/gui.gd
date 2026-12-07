extends CanvasLayer

var pause_screen_scene: PackedScene = preload("res://scenes/ui_scenes/pause_screen.tscn")

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("escape") and GameStatus.is_important_ui_active == false:
		SaveFile.save_game()
		var new_pause_screen: Node = pause_screen_scene.instantiate()
		new_pause_screen.closed.connect(pause_screen_closed)
		self.add_child(new_pause_screen)
		GameStatus.is_important_ui_active = true


func _on_back_button_pressed() -> void:
	GlobalLoader.change_scene("res://scenes/ui_scenes/title_screen.tscn")


func pause_screen_closed() -> void:
	GameStatus.is_important_ui_active = false
