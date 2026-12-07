extends Control

signal closed

var settings_menu_scene: PackedScene = load("res://scenes/ui_scenes/settings_menu.tscn")

func _ready() -> void:
	GameStatus.pause_game()


func _on_continue_button_pressed() -> void:
	GameStatus.resume_game()
	closed.emit()
	self.queue_free()


func _on_settings_button_pressed() -> void:
	var new_settings: Control = settings_menu_scene.instantiate()
	self.add_child(new_settings)



func _on_menu_button_pressed() -> void:
	if is_instance_valid(PlayerInformation.player):
		SaveFile.save_game()
	GlobalLoader.change_scene("res://scenes/ui_scenes/title_screen.tscn")
