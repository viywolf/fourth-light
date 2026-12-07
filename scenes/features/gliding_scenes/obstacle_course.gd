extends Node3D

signal course_finished
signal time_ran_out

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
	await get_tree().create_timer(2).timeout
	# Mayeb add a countdown?
	$Timer.start()
	$CanvasLayer.show()
	current_hoop_no = 0
	
	for i in range($Hoops.get_child_count()):
		$Hoops.get_child(i).is_hoop_active = false
		
	$Hoops.get_child(0).is_hoop_active = true
		
		
func update_hoop_progress(hoop_just_passed: int) -> void:
	$Hoops.get_child(hoop_just_passed).is_hoop_active = false
	current_hoop_no = hoop_just_passed + 1
	print("Passed " + str(hoop_just_passed))
	if hoop_just_passed == $Hoops.get_child_count():
		course_finished.emit()
		print("yay course finished")
		return
	$Hoops.get_child(hoop_just_passed + 1).is_hoop_active = true


func _on_timer_timeout() -> void:
	print("no time :(")
	self.hide()
	time_ran_out.emit()


func update_label() -> void:
	$CanvasLayer/Label.text = str(int($Timer.time_left)) + " | " + str(current_hoop_no) + "/" + str($Hoops.get_child_count())
