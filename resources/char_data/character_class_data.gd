class_name CharacterClassData
extends Resource

@export var class_name_str: String = "Warrior"
@export_multiline var description: String = ""

@export_group("Base Stats")
@export var max_hp: int = 100
@export var magic_power: int = 10
@export var defense: int = 5
@export var strength: int = 5
@export var speed: float = 100.0

@export_group("Visuals")
@export var icon: Texture2D
