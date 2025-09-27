extends CharacterBody2D

# --- Player Movement Variables ---
@export var speed = 200.0
@export var jump_velocity = -300.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

# --- Node Reference ---
@onready var animated_sprite = $AnimatedSprite2D


func _physics_process(delta):
	# --- Gravity ---
	if not is_on_floor():
		velocity.y += gravity * delta

	# --- Jumping ---
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	# --- Left/Right Movement ---
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
	
	# --- Update animations and direction ---
	update_animation()

	# --- Execute Movement ---
	move_and_slide()


# --- MODIFIED: Animation Handling Function ---
func update_animation():
	# First, handle the direction the character is facing.
	if velocity.x > 0:
		animated_sprite.flip_h = false # Facing right
	elif velocity.x < 0:
		animated_sprite.flip_h = true # Facing left (flipped)

	# Next, decide which animation to play.
	if is_on_floor():
		if velocity.x == 0:
			# If on the floor and not moving, play idle.
			animated_sprite.play("idle")
		else:
			# If on the floor and moving, play run.
			animated_sprite.play("run")
	else:
		# If in the air, play the idle animation as a fallback.
		animated_sprite.play("idle")
