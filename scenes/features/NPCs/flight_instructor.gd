extends NPC

func check_conditions() -> void:
	pass
	
	
func _on_dialogue_started() -> void:
	conditions["is_first_meet"] = true
