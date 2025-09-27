extends Node2D

# --- LEVEL CONFIGURATION ---
# These properties are set in the Godot Inspector for each level.
enum Suspect {MARGARET, THOMAS, REBECCA}
@export var suspect_identity: Suspect
@export var next_scene_path: String 
@export var collectible_group_name: String = "memory_fragments"
@export var signal_to_listen_for: String = "fragment_found"

# --- Internal variables for tracking progress ---
var total_collectibles = 0
var found_collectibles_count = 0


func _ready():
	# Find all nodes in the specified group.
	var collectibles = get_tree().get_nodes_in_group(collectible_group_name)
	total_collectibles = collectibles.size()
	
	if total_collectibles == 0:
		print("WARNING: No nodes found in group '", collectible_group_name, "'! Level cannot be completed.")
		return
	
	print("Level started. Collectibles to find: ", total_collectibles)
	
	# Connect the specified signal from each collectible to our tracking function.
	for collectible in collectibles:
		if collectible.has_signal(signal_to_listen_for):
			collectible.connect(signal_to_listen_for, _on_collectible_found)
		else:
			print("ERROR: Node ", collectible.name, " does not have the signal '", signal_to_listen_for, "'.")


# --- EXPLICIT CLICK DETECTION (The Foolproof Method) ---
# This function runs for every input event in the game.
func _input(event):
	# We only care about the moment a mouse button is pressed.
	if event is InputEventMouseButton and event.is_pressed():
		
		# Get the 2D physics world state.
		var space_state = get_world_2d().direct_space_state
		
		# Set up a query to check a single point directly under the mouse cursor.
		var query = PhysicsPointQueryParameters2D.new()
		query.position = get_global_mouse_position()
		query.collide_with_areas = true # We want to detect Area2Ds.
		
		# Execute the query to get a list of all objects under that point.
		var results = space_state.intersect_point(query)
		
		# Check if the query hit anything.
		if not results.is_empty():
			# The actual node that was hit is stored in the 'collider' property.
			var node_hit = results[0].collider
			
			# Check if the node we hit is a collectible that has our "collect" function.
			if node_hit.has_method("collect"):
				# If it does, call the function on it.
				node_hit.collect()


# This function runs every time a collectible emits its signal.
func _on_collectible_found():
	found_collectibles_count += 1
	print(found_collectibles_count, " / ", total_collectibles, " collectibles found.")
	
	# Check if all items have been collected.
	if found_collectibles_count >= total_collectibles:
		print("All collectibles found! Ending level.")
		
		# Update the global game state.
		match suspect_identity:
			Suspect.MARGARET:
				GameState.margaret_dive_complete = true
			Suspect.THOMAS:
				GameState.thomas_dive_complete = true
			Suspect.REBECCA:
				GameState.rebecca_dive_complete = true
		
		# Transition to the next scene.
		SceneTransition.fade_to_scene(next_scene_path)
