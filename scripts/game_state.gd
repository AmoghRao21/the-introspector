extends Node

# These variables will act as our global checklist.
# We can access them from any script in the game.
var margaret_dive_complete = false
var thomas_dive_complete = false
var rebecca_dive_complete = false

# A simple function to reset the game state if we add a "New Game" button later.
func reset():
	margaret_dive_complete = false
	thomas_dive_complete = false
	rebecca_dive_complete = false
