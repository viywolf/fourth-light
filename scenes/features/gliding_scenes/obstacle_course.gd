extends Node3D

signal course_finished
signal time_ran_out

var is_course_running: bool = false
var current_hoop_no: int = 0

func _ready() -> void:
	$CanvasLayer.hide()
	for i in range($Hoops.get_child_count()):
		$Hoops.get_child(i).player_passed_hoop.connect(update_hoop_progress.bind(i))
		$Hoops.get_child(i).hide()
		
		
func _process(_delta: float) -> void:
	update_label()
		
		
func start_obstacle_course() -> void:
	self.show()
	$CanvasLayer.show()
	$CanvasLayer/Label.hide()
	$CanvasLayer/ResultLabel.text = "3"
	await get_tree().create_timer(1).timeout
	$CanvasLayer/ResultLabel.text = "2"
	await get_tree().create_timer(1).timeout
	$CanvasLayer/ResultLabel.text = "1"
	await get_tree().create_timer(1).timeout
	$CanvasLayer/ResultLabel.text = "Start!"
	$Timer.start()
	$CanvasLayer/Label.show()
	current_hoop_no = 0
	
	for i in range($Hoops.get_child_count()):
		$Hoops.get_child(i).is_hoop_active = false
		
	$Hoops.get_child(0).is_hoop_active = true
		
	is_course_running = true
		
	await get_tree().create_timer(1).timeout
	$CanvasLayer/ResultLabel.hide()
	
		
func update_hoop_progress(hoop_just_passed: int) -> void:
	$Hoops.get_child(hoop_just_passed).is_hoop_active = false
	current_hoop_no = hoop_just_passed + 1
	print("Passed " + str(hoop_just_passed))
	if hoop_just_passed == $Hoops.get_child_count() - 1:
		course_finished.emit()
		$CanvasLayer/ResultLabel.show()
		$CanvasLayer/ResultLabel.text = "Complete!"
		await get_tree().create_timer(1).timeout
		$CanvasLayer/ResultLabel.hide()
		end_course(true)
		return
	$Hoops.get_child(current_hoop_no).is_hoop_active = true


func _on_timer_timeout() -> void:
	time_ran_out.emit()
	$CanvasLayer/ResultLabel.show()
	$CanvasLayer/ResultLabel.text = "Time's up!"
	await get_tree().create_timer(1).timeout
	$CanvasLayer/ResultLabel.hide()
	end_course(false)


func update_label() -> void:
	if is_course_running == false:
		$CanvasLayer/ResultLabel.hide()
	$CanvasLayer/Label.text = str(int($Timer.time_left)) + " | " + str(current_hoop_no) + "/" + str($Hoops.get_child_count())


func end_course(has_complete_on_time: bool = true) -> void:
	self.hide()
	$CanvasLayer.hide()
	is_course_running = false
	$Timer.stop()
	$Timer.wait_time = 35
	for i in range($Hoops.get_child_count()):
		$Hoops.get_child(i).is_hoop_active = false
