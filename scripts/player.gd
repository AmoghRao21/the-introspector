extends CharacterBody2D

# I've corrected the variable name here for clarity and to match Godot's convention.
# Make sure your node is named "AnimatedSprite2D" in the scene tree.
#@onready var animated_sprite: CharacterBody2D = $"."
@onready var sprite_2d: Sprite2D = $Sprite2D


const SPEED = 200.0
const JUMP_VELOCITY = -400.0

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity.y += get_gravity().y * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction.
	var direction := Input.get_axis("ui_left", "ui_right")
	
	# Handle horizontal movement.
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# --- Animation and Sprite Flipping Logic ---
	update_animation(direction)
	
	move_and_slide()

# This new function handles all the animation logic.
func update_animation(direction: float) -> void:
	# 1. Check if in the air -> play "jump"
	if not is_on_floor():
		sprite_2d.play("default")
	# 2. Check if moving horizontally -> play "run"
	elif direction != 0:
		sprite_2d.play("default")
	# 3. Otherwise -> play "idle"
	else:
		sprite_2d.play("default")
		
	# Flip the sprite based on direction
	if direction < 0:
		sprite_2d.flip_h = true # Facing left
	elif direction > 0:
		sprite_2d.flip_h = false # Facing right

func _on_timer_timeout() -> void:
	pass # Replace with function body.
