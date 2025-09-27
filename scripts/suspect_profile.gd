extends Control

# --- EXPORT VARIABLES (Unchanged) ---
# These are the properties you will fill in for each suspect in the Inspector.
@export var suspect_name: String = "Suspect Name"
@export var suspect_image: Texture2D
@export_multiline var suspect_info_text: String
@export var voiceover_stream: AudioStream
@export var next_scene_path: String

# --- NODE REFERENCES ---
# Get references to all the nodes we need to animate.
@onready var left_panel = $HBoxContainer/PanelContainer
@onready var right_image = $HBoxContainer/TextureRect
@onready var name_label = $HBoxContainer/PanelContainer/VBoxContainer/NameLabel
@onready var info_label = $HBoxContainer/PanelContainer/VBoxContainer/InfoLabel 
@onready var voiceover_player = $VoiceoverPlayer

# The _ready function is the entry point that starts all our new animations.
func _ready():
	# Assign the static content first so it's ready for the animations.
	name_label.text = suspect_name
	right_image.texture = suspect_image
	
	# Play the voiceover if one is provided.
	if voiceover_stream:
		voiceover_player.stream = voiceover_stream
		voiceover_player.play()

	# Start the new cinematic animations.
	animate_ui_entry()
	animate_psychic_glitch()


# This function handles transitioning to the next scene. It remains unchanged.
func _unhandled_input(event):
	if event.is_action_pressed("ui_accept"):
		if not next_scene_path.is_empty():
			SceneTransition.fade_to_scene(next_scene_path)


# --- NEW AND UPGRADED ANIMATION FUNCTIONS ---

# This function creates the cinematic entrance for the UI panels and text.
func animate_ui_entry():
	# First, prepare the panels by moving them off-screen and making them transparent.
	left_panel.modulate.a = 0.0
	right_image.modulate.a = 0.0
	left_panel.position.x = -400 # Start left panel off-screen to the left
	right_image.position.x = 400  # Start right image off-screen to the right
	
	# Prepare the text elements to be faded in later.
	name_label.modulate.a = 0.0
	info_label.text = "" # Clear the info text initially

	# Create the main animation sequence.
	var tween = create_tween()
	tween.set_parallel(false) # Run animations one after another.
	tween.tween_interval(0.2) # A short delay for dramatic effect.

	# Create a parallel tween to slide in both panels at the same time.
	var panel_tween = create_tween().set_parallel(true)
	panel_tween.tween_property(left_panel, "position:x", 0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	panel_tween.tween_property(left_panel, "modulate:a", 1.0, 0.5)
	panel_tween.tween_property(right_image, "position:x", 0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	panel_tween.tween_property(right_image, "modulate:a", 1.0, 0.5)
	
	# Run the panel animation and wait for it to finish.
	tween.tween_callback(panel_tween.play)
	await tween.finished

	# Fade in the suspect's name.
	var name_tween = create_tween()
	name_tween.tween_property(name_label, "modulate:a", 1.0, 0.5)
	name_tween.play()
	await name_tween.finished

	# Reveal the info text line-by-line for a "dossier" effect.
	var lines = suspect_info_text.split("\n")
	for line in lines:
		info_label.text += line + "\n"
		# Wait a short time before printing the next line to make it readable.
		await get_tree().create_timer(0.3).timeout

# This function creates the looping, unsettling glitch on the suspect's portrait.
func animate_psychic_glitch():
	# --- FIX ---
	# First, check if a material has actually been assigned to the image.
	# If not, print a warning and do nothing to prevent the game from crashing.
	if not right_image.material:
		print("WARNING: No material assigned to the suspect image. Skipping glitch animation.")
		return

	# This tween will loop forever, creating a subtle, unsettling visual pulse.
	var tween = create_tween().set_loops()
	tween.set_parallel(false)
	
	# The shader parameter is found at "shader_param/aberration_amount".
	# We will tween it from 0 (no glitch) to a small value and back.
	var glitch_strength = 0.02
	tween.tween_property(right_image.material, "shader_param/aberration_amount", glitch_strength, 0.2).set_trans(Tween.TRANS_SINE)
	tween.tween_property(right_image.material, "shader_param/aberration_amount", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	# Wait for a few seconds before the next glitch to make it feel more random.
	tween.tween_interval(3.0)
