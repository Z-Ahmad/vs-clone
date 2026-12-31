class_name MagicAttack
extends Area2D
## Shared behaviour: damages each enemy it touches once.
## Timings are counted in physics frames (60 per second).

@export var damage := 10.0
## How hard it pushes enemies away. 0 means not at all.
@export var knockback := 0.0
## A tiny push instead, for weapons that hit something solid. Unlike knockback
## it doesn't stop enemies from walking or hurting.
@export var nudge := 0.0
## Whether it destroys what enemies throw.
@export var breaks_projectiles := true

## Which weapon this belongs to, such as "scratch". Set by the cat.
var weapon := ""

var frame := 0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage, weapon)
		_push(body, global_position.direction_to(body.global_position))


func _push(body: Node2D, direction: Vector2) -> void:
	if body is not NightTerror:
		return
	if knockback > 0.0:
		body.knock_back(direction * knockback)
	elif nudge > 0.0:
		body.nudge(direction * nudge)


func scale_damage(multiplier: float) -> void:
	damage *= multiplier


func damage_text() -> String:
	return short_number(damage)


## 20.0 becomes "20" and 0.434 becomes "0.43".
static func short_number(number: float) -> String:
	return ("%.2f" % number).rstrip("0").rstrip(".")
