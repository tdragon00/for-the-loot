extends Node2D

@export var monster_image: Texture2D
@export var elite_image: Texture2D
@export var rest_image: Texture2D
@export var shop_image: Texture2D
@export var treasure_image: Texture2D
@export var boss_image: Texture2D

const MARGIN = 16.0

# Dash Customization Settings
const DASH_LENGTH = 8.0   # Length of each line dash in pixels
const GAP_LENGTH = 6.0    # Space between dashes in pixels
const SCROLL_SPEED = 20.0 # Speed of dash movement

var children: Array = []
var dash_offset: float = 0.0
@onready var sprite: Sprite2D = $Sprite2D
@onready var area_2d: Area2D = $Area2D

func _ready() -> void:
	z_as_relative = false
	
	if sprite:
		sprite.scale = Vector2.ONE
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	if area_2d:
		area_2d.mouse_entered.connect(_on_mouse_entered)
		area_2d.mouse_exited.connect(_on_mouse_exited)

func _on_mouse_entered():
	create_tween().tween_property(sprite, "scale", Vector2(1.25, 1.25), 0.15)

func _on_mouse_exited():
	create_tween().tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.15)
	
func _process(delta: float) -> void:
	
	# Subtle idle sway
	sprite.position.y = sin(Time.get_ticks_msec() * 0.003 + position.x) * 2.0
	if children.size() > 0:
		# Animate the dash offset over time
		dash_offset = fmod(dash_offset + delta * SCROLL_SPEED, DASH_LENGTH + GAP_LENGTH)
		queue_redraw()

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

func _draw() -> void:
	for child in children:
		var dir = (child.position - position).normalized()
		var start_pos = dir * MARGIN
		var end_pos = (child.position - position) - (dir * MARGIN)
		
		_draw_dashed_curve(start_pos, end_pos, Color(0.7, 0.7, 0.7, 0.9), 2.5)

# Helper function to subdivide a line into animated dash segments
func _draw_dashed_line(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	var total_distance = from.distance_to(to)
	var dir = (to - from).normalized()
	var cycle_len = DASH_LENGTH + GAP_LENGTH
	
	# Start drawing with the moving offset
	var curr_dist = dash_offset - cycle_len
	
	while curr_dist < total_distance:
		var segment_start_dist = max(curr_dist, 0.0)
		var segment_end_dist = min(curr_dist + DASH_LENGTH, total_distance)
		
		if segment_end_dist > segment_start_dist:
			var p1 = from + dir * segment_start_dist
			var p2 = from + dir * segment_end_dist
			draw_line(p1, p2, color, width, true)
			
		curr_dist += cycle_len

# Helper: Draws a smooth dashed curve between nodes
func _draw_dashed_curve(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	# 1. Create a curve with an offset control point to form a gentle bend
	var curve = Curve2D.new()
	var mid_point = (from + to) * 0.5
	var line_vector = to - from
	
	# Perpendicular offset to give a natural organic arc
	var perpendicular = Vector2(-line_vector.y, line_vector.x).normalized()
	# Deterministic curve direction based on position coordinates
	var curve_dir = 1.0 if int(from.x + from.y) % 2 == 0 else -1.0
	var control_point = mid_point + (perpendicular * 12.0 * curve_dir)
	
	curve.add_point(from, Vector2.ZERO, control_point - from)
	curve.add_point(to)
	
	# 2. Sample points along the curve
	var curve_points = curve.tessellate(5, 4.0)
	var total_distance = 0.0
	for i in range(curve_points.size() - 1):
		total_distance += curve_points[i].distance_to(curve_points[i + 1])
		
	# 3. Step along sampled points to draw dashed segments
	var cycle_len = DASH_LENGTH + GAP_LENGTH
	var curr_dist = dash_offset - cycle_len
	
	while curr_dist < total_distance:
		var start_d = max(curr_dist, 0.0)
		var end_d = min(curr_dist + DASH_LENGTH, total_distance)
		
		if end_d > start_d:
			var p1 = _sample_position_along_points(curve_points, start_d)
			var p2 = _sample_position_along_points(curve_points, end_d)
			draw_line(p1, p2, color, width, true)
			
		curr_dist += cycle_len


func _sample_position_along_points(points: PackedVector2Array, target_dist: float) -> Vector2:
	var accumulated = 0.0
	for i in range(points.size() - 1):
		var seg_len = points[i].distance_to(points[i + 1])
		if accumulated + seg_len >= target_dist:
			var weight = (target_dist - accumulated) / seg_len
			return points[i].lerp(points[i + 1], weight)
		accumulated += seg_len
	return points[-1]
