extends Area2D

@export var memory_image: Texture2D
@export_multiline var memory_text: String

signal fragment_found

@onready var sprite = $Sprite2D
@onready var prompt_label = $Label
var player_is_in_area = false
var has_been_activated = false

func _ready():
	sprite.texture = memory_image
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	print("Memory Fragment is ready. Waiting for player.")

func _on_body_entered(body):
	# DEBUG: Check if any physics body enters our area.
	print("A body entered the area.")
	if body.is_in_group("player"):
		# DEBUG: Confirm that the body is correctly identified as the player.
		print("SUCCESS: Player has entered the area.")
		player_is_in_area = true
		if not has_been_activated:
			prompt_label.show()
	else:
		# DEBUG: Warn us if the body is something other than the player.
		print("WARNING: The body that entered is NOT in the 'player' group.")


func _on_body_exited(body):
	# DEBUG: Check if any body exits.
	print("A body exited the area.")
	if body.is_in_group("player"):
		# DEBUG: Confirm the player has left.
		print("Player has exited the area.")
		player_is_in_area = false
		prompt_label.hide()

func _process(delta):
	# We only check for the key press when the player is inside the area.
	if player_is_in_area and not has_been_activated:
		# DEBUG: This will check every frame if the 'E' key is being detected.
		if Input.is_action_just_pressed("ui_interact"):
			print("SUCCESS: 'ui_interact' (E key) was pressed while player was in the area.")
			DialogueUi.show_message(memory_text)
			has_been_activated = true
			prompt_label.hide()
			fragment_found.emit()
