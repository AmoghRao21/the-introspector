extends Control

# --- NODE REFERENCES ---
@onready var title_glow = $TitleGlow
@onready var title_label = $TitleLabel
@onready var play_button = $Button
@onready var background = $TextureRect
# --- MODIFIED: Removed the particle reference ---
@onready var shine_effect = $Button/Shine

# --- Manual Hover State Tracking ---
var is_mouse_hovering = false

func _ready():
	animate_background()
	animate_ui_entry()
	animate_title_flicker()
	play_button.disabled = false
	# Prepare the shine effect by hiding it off-screen to the left.
	shine_effect.position.x = -shine_effect.size.x


func _input(event):
	var button_rect = play_button.get_global_rect()
	var mouse_pos = get_global_mouse_position()

	if button_rect.has_point(mouse_pos):
		if not is_mouse_hovering:
			is_mouse_hovering = true
			_on_button_mouse_entered()
	else:
		if is_mouse_hovering:
			is_mouse_hovering = false
			_on_button_mouse_exited()

	if play_button.disabled:
		return
		
	if event is InputEventMouseButton and event.is_pressed():
		if button_rect.has_point(mouse_pos):
			print("Play button manually clicked! Attempting to transition scene...")
			play_button.disabled = true
			var tween = create_tween()
			tween.tween_property(play_button, "scale", Vector2(0.9, 0.9), 0.1).set_trans(Tween.TRANS_SPRING)
			SceneTransition.fade_to_scene("res://scenes/scene_1_brief.tscn")


# --- POLISHED ANIMATION FUNCTIONS ---

func animate_title_flicker():
	var tween = create_tween().set_loops()
	tween.set_parallel(false)
	tween.tween_property(title_glow, "modulate:a", 1.0, 2.0) 
	tween.tween_property(title_glow, "modulate:a", 0.3, 0.05)
	tween.tween_property(title_glow, "modulate:a", 1.0, 0.05)
	tween.tween_property(title_glow, "modulate:a", 0.6, 0.1)
	tween.tween_property(title_glow, "modulate:a", 1.0, 0.1)
	tween.tween_interval(1.0)

func animate_background():
	var tween = create_tween().set_loops()
	tween.tween_property(background, "scale", Vector2(1.05, 1.05), 20.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(background, "scale", Vector2(1, 1), 20.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func animate_ui_entry():
	title_label.modulate.a = 0.0
	title_glow.modulate.a = 0.0
	play_button.modulate.a = 0.0
	
	var tween = create_tween()
	tween.tween_interval(0.5)
	tween.tween_property(title_label, "modulate:a", 1.0, 1.5)
	tween.parallel().tween_property(title_glow, "modulate:a", 1.0, 1.5)
	tween.parallel().tween_property(play_button, "modulate:a", 1.0, 1.5)

# --- "JUICY" BUTTON FEEDBACK ---

func _on_button_mouse_entered():
	# Manually apply the "hover" style.
	var hover_style = play_button.get_theme_stylebox("hover")
	if hover_style:
		play_button.add_theme_stylebox_override("normal", hover_style)
	
	# The scale animation still works as before.
	var tween = create_tween()
	tween.tween_property(play_button, "scale", Vector2(1.1, 1.1), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# --- MODIFIED: Removed the particle effect ---
	
	# Animate the shine sweeping across the button.
	shine_effect.position.x = -shine_effect.size.x # Reset position
	var shine_tween = create_tween()
	shine_tween.tween_property(shine_effect, "position:x", play_button.size.x, 0.5).set_ease(Tween.EASE_IN_OUT)


func _on_button_mouse_exited():
	# Manually remove the style override.
	play_button.remove_theme_stylebox_override("normal")
	
	# The scale animation still works as before.
	var tween = create_tween()
	tween.tween_property(play_button, "scale", Vector2(1, 1), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
