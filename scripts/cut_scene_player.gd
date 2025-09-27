extends Control

# --- EXPORT VARIABLES (Unchanged) ---
@export var background_image: Texture2D
@export_multiline var line_1_text: String
@export var line_1_voiceover: AudioStream
@export_multiline var line_2_text: String
@export var line_2_voiceover: AudioStream
@export var next_scene_path: String

@export var chars_per_second: float = 25.0

# --- NODE REFERENCES ---
@onready var texture_rect = $TextureRect
@onready var voiceover_player = $VoiceOverPlayer
@onready var caption_label = $CanvasLayer/Panel/CaptionLabel
@onready var continue_label = $CanvasLayer/Panel/ContinueLabel
# --- NEW: Reference for our film grain ---
@onready var film_grain = $FilmGrainOverlay

# --- Conversation state machine (Unchanged) ---
enum State {SHOWING_LINE_1, SHOWING_LINE_2, FINISHED}
var current_state = State.SHOWING_LINE_1


func _ready():
	texture_rect.texture = background_image
	
	# --- NEW: Start our new animations ---
	animate_camera_shake()
	animate_film_grain()
	
	# Start by showing the first line of dialogue.
	play_line(line_1_text, line_1_voiceover)

func _unhandled_input(event):
	if continue_label.visible and event.is_action_pressed("ui_accept"):
		if current_state == State.SHOWING_LINE_1:
			if not line_2_text.is_empty():
				current_state = State.SHOWING_LINE_2
				play_line(line_2_text, line_2_voiceover)
			else:
				current_state = State.FINISHED
				SceneTransition.fade_to_scene(next_scene_path)
		
		elif current_state == State.SHOWING_LINE_2:
			current_state = State.FINISHED
			SceneTransition.fade_to_scene(next_scene_path)


# --- NEW ANIMATION FUNCTIONS ---

func animate_camera_shake():
	# This tween will loop forever, creating a constant subtle shake.
	var tween = create_tween().set_loops()
	var shake_strength = 2.0 # How many pixels the camera will move.
	
	# We use a noise function for more natural, less robotic movement.
	var noise = FastNoiseLite.new()
	noise.seed = randi()
	
	# Animate the background image's position randomly for 10 seconds.
	for i in 10:
		var offset = Vector2(noise.get_noise_1d(i*10) * shake_strength, noise.get_noise_1d(i*20) * shake_strength)
		tween.tween_property(texture_rect, "position", offset, 1.0).set_trans(Tween.TRANS_SINE)
	
	# Return to center before looping.
	tween.tween_property(texture_rect, "position", Vector2.ZERO, 1.0).set_trans(Tween.TRANS_SINE)

func animate_film_grain():
	# This tween loops forever, making the grain flicker slightly.
	var tween = create_tween().set_loops()
	tween.set_parallel(false) # Run in sequence.
	tween.tween_property(film_grain, "modulate:a", 0.1, 0.1) # Alpha value of 0.1 = 10%
	tween.tween_property(film_grain, "modulate:a", 0.2, 0.1)
	tween.tween_property(film_grain, "modulate:a", 0.15, 0.1)

# --- UPGRADED: Cinematic Text Animation ---
func play_line(text: String, voiceover: AudioStream):
	# --- FIX ---
	# We are removing the BBCode effects entirely as they are conflicting
	# with the visible_characters animation, causing the disappearing text bug.
	# A clean typewriter effect is more reliable and still looks professional.
	caption_label.text = text
	
	# We still use visible_characters to control the timing of the reveal.
	caption_label.visible_characters = 0 
	continue_label.hide()
	
	if voiceover:
		voiceover_player.stream = voiceover
		voiceover_player.play()
	
	# This tween handles the character-by-character reveal.
	var duration = len(text) / chars_per_second
	var tween = create_tween()
	# Using int() is important to ensure we pass whole numbers to visible_characters
	tween.tween_method(func(chars): caption_label.visible_characters = int(chars), 0, len(text), duration)
	
	await tween.finished
	continue_label.show()
