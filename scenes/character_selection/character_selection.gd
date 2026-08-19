extends Control

signal play_pressed
signal back_pressed

@export var character_button_scene: PackedScene = preload("res://scenes/character_selection/character_button.tscn")

@onready var character_list: HBoxContainer = $MainMargin/ContentContainer/CharacterList
@onready var play_button: Button = $MainMargin/ContentContainer/Footer/PlayButton
@onready var back_button: Button = $MainMargin/ContentContainer/Footer/BackButton

var selected_character: Button = null

# --- NEW: Dictionary to map button instances to their resources ---
var button_resource_map: Dictionary = {}

func _ready() -> void:
	setup_characters()
	
	play_button.pressed.connect(_on_play_pressed)
	back_button.pressed.connect(_on_back_pressed)
	
	# Set size for action buttons to be taller than wide
	play_button.custom_minimum_size = Vector2(120, 180)
	back_button.custom_minimum_size = Vector2(120, 180)

func setup_characters() -> void:
	# Clear existing buttons if any
	for child in character_list.get_children():
		child.queue_free()
		
	# Load character resources
	var character_resources = [
		preload("res://resources/char_data/Wizard.tres"),
		preload("res://resources/char_data/Warrior.tres"),
		preload("res://resources/char_data/Druid.tres"),
		preload("res://resources/char_data/Ranger.tres")
	]
	
	character_list.add_theme_constant_override("separation", 20)
	button_resource_map.clear() # Reset the map when setting up
	
	for res in character_resources:
		var data = res as CharacterClassData
		if not data:
			continue
			
		var button = character_button_scene.instantiate()
		character_list.add_child(button)
		button.character_selected.connect(_on_character_selected)
		# This forces the buttons to stretch and share the screen space equally
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		
		# --- NEW: Map the button instance to the resource ---
		button_resource_map[button] = data
		
		# Set properties
		button.character_name = data.class_name_str
		var stats_text = "HP: %d \nMP: %d \nDef: %d \nStr: %d \nSpd: %.0f" % [data.max_hp, data.magic_power, data.defense, data.strength, data.speed]
		button.character_traits = data.description + "\n\n " + stats_text
		button.character_sprite = data.icon

func _on_character_selected(button: Button) -> void:
	if selected_character:
		selected_character.set_selection_state(false)
	
	selected_character = button
	selected_character.set_selection_state(true)

func _on_play_pressed() -> void:
	# Check if we have a character and if it exists in our dictionary map
	if selected_character and button_resource_map.has(selected_character):
		print("Playing with: ", selected_character.character_name)
		
		# Grab the active state
		var current_state = GameState.get_or_create_state()
		
		# --- NEW: Retrieve the resource from the dictionary and duplicate it ---
		var selected_resource = button_resource_map[selected_character]
		current_state.run_data.character_data = selected_resource.duplicate(true)
		
		# Save it to disk
		GlobalState.save()	
		play_pressed.emit()
		get_tree().change_scene_to_file("res://scenes/game_scene/levels/level_1.tscn")
	else:
		print("No character selected!")

func _on_back_pressed() -> void:
	print("Back pressed")
	back_pressed.emit()
	
	# Transition back to the main menu
	get_tree().change_scene_to_file("res://scenes/menus/main_menu/main_menu_with_animations.tscn")
