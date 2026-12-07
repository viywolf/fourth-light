extends NPC

func check_conditions() -> void:
	pass
	
	
func _on_dialogue_started() -> void:
	conditions["is_first_meet"] = false


func _on_dialogue_finished(end_index: int) -> void:
	
	print(end_index)
	if end_index == 4 or end_index == 7:
		$"../ObstacleCourse".start_obstacle_course()
		PlayerInformation.player.is_gliding_temp_enabled = true
	elif end_index == 6:
		PlayerInformation.player.is_gliding_enabled = true


func _on_obstacle_course_course_finished() -> void:
	conditions["course_complete"] = true
	conditions["course_failed"] = false
	PlayerInformation.player.is_gliding_temp_enabled = false


func _on_obstacle_course_time_ran_out() -> void:
	if conditions["course_complete"] == false:
		conditions["course_failed"] = true
	PlayerInformation.player.is_gliding_temp_enabled = false
