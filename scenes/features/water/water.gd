extends Node3D


var player_head_position: Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_head_position = PlayerInformation.player.get_head_position()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if $WaterArea.overlaps_area(player_head_position):
		PlayerInformation.player_head_under_water = true
	if PlayerInformation.player_under_water:
		$WaterSurface.set_instance_shader_parameter("ALPHA", 0.1)


func _on_water_area_area_entered(area: Area3D) -> void:
	if area == player_head_position:
		PlayerInformation.player_on_water = true
		PlayerInformation.player_in_water = true


func _on_water_area_area_exited(area: Area3D) -> void:
	if area == player_head_position:
		PlayerInformation.player_on_water = false


func _on_water_area_body_entered(body: Node3D) -> void:
	if body == PlayerInformation.player:
		PlayerInformation.player_in_water = true


func _on_water_area_body_exited(body: Node3D) -> void:
	if body == PlayerInformation.player:
		print("leave water")
		PlayerInformation.player_in_water = false
		PlayerInformation.player_under_water = false
		PlayerInformation.player_on_water = false
