extends Node3D

signal player_passed_hoop

var is_hoop_active := false


func _process(_delta: float) -> void:
	if is_hoop_active:
		self.show()
	else:
		self.hide()


func _on_area_3d_body_entered(body: Node3D) -> void:
	print("player passed")
	if body == PlayerInformation.player and is_hoop_active == true:
		# Play ding sound
		player_passed_hoop.emit()
		is_hoop_active = false
