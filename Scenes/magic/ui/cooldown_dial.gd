class_name CooldownDial
extends Control
## A dark circle over a weapon's icon that clears clockwise, like a clock hand,
## until the weapon is ready again.

const SHADE = Color(0.05, 0.03, 0.1, 0.5)
## Points around a whole circle.
const POINTS = 48

## How much of the cooldown is left, from 1 to 0.
var left := 0.0:
	set(value):
		if value != left:
			left = value
			queue_redraw()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(PRESET_FULL_RECT)


func _draw() -> void:
	if left <= 0.0:
		return
	var center := size / 2.0
	var radius := minf(center.x, center.y)
	if left >= 1.0:
		draw_circle(center, radius, SHADE)
		return
	var shape := PackedVector2Array([center])
	var steps := maxi(ceili(POINTS * left), 1)
	for i in steps + 1:
		# From the clock hand round to the top.
		var turn := 1.0 - left * (1.0 - i / float(steps))
		shape.append(center + Vector2.UP.rotated(TAU * turn) * radius)
	draw_colored_polygon(shape, SHADE)
