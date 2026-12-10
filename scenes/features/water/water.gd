extends Node3D


var player_head_position: Node3D
var is_player_head_under_water: bool = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_head_position = PlayerInformation.player.get_head_position()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	PlayerInformation.player_in_water = is_player_head_under_water


func _on_water_area_area_entered(area: Area3D) -> void:
	if area == player_head_position:
		print("head into water")
		is_player_head_under_water = true
		PlayerInformation.player_on_water = true


func _on_water_area_area_exited(area: Area3D) -> void:
	if area == player_head_position:
		print("head bye bye water")
		is_player_head_under_water = false
		PlayerInformation.player_on_water = false
		PlayerInformation.player_under_water = false


func _on_water_area_body_exited(body: Node3D) -> void:
	if body == PlayerInformation.player:
		print("leave water")
		PlayerInformation.player_in_water = false
		PlayerInformation.player_under_water = false
		PlayerInformation.player_on_water = false
