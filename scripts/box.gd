# We need to extend Node2D so the box has a position in the game world.
extends Node2D

const COLLISION_DISTANCE = 35.0 # How close the player needs to be. Adjust as needed.

# Corrected the variable name and path to get the child AnimatedSprite2D node.
@onready var animated_sprite: AnimatedSprite2D = $"."
@onready var player: CharacterBody2D = get_node_or_null("../../../player")

func _ready() -> void:
	animated_sprite.play("default")

func _process(delta: float) -> void:
	# --- Player Collision Check ---
	# We check if the player node exists and if it's close enough.
	if is_instance_valid(player) and global_position.distance_to(player.global_position) < COLLISION_DISTANCE:
		# The box instantly vanishes.
		queue_free()
	
