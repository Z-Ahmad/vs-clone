extends Area2D
## A cat treat dropped by a defeated enemy. Heals Magic when she touches it.
## Never disappears, and stays put while she is at full health.

const FRAMES = 11

## About one heart.
@export var heal_amount := 11.0
@export var animation_fps := 8.0

var _age := 0.0


func _physics_process(delta: float) -> void:
	_age += delta
	$Sprite2D.frame = int(_age * animation_fps) % FRAMES
	for body in get_overlapping_bodies():
		if body.has_method("heal") and body.heal(heal_amount):
			queue_free()
			return
