extends NPC

func check_conditions() -> void:
	pass
	
	
func _on_dialogue_started() -> void:
	conditions["is_first_meet"] = true


func _on_dialogue_finished(end_index: int) -> void:
	if end_index == 7:
		PlayerInformation.player.is_gliding_enabled = true
