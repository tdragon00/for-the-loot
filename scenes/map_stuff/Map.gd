extends Node2D

const PLANE_LEN = 30
const NODE_COUNT = PLANE_LEN * PLANE_LEN / 12
const PATH_COUNT = 12

const MAP_SCALE = 20.0

var room_types: Dictionary = {}
var events = {}
var event_scene = preload("res://scenes/map_stuff/Event.tscn")

func _ready():
	var generator = preload("res://scenes/map_stuff/MapGenerator.gd").new()
	var map_data = generator.generate(PLANE_LEN, NODE_COUNT, PATH_COUNT)
	
	for k in map_data.nodes.keys():
		var point = map_data.nodes[k]
		var event = event_scene.instantiate()
		event.position = point * MAP_SCALE + Vector2(200, 0)
		
		# 1. Add to tree FIRST so @onready nodes ($Sprite2D) get initialized
		add_child(event)
		events[k] = event
		
		# 2. Set up the room graphics SECOND
		if map_data.room_types.has(k):
			event.setup_room(map_data.room_types[k])
	
	for path in map_data.paths:
		for i in range(path.size() - 1):
			var index1 = path[i]
			var index2 = path[i + 1]
			
			events[index1].add_child_event(events[index2])
