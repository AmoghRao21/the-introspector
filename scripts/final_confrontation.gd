extends Control

# --- NODE REFERENCES ---
@onready var choice_button_1 = $VBoxContainer/ChoiceButton1
@onready var choice_button_2 = $VBoxContainer/ChoiceButton2
@onready var choice_button_3 = $VBoxContainer/ChoiceButton3

# --- EXPORT VARIABLES (Paths to our ending scenes) ---
# We can set these paths in the Godot editor.
@export var ending_scene_arrest: String = "res://scenes/ending_arrest.tscn"
@export var ending_scene_accident: String = "res://scenes/ending_accident.tscn"
@export var ending_scene_therapy: String = "res://scenes/ending_therapy.tscn"

func _ready():
	# Connect each button's "pressed" signal to its own function.
	choice_button_1.pressed.connect(_on_choice_1_pressed)
	choice_button_2.pressed.connect(_on_choice_2_pressed)
	choice_button_3.pressed.connect(_on_choice_3_pressed)

func _on_choice_1_pressed():
	print("Choice made: Arrest Rebecca.")
	_disable_buttons() # Disable buttons to prevent multiple clicks.
	SceneTransition.fade_to_scene(ending_scene_arrest)

func _on_choice_2_pressed():
	print("Choice made: Rule as accident.")
	_disable_buttons()
	SceneTransition.fade_to_scene(ending_scene_accident)

func _on_choice_3_pressed():
	print("Choice made: Recommend therapy.")
	_disable_buttons()
	SceneTransition.fade_to_scene(ending_scene_therapy)

# A helper function to disable all buttons at once.
func _disable_buttons():
	choice_button_1.disabled = true
	choice_button_2.disabled = true
	choice_button_3.disabled = true
