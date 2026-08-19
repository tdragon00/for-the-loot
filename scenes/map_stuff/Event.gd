extends Node2D


const MARGIN = 10

var children: Array = []

func add_child_event(child):
	if !children.has(child):
		children.append(child)
		queue_redraw()

func _draw():
	draw_circle(Vector2.ZERO, 4, Color.WHITE_SMOKE)
	
	for child in children:
		var line = child.position - position
		var normal = line.normalized()
		line -= MARGIN * normal
		var color = Color.GRAY
		draw_circle(Vector2.ZERO, 4, Color.WHITE_SMOKE)
		draw_line(normal * MARGIN, line, color, 2, true)
