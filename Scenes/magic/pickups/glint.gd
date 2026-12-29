extends Sprite2D
## A sparkle over the rarer pickups. Grows, shrinks again, then waits a bit.

@export var animation_fps := 14.0
## Seconds between sparkles.
@export var pause := 0.9

# Starts at a random point, so pickups don't all sparkle together.
@onready var _age := randf() * _cycle()


func _physics_process(delta: float) -> void:
	_age = fmod(_age + delta, _cycle())
	var step := int(_age * animation_fps)
	visible = step < _steps()
	if visible:
		frame = hframes - 1 - absi(step - hframes + 1)


func _cycle() -> float:
	return _steps() / animation_fps + pause


## Up to the last picture and back down again.
func _steps() -> int:
	return 2 * hframes - 1
