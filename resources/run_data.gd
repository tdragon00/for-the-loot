class_name RunData
extends Resource

## The currently selected character ID or scene path
@export var character_data: CharacterClassData # <-- Change "Resource" to "CharacterClassData"

## An array of item IDs the player has collected this run
@export var items: Array[String] = []

## A dictionary to hold volatile stats (e.g., {"health": 100, "strength": 15})
@export var stats: Dictionary = {}

## Map generation and tracking
@export var map_seed: int = 0
@export var visited_map_nodes: Array[String] = []

## Run-specific statistics
@export var run_time: float = 0.0
@export var enemies_killed: int = 0
@export var damage_dealt: int = 0
