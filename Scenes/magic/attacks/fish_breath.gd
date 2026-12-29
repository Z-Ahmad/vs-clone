class_name FishBreath
extends MagicAttack
## A stinky cloud that stays around the cat. Each pulse hurts every enemy in it.

@export var animation_fps := 8.0

var _age := 0.0


## Replaces the shared one: only pulses hurt, not walking in.
func _ready() -> void:
	pass


func _physics_process(delta: float) -> void:
	_age += delta
	$Sprite2D.frame = int(_age * animation_fps) % $Sprite2D.hframes


func pulse() -> void:
	for body in get_overlapping_bodies():
		_on_body_entered(body)
