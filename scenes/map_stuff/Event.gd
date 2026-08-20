extends Node2D

@export var monster_image: Texture2D
@export var elite_image: Texture2D
@export var rest_image: Texture2D
@export var shop_image: Texture2D
@export var treasure_image: Texture2D
@export var boss_image: Texture2D

const MARGIN = 16.0 # Increased slightly to clear icon bounds

var children: Array = []
@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	# Ensures line drawings appear behind the Sprite2D node
	z_as_relative = false

func setup_room(type: MapData.RoomType) -> void:
	match type:
		MapData.RoomType.MONSTER:
			sprite.texture = monster_image
		MapData.RoomType.ELITE:
			sprite.texture = elite_image
		MapData.RoomType.REST:
			sprite.texture = rest_image
		MapData.RoomType.SHOP:
			sprite.texture = shop_image
		MapData.RoomType.TREASURE:
			sprite.texture = treasure_image
		MapData.RoomType.BOSS:
			sprite.texture = boss_image

func add_child_event(child):
	if !children.has(child):
		children.append(child)
		queue_redraw()

func _draw():
	# Only draw the connection lines to children
	for child in children:
		var line = child.position - position
		var normal = line.normalized()
		var target_point = line - (normal * MARGIN)
		var start_point = normal * MARGIN
		var color = Color.GRAY
		
		draw_line(start_point, target_point, color, 2.0, true)
