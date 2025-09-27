# scene_transition.gd
extends Control

@onready var color_rect = $CanvasLayer/ColorRect

# Define our start and end colors for clarity.
# Modulating with transparent white means "no change".
# Modulating with opaque white means "fully visible".
var transparent = Color(1, 1, 1, 0)
var opaque = Color(1, 1, 1, 1)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Start with the modulate property fully transparent.
	color_rect.modulate = transparent
	get_tree().scene_changed.connect(fade_from_black)

# This function starts the transition. It only fades IN.
func fade_to_scene(scene_path: String):
	print("SceneTransition: Fading TO black...")
	
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	# CORRECTED: Animate the entire "modulate" property from transparent to opaque.
	tween.tween_property(color_rect, "modulate", opaque, 0.5)
	await tween.finished
	
	var error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		print("Error: Could not load scene at path: ", scene_path)

# This function is called automatically after the new scene loads.
func fade_from_black():
	print("SceneTransition: New scene loaded. Fading FROM black...")
	
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	# CORRECTED: Animate the entire "modulate" property from opaque back to transparent.
	tween.tween_property(color_rect, "modulate", transparent, 0.5)
