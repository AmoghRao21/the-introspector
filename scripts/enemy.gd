extends CharacterBody2D

# --- Variables ---
const SPEED = 50.0
const COLLISION_DISTANCE = 35.0 # Adjusted for better stomp detection
# A small upward velocity for the player after a successful stomp
const PLAYER_BOUNCE_VELOCITY = -200.0 
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

# A state to check if the enemy is in the process of dying
var is_dying: bool = false

# --- Node References ---
@onready var player: CharacterBody2D = get_node_or_null("../../player")
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var marker_left: Marker2D = $"../MarkerLeft"
@onready var marker_right: Marker2D = $"../MarkerRight"
@onready var pause_timer: Timer = $PauseTimer
@onready var death_timer: Timer = $DeathTimer

# Direction: 1 for right, -1 for left
var direction = 1

# --- Godot Functions ---

func _physics_process(delta: float) -> void:
	# If the enemy is dying, do nothing else.
	if is_dying:
		move_and_slide() # Apply gravity, but velocity is zero.
		return

	# Apply gravity.
	if not is_on_floor():
		velocity.y += gravity * delta

	# --- Player Collision Check ---
	# We now check for three conditions for a successful "stomp"
	if is_instance_valid(player):
		var is_close = global_position.distance_to(player.global_position) < COLLISION_DISTANCE
		# Player must be above the enemy (lower 'y' value)
		var is_above = player.global_position.y < global_position.y
		# Player must be falling (positive 'y' velocity)
		var is_falling = player.velocity.y > 0

		if is_close and is_above and is_falling:
			# Give the player a small bounce
			player.velocity.y = PLAYER_BOUNCE_VELOCITY
			die()
			return

	# If the pause timer is running, the enemy is paused.
	if not pause_timer.is_stopped():
		velocity.x = 0
		animated_sprite.play("idle")
		move_and_slide()
		return

	# --- Movement Logic ---
	velocity.x = direction * SPEED
	animated_sprite.play("run")
	animated_sprite.flip_h = (direction < 0)

	# --- Check for Markers ---
	var at_right_marker = direction > 0 and global_position.x >= marker_right.global_position.x
	var at_left_marker = direction < 0 and global_position.x <= marker_left.global_position.x

	if at_right_marker or at_left_marker:
		pause_timer.start()

	move_and_slide()

# --- Custom Functions ---

func die() -> void:
	is_dying = true
	velocity = Vector2.ZERO # Stop all movement
	animated_sprite.play("death") # Play the death animation
	death_timer.wait_time = 1.5 # Set the timer duration
	death_timer.start() # Start the 1.5-second countdown

# --- Signal Connections ---

func _on_pause_timer_timeout() -> void:
	direction *= -1

func _on_death_timer_timeout() -> void:
	queue_free()
