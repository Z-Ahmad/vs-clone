class_name MagicAttack
extends Area2D
## Shared behaviour: damages each enemy it touches once.
## Timings are counted in physics frames (60 per second).

@export var damage := 10.0
## How hard it pushes enemies away. 0 means not at all.
@export var knockback := 0.0

var frame := 0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		if knockback > 0.0 and body.has_method("knock_back"):
			body.knock_back(global_position.direction_to(body.global_position) * knockback)


func scale_damage(multiplier: float) -> void:
	damage *= multiplier


func damage_text() -> String:
	return short_number(damage)


## 20.0 becomes "20" and 0.434 becomes "0.43".
static func short_number(number: float) -> String:
	return ("%.2f" % number).rstrip("0").rstrip(".")
