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
	
	# Initialize paths array for each active walker
	var paths: Array = []
	for i in range(active_columns.size()):
		paths.append([])
	
	# 2. Advance floor-by-floor simultaneously
	for floor_idx in range(FLOORS):
		var next_columns: Array[int] = []
		
		for path_idx in range(active_columns.size()):
			var current_col = active_columns[path_idx]
			var current_key = Vector2i(floor_idx, current_col)
			
			# Record node in path and global list
			paths[path_idx].append(current_key)
			if not nodes.has(current_key):
				nodes[current_key] = _calculate_node_position(floor_idx, current_col, plane_len)
			
			# Determine valid steps for this walker
			var valid_steps = [0] # Staying in the same column is always allowed
			
			# Check Left step: Only if we aren't at column 0 AND won't cross the left neighbor's step
			if current_col > 0:
				var min_col = 0
				if path_idx > 0:
					# Must stay to the right of or merge with the left neighbor's chosen target column
					min_col = next_columns[path_idx - 1]
				
				if current_col - 1 >= min_col:
					valid_steps.append(-1)
			
			# Check Right step: Only if we aren't at max column
			if current_col < COLUMNS - 1:
				valid_steps.append(1)
				
			# Pick a step and record the target column for floor_idx + 1
			var step = valid_steps[randi() % valid_steps.size()]
			next_columns.append(current_col + step)
		
		# Move all active column trackers up to the next floor state
		active_columns = next_columns

	# 3. Connect all paths on Floor 14 to a single Boss Node on Floor 15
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
		
		# Enforce guaranteed floor types
		if floor_idx == 0:
			room_types[node_key] = MapData.RoomType.MONSTER
		elif floor_idx == 8:
			room_types[node_key] = MapData.RoomType.TREASURE
		elif floor_idx == floors_count - 1:
			room_types[node_key] = MapData.RoomType.REST
		elif floor_idx == floors_count:
			room_types[node_key] = MapData.RoomType.BOSS
		else:
			# Weighted random assignment for intermediate floors
			room_types[node_key] = _get_weighted_random_room()
			
	# Optional: Enforce pacing rules along generated paths
	_apply_pacing_rules(paths, room_types)
	
	return room_types


func _get_weighted_random_room() -> MapData.RoomType:
	var roll = randf()
	if roll < 0.50:
		return MapData.RoomType.MONSTER
	elif roll < 0.65:
		return MapData.RoomType.ELITE
	elif roll < 0.80:
		return MapData.RoomType.REST
	elif roll < 0.90:
		return MapData.RoomType.SHOP
	else:
		return MapData.RoomType.MONSTER # Default fallback / Mystery


func _apply_pacing_rules(paths: Array, room_types: Dictionary) -> void:
	for path in paths:
		for i in range(1, path.size() - 1):
			var current_key = path[i]
			var prev_key = path[i - 1]
			
			# Prevent consecutive REST or SHOP rooms along a path
			if room_types[current_key] == MapData.RoomType.REST and room_types[prev_key] == MapData.RoomType.REST:
				room_types[current_key] = MapData.RoomType.MONSTER
			elif room_types[current_key] == MapData.RoomType.SHOP and room_types[prev_key] == MapData.RoomType.SHOP:
				room_types[current_key] = MapData.RoomType.MONSTER

func _calculate_node_position(floor_idx: int, column_idx: int, plane_len: int) -> Vector2:
	var x_spacing = float(plane_len) / FLOORS
	var y_spacing = float(plane_len) / COLUMNS
	
	var base_x = floor_idx * x_spacing
	var base_y = column_idx * y_spacing
	
	if floor_idx == 0 or floor_idx == FLOORS:
		return Vector2(base_x, base_y)
		
	var offset_x = randf_range(-x_spacing * 0.15, x_spacing * 0.15)
	var offset_y = randf_range(-y_spacing * 0.25, y_spacing * 0.25)
	
	return Vector2(base_x + offset_x, base_y + offset_y)
