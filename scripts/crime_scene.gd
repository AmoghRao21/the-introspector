extends Node2D

# EXPORT VARIABLES
# This allows you to set the next scene's path directly in the Inspector.
# Make sure this path is correct for your project.
@export var next_scene_path: String = "res://scenes/scene_04_suspectintro.tscn"

# --- INTERNAL VARIABLES ---
var total_clues = 0
var found_clues_count = 0


# The _ready function runs once when the scene is loaded.
func _ready():
	# Get an array of all nodes that we put in the "clues" group in the editor.
	var clues = get_tree().get_nodes_in_group("clues")
	total_clues = clues.size()
	print("Crime scene started. Total clues to find: ", total_clues)
	
	# We need to loop through each clue we found...
	for clue in clues:
		# ...and connect its "clue_found" signal to our new "_on_clue_found" function.
		# This tells the scene to listen for when a clue is discovered.
		clue.clue_found.connect(_on_clue_found)


# This function runs every single time a clue emits its "clue_found" signal.
func _on_clue_found():
	# Increment our counter.
	found_clues_count += 1
	print(found_clues_count, " / ", total_clues, " clues found.")
	
	# Check if the player has found all the clues.
	if found_clues_count >= total_clues:
		print("All clues found! Transitioning to the next scene.")
		# We wait for a moment to let the player read the last clue's description before changing scenes.
		await get_tree().create_timer(1.5).timeout
		# Call our global fader to smoothly transition.
		SceneTransition.fade_to_scene(next_scene_path)


# This function handles the manual click detection. It remains unchanged.
func _input(event):
	if event is InputEventMouseButton and event.is_pressed():
		var space_state = get_world_2d().direct_space_state
		var query = PhysicsPointQueryParameters2D.new()
		query.position = get_global_mouse_position()
		query.collide_with_areas = true
		var results = space_state.intersect_point(query)
		
		if not results.is_empty():
			var node_hit = results[0].collider
			if node_hit.has_method("activate_clue"):
				node_hit.activate_clue()
