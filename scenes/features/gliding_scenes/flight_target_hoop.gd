extends Node3D

signal player_passed_hoop

var is_hoop_active := false


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == PlayerInformation.player and is_hoop_active == true:
		player_passed_hoop.emit()
		is_hoop_active = false
