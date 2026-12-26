class_name MagicAttack
extends Area2D
## Shared behaviour: damages each enemy it touches once.
## Timings are counted in physics frames (60 per second).

@export var damage := 10.0

var frame := 0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
