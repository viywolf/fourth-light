extends NPC

func check_conditions() -> void:
	pass
	
	
func _on_dialogue_started() -> void:
	conditions["is_first_meet"] = true


func _on_dialogue_finished(end_index: int) -> void:
	if end_index == 4:
		print("start obs cousre")
		$"../ObstacleCourse".start_obstacle_course()
	elif end_index == 8:
		PlayerInformation.player.is_gliding_enabled = true


func _on_obstacle_course_course_finished() -> void:
	conditions["course_complete"] = true
	conditions["course_failed"] = false


func _on_obstacle_course_time_ran_out() -> void:
	if conditions["course_complete"] == false:
		conditions["course_failed"] = true
