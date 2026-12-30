class_name FishBreath
extends MagicAttack
## A stinky cloud that is always around the cat. It hurts enemies as soon as
## they are in it, then over and over for as long as they stay.

@export var animation_fps := 8.0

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
	$Sprite2D.frame = int(_age * animation_fps) % $Sprite2D.hframes
	for body in get_overlapping_bodies():
		if _age >= _next_hurt.get(body.get_instance_id(), 0.0):
			_next_hurt[body.get_instance_id()] = _age + hurt_every
			_on_body_entered(body)
