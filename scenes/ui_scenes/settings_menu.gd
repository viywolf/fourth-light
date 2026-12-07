extends Control


func _ready() -> void:
	# Chunks
	%OnlyLoadNewContainer/LoadNewCheckBox.button_pressed = ChunkInformation.only_load_new_chunks
	%LoadContainer/Label.text = "Load Distance: " + str(ChunkInformation.chunk_load_radius)
	%LoadContainer/LoadHSlider.value = ChunkInformation.chunk_load_radius
	%ProcessContainer/Label.text = "Process Distance: " + str(ChunkInformation.chunk_process_radius)
	%ProcessContainer/ProcessHSlider.value = ChunkInformation.chunk_process_radius
	
	%FPSContainer/Label.text = "Frames Per Second (" + str(Settings.frames_per_second) + ")"
	
	# Volume
	%MainVolumeContainer/Label.text = "Main Volume: " + str(to_percentage(Settings.get_volume(Settings.MAIN_VOLUME)))
	%MainVolumeContainer/MainHSlider.value = Settings.get_volume(Settings.MAIN_VOLUME)
	%MusicVolumeContainer/Label.text = "Music Volume: " + str(to_percentage(Settings.get_volume(Settings.MUSIC_VOLUME)))
	%MusicVolumeContainer/MusicHSlider.value = Settings.get_volume(Settings.MUSIC_VOLUME)
	%SFXVolumeContainer/Label.text = "SFX Volume: " + str(to_percentage(Settings.get_volume(Settings.SFX_VOLUME)))
	%SFXVolumeContainer/SFXHSlider.value = Settings.get_volume(Settings.SFX_VOLUME)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("escape"):
		_close_this_menu()


func to_percentage(number: float) -> String:
	return str(int(round(number * 100))) + "%"


func _on_load_h_slider_value_changed(value: float) -> void:
	var int_value = int(value)
	ChunkInformation.chunk_load_radius = int_value
	%LoadContainer/Label.text = "Load Distance: " + str(int_value)
	


func _on_process_h_slider_value_changed(value: float) -> void:
	var int_value = int(value)
	ChunkInformation.chunk_process_radius = int_value
	%ProcessContainer/Label.text = "Process Distance: " + str(int_value)


# FPS

func _on_button_12_pressed() -> void:
	Settings.update_fps(12)
	%FPSContainer/Label.text = "Frames Per Second (12)"


func _on_button_30_pressed() -> void:
	Settings.update_fps(30)
	%FPSContainer/Label.text = "Frames Per Second (30)"


func _on_button_60_pressed() -> void:
	Settings.update_fps(60)
	%FPSContainer/Label.text = "Frames Per Second (60)"


# Volume


func _on_main_h_slider_value_changed(value: float) -> void:
	Settings.update_volume(Settings.MAIN_VOLUME, value)
	%MainVolumeContainer/Label.text = "Main Volume: " + to_percentage(Settings.get_volume(Settings.MAIN_VOLUME))

func _on_music_h_slider_value_changed(value: float) -> void:
	Settings.update_volume(Settings.MUSIC_VOLUME, value)
	%MusicVolumeContainer/Label.text = "Music Volume: " + to_percentage(Settings.get_volume(Settings.MUSIC_VOLUME))


func _on_sfxh_slider_value_changed(value: float) -> void:
	Settings.update_volume(Settings.SFX_VOLUME, value)
	%SFXVolumeContainer/Label.text = "SFX Volume: " + to_percentage(Settings.get_volume(Settings.SFX_VOLUME))




func _on_close_button_pressed() -> void:
	_close_this_menu()


func _on_load_new_check_box_toggled(toggled_on: bool) -> void:
	ChunkInformation.only_load_new_chunks = toggled_on
	

var reset_button_press_number: int = 0
func _on_reset_save_button_pressed() -> void:
	if reset_button_press_number == 1:
		SaveFile.reset_save_data()
		get_tree().change_scene_to_file("res://scenes/ui_scenes/title_screen.tscn")
		$Panel/VBoxContainer/ScrollContainer/VBoxContainer/ResetSaveButton.text = "Reset Save Data"
	else:
		$Panel/VBoxContainer/ScrollContainer/VBoxContainer/ResetSaveButton.text = "Press Again To Delete Save"
	
	reset_button_press_number += 1
	reset_button_press_number %= 2


func _close_this_menu() -> void:
	if is_instance_valid(PlayerInformation.player):
		SaveFile.save_game()
	queue_free()
