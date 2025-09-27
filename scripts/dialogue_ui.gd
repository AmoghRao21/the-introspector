extends Control

# Add a reference to the CanvasLayer
@onready var canvas_layer = $CanvasLayer
@onready var panel = $CanvasLayer/Panel
@onready var label = $CanvasLayer/Panel/Label

func _ready():
	# --- NEW ASSERTION CHECKS ---
	assert(canvas_layer != null, "ERROR: Could not find a node named 'CanvasLayer'.")
	assert(panel != null, "ERROR: Could not find a node named 'Panel' inside 'CanvasLayer'.")
	assert(label != null, "ERROR: Could not find a node named 'Label' inside 'Panel'.")

	# --- NEW FIX ---
	# Ensure the root Control node AND the CanvasLayer are visible.
	self.visible = true
	canvas_layer.visible = true

	# Start with the panel hidden.
	panel.hide()
	print("DialogueUI is ready and panel is hidden.")

func show_message(message: String):
	print("DialogueUI: 'show_message' called. Attempting to show panel.")
	label.text = message
	
	# Force the panel to be opaque.
	panel.modulate.a = 1.0
	
	panel.show()
	
	# --- NEW DEBUGGING ---
	# After showing the panel, print its actual global position.
	# This will tell us if it's being drawn off-screen.
	print("Panel's global position is now: ", panel.global_position)


func _unhandled_input(event):
	if panel.visible and (event.is_action_pressed("ui_accept") or event is InputEventMouseButton):
		print("DialogueUI: Input received. Hiding panel.")
		panel.hide()
