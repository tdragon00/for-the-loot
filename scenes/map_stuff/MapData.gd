
# MapData.gd
class_name MapData extends Node

enum RoomType { MONSTER, ELITE, REST, SHOP, TREASURE, BOSS }

var paths: Array = []
var nodes: Dictionary = {}        # Key: Vector2i -> Value: Vector2 position
var room_types: Dictionary = {}   # Key: Vector2i -> Value: RoomType enum


func set_paths(paths, points):
	self.paths = paths #dont change?
	
	for path in paths:
		for id in path:
			nodes[id] = points[id]
