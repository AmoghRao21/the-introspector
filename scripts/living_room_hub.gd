extends Node2D

# --- EXPORT VARIABLES ---
# The path to the final scene that plays after all dives are complete.
# Make sure this path is correct in the Godot Inspector.
@export var confrontation_scene_path: String = "res://scenes/final_confrontation.tscn"

# --- NODE REFERENCES & STATE ---
# This script will manage the hotspots that lead to the mind-dives.

# The _ready() function runs every single time this scene is loaded.
# This makes it the perfect place to check our progress.
func _ready():
	# First, update the visual state of all suspect hotspots (to show who is complete).
	for suspect in get_tree().get_nodes_in_group("suspects"):
		suspect.update_state()

	# Now, check if the entire investigation is complete.
	check_completion()


# This function checks our global GameState manager.
func check_completion():
	# The condition is simple: are all three mind-dive flags set to true?
	if GameState.margaret_dive_complete and GameState.thomas_dive_complete and GameState.rebecca_dive_complete:
		print("All mind-dives complete! Starting final confrontation.")
		# We use 'call_deferred' to wait for the current frame to finish before changing scenes.
		# This is a safe way to trigger scene transitions from the _ready() function.
		call_deferred("start_confrontation")

# A simple helper function to start the scene transition.
func start_confrontation():
	SceneTransition.fade_to_scene(confrontation_scene_path)


# The manual click detection for starting a mind-dive remains unchanged.
func _input(event):
	if event is InputEventMouseButton and event.is_pressed():
		var space_state = get_world_2d().direct_space_state
		var query = PhysicsPointQueryParameters2D.new()
		query.position = get_global_mouse_position()
		query.collide_with_areas = true
		var results = space_state.intersect_point(query)
		
		if not results.is_empty():
			var node_hit = results[0].collider
			if node_hit.has_method("activate_mind_dive"):
				node_hit.activate_mind_dive()
