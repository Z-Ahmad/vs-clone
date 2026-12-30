class_name FishBreath
extends MagicAttack
## A stinky cloud that is always around the cat. It hurts enemies as soon as
## they are in it, then over and over for as long as they stay.

@export var animation_fps := 8.0
## How far the cloud turns each time the picture changes, so it moves in little
## jumps like the drawing does. 7.5 at 8 fps is a full turn every 6 seconds.
@export var degrees_per_frame := 7.5

## Seconds between hurting the same enemy.
var hurt_every := 0.6
var _age := 0.0
## When each enemy can be hurt again. Kept when they leave, so stepping out and
## back in doesn't hurt extra.
var _next_hurt := {}


## Replaces the shared one, which only hurts once on the way in.
func _ready() -> void:
	pass


func _physics_process(delta: float) -> void:
	_age += delta
	var drawing := int(_age * animation_fps)
	$Sprite2D.frame = drawing % $Sprite2D.hframes
	$Sprite2D.rotation = deg_to_rad(fmod(drawing * degrees_per_frame, 360.0))
	for body in get_overlapping_bodies():
		if _age >= _next_hurt.get(body.get_instance_id(), 0.0):
			_next_hurt[body.get_instance_id()] = _age + hurt_every
			_on_body_entered(body)
