extends Node

const FLOORS = 15          # Vertical depth
const COLUMNS = 7          # Horizontal lanes
const PATH_COUNT = 6       # Active path walkers

func generate(plane_len: int, _node_count: int, _path_count: int) -> Node:
	randomize()
	
	var nodes: Dictionary = {}
	
	# 1. Choose starting columns on Floor 0 (sorted left-to-right)
	var active_columns: Array[int] = []
	while active_columns.size() < PATH_COUNT:
		var col = randi() % COLUMNS
		if not active_columns.has(col):
			active_columns.append(col)
	active_columns.sort()
	
	var paths: Array = []
	for i in range(active_columns.size()):
		paths.append([])
	
	# 2. Advance floor-by-floor simultaneously
	for floor_idx in range(FLOORS):
		var next_columns: Array[int] = []
		
		for path_idx in range(active_columns.size()):
			var current_col = active_columns[path_idx]
			var current_key = Vector2i(floor_idx, current_col)
			
			paths[path_idx].append(current_key)
			if not nodes.has(current_key):
				nodes[current_key] = _calculate_node_position(floor_idx, current_col, plane_len)
			
			# Determine valid options for next floor
			var valid_steps = [0] # Staying straight is always allowed
			
			# Check Left Step
			if current_col > 0:
				var min_col = 0
				if path_idx > 0:
					min_col = next_columns[path_idx - 1]
				if current_col - 1 >= min_col:
					valid_steps.append(-1)
			
			# Check Right Step
			if current_col < COLUMNS - 1:
				var max_col = COLUMNS - 1
				if path_idx < active_columns.size() - 1:
					# PREVENT X-CROSSOVER:
					# If the right neighbor is adjacent and hasn't picked a step yet,
					# assume it might move left. To guarantee no crossing,
					# restrict our step if neighbor is in column current_col + 1
					var right_neighbor_col = active_columns[path_idx + 1]
					if right_neighbor_col > current_col + 1:
						valid_steps.append(1)
					else:
						# Neighbor is directly adjacent; only step right if neighbor can't step left
						pass
				else:
					valid_steps.append(1)
					
			var step = valid_steps[randi() % valid_steps.size()]
			next_columns.append(current_col + step)
		
		active_columns = next_columns

	# 3. Connect final floor to Boss Node
	var boss_key = Vector2i(FLOORS, COLUMNS / 2)
	nodes[boss_key] = _calculate_node_position(FLOORS, COLUMNS / 2, plane_len)
	
	for path in paths:
		path.append(boss_key)
		
	var room_types = _assign_room_types(nodes, paths, FLOORS)
	
	var data = preload("res://scenes/map_stuff/MapData.gd").new()
	data.set_paths(paths, nodes)
	data.room_types = room_types
	return data


func _assign_room_types(nodes: Dictionary, paths: Array, floors_count: int) -> Dictionary:
	var room_types: Dictionary = {}
	for node_key in nodes.keys():
		var floor_idx = node_key.x
		if floor_idx == 0:
			room_types[node_key] = MapData.RoomType.MONSTER
		elif floor_idx == 8:
			room_types[node_key] = MapData.RoomType.TREASURE
		elif floor_idx == floors_count - 1:
			room_types[node_key] = MapData.RoomType.REST
		elif floor_idx == floors_count:
			room_types[node_key] = MapData.RoomType.BOSS
		else:
			var roll = randf()
			if roll < 0.50:
				room_types[node_key] = MapData.RoomType.MONSTER
			elif roll < 0.65:
				room_types[node_key] = MapData.RoomType.ELITE
			elif roll < 0.80:
				room_types[node_key] = MapData.RoomType.REST
			elif roll < 0.90:
				room_types[node_key] = MapData.RoomType.SHOP
			else:
				room_types[node_key] = MapData.RoomType.MONSTER
	return room_types


func _calculate_node_position(floor_idx: int, column_idx: int, plane_len: int) -> Vector2:
	var x_spacing = float(plane_len) / FLOORS
	var y_spacing = float(plane_len) / COLUMNS
	
	var base_x = floor_idx * x_spacing
	var base_y = column_idx * y_spacing
	
	if floor_idx == 0 or floor_idx == FLOORS:
		return Vector2(base_x, base_y)
		
	# Subtle non-overlapping offsets
	var offset_x = sin(floor_idx * 1.5 + column_idx) * (x_spacing * 0.15)
	var offset_y = cos(column_idx * 2.0 + floor_idx) * (y_spacing * 0.20)
	
	return Vector2(base_x + offset_x, base_y + offset_y)
