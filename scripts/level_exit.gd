extends Area2D

# We use an enum to create a dropdown menu in the Inspector. This is a clean
# and error-proof way to tell each exit which level it belongs to.
enum Suspect {MARGARET, THOMAS, REBECCA}
@export var suspect_level: Suspect

# The path to the specific cutscene that should play AFTER this level.
@export var post_dive_cutscene_path: String

func _ready():
	# Connect the Area2D's "body_entered" signal to our function.
	body_entered.connect(_on_body_entered)

# This function runs automatically when a physics body (like our player) enters the area.
func _on_body_entered(body):
	# First, we check if the body that entered is in our "player" group.
	if body.is_in_group("player"):
		print("Player reached the end of the level for: ", Suspect.keys()[suspect_level])
		
		# Update our global GameState manager based on which level this is.
		match suspect_level:
			Suspect.MARGARET:
				GameState.margaret_dive_complete = true
			Suspect.THOMAS:
				GameState.thomas_dive_complete = true
			Suspect.REBECCA:
				GameState.rebecca_dive_complete = true
		
		# Transition to the correct post-dive cutscene.
		if not post_dive_cutscene_path.is_empty():
			SceneTransition.fade_to_scene(post_dive_cutscene_path)
		else:
			print("ERROR: No post_dive_cutscene_path set for this LevelExit!")
