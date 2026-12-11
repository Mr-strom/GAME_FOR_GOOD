extends Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var center := size * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.020, 0.020))
	var ink := Color(0.23, 0.39, 0.34, 0.10)
	# Quiet fragments of a municipal street survey at the margins.
	for side in [-1, 1]:
		var origin := center + Vector2(side * 650, 0)
		for i in range(6):
			var a := origin + Vector2(i * 34 * side, -370)
			draw_line(a, a + Vector2(45 * side, 740), ink, 1.0, true)
		for i in range(9):
			var a := origin + Vector2(-70, -320 + i * 80)
			draw_line(a, a + Vector2(280, -15), ink, 1.0, true)
	draw_line(Vector2(center.x-300, center.y-245),Vector2(center.x+300, center.y-245),Color(.3,.46,.4,.30),1.0)
	draw_line(Vector2(center.x-300, center.y+255),Vector2(center.x+300, center.y+255),Color(.3,.46,.4,.30),1.0)
