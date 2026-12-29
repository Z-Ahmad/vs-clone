extends Sprite2D
## A sparkle over the rarer pickups. Grows, shrinks again, then waits a bit.

## The sheet has two bigger pictures after this one, but they hide the pickup.
const BIGGEST = 4

@export var animation_fps := 14.0
## Seconds between sparkles.
@export var pause := 0.9

# Starts at a random point, so pickups don't all sparkle together.
@onready var _age := randf() * _cycle()


func _physics_process(delta: float) -> void:
	_age = fmod(_age + delta, _cycle())
	var step := int(_age * animation_fps)
	# 0 is empty, so it also covers the wait.
	frame = maxi(0, BIGGEST - absi(step - BIGGEST))


func _cycle() -> float:
	return 2.0 * BIGGEST / animation_fps + pause
