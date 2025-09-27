extends Area2D

@export_multiline var clue_description: String = "No description set."
var has_been_found = false

# This is a new signal. The clue will emit this to announce it's been found.
signal clue_found

func activate_clue():
	if has_been_found:
		return

	print("SUCCESS: Clue was manually activated! Description: ", clue_description)
	
	if not clue_description.is_empty():
		DialogueUi.show_message(clue_description)
	
	has_been_found = true
	
	# After all the logic, we emit the signal.
	clue_found.emit()
	
	if has_node("Sprite2D"):
		$Sprite2D.hide()
