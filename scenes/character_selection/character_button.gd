extends Button

signal character_selected(button)

@export var character_name: String = "":
	set(value):
		character_name = value
		if is_node_ready():
			name_label.text = value

@export var character_traits: String = "":
	set(value):
		character_traits = value
		if is_node_ready():
			traits_label.text = value

@export var character_sprite: Texture2D:
	set(value):
		character_sprite = value
		if is_node_ready():
			sprite_rect.texture = value

@onready var name_label: Label = $MarginContainer/VBoxContainer/NameLabel
@onready var traits_label: Label = $MarginContainer/VBoxContainer/TraitsLabel
@onready var sprite_rect: TextureRect = $MarginContainer/VBoxContainer/Sprite

var is_selected: bool = false
var default_mode_stylebox: StyleBox
var default_stylebox: StyleBoxFlat

func _ready() -> void:
	name_label.text = character_name
	traits_label.text = character_traits
	sprite_rect.texture = character_sprite
	
	# Store default stylebox to revert later
	var stylebox = get_theme_stylebox("normal")
	if stylebox:
		default_mode_stylebox = stylebox
	
	# Prepare selection stylebox
	var selection_style = StyleBoxFlat.new()
	selection_style.border_width_left = 4
	selection_style.border_width_top = 4
	selection_style.border_width_right = 4
	selection_style.border_width_bottom = 4
	selection_style.border_color = Color.WHITE
	selection_style.bg_color = Color(0, 0, 0, 0.3) # Slight dark overlay
	
	self.add_theme_stylebox_override("normal", selection_style)
	self.add_theme_stylebox_override("hover", selection_style)
	self.add_theme_stylebox_override("pressed", selection_style)
	
	# Hide the selection style initially by setting it to a transparent/default one
	set_selection_state(false)


func set_selection_state(selected: bool) -> void:
	is_selected = selected
	if is_selected:
		# We'll use a specific style for selected
		var selection_style = StyleBoxFlat.new()
		selection_style.border_width_left = 4
		selection_style.border_width_top = 4
		selection_style.border_width_right = 4
		selection_style.border_width_bottom = 4
		selection_style.border_color = Color.WHITE
		selection_style.bg_color = Color(0, 0, 0, 0.4)
		add_theme_stylebox_override("normal", selection_style)
		add_theme_stylebox_override("hover", selection_style)
		add_theme_stylebox_override("pressed", selection_style)
	else:
		if default_mode_stylebox:
			add_theme_stylebox_override("normal", default_mode_stylebox)
			add_theme_stylebox_override("hover", default_mode_stylebox)
			add_theme_stylebox_override("pressed", default_mode_stylebox)
		else:
			remove_theme_stylebox_override("normal")
			remove_theme_stylebox_override("hover")
			remove_theme_stylebox_override("pressed")

func _pressed() -> void:
	character_selected.emit(self)
