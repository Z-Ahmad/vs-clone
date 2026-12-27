extends Area2D
## A cat treat dropped by a defeated enemy. Heals Magic when she touches it.
## Stays put while she is at full health, so it is never wasted.

const FRAMES = 11
const BLINK_TIME = 3.0

@export var heal_amount := 15.0
## Seconds before it disappears. It blinks for the last few.
@export var lifetime := 15.0
@export var animation_fps := 8.0

var _age := 0.0


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	$Sprite2D.frame = int(_age * animation_fps) % FRAMES
	$Sprite2D.visible = _age < lifetime - BLINK_TIME or int(_age * 8.0) % 2 == 0
	for body in get_overlapping_bodies():
		if body.has_method("heal") and body.heal(heal_amount):
			queue_free()
			return
