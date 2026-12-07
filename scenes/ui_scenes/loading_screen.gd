extends CanvasLayer

var scene_to_load_path: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ResourceLoader.load_threaded_request(scene_to_load_path)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	$LoadingLabel.text = "Loading..."
	var progress: Array[float]
	ResourceLoader.load_threaded_get_status(scene_to_load_path, progress) 
	if is_equal_approx(progress[0], 1.0):
		get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(scene_to_load_path))
		queue_free()
