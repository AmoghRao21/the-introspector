extends Area2D

# This will hold the path to the specific mind-dive level for this suspect.
# We will set this path in the editor for each suspect.
@export var mind_dive_scene_path: String

# A public function that the hub scene can call.
func activate_mind_dive():
	print("Activating mind-dive for scene: ", mind_dive_scene_path)
	# Make sure the path isn't empty before trying to change scenes.
	if not mind_dive_scene_path.is_empty():
		SceneTransition.fade_to_scene(mind_dive_scene_path)
