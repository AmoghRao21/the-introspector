extends Area2D

# This is the crucial line. It defines the signal that the level controller is looking for.
# Make sure the name "fragment_collected" is spelled exactly the same here
# as it is in the Inspector for your level controller.
signal fragment_collected

# This function is now the only way to interact with the collectible.
# It will be called manually by our level controller script.
func collect():
	# Announce that this fragment was collected.
	emit_signal("fragment_collected")
	# And we remove the fragment from the level.
	queue_free()
