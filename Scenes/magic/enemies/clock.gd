class_name Clock
extends NightTerror
## Rushes at Magic, pushing other enemies out of its way. If it reaches her it
## breaks apart and explodes, which leaves her with almost no health.

## Played together, the last one on top.
const EFFECTS = [
	preload("res://Scenes/magic/effects/clock_break.tscn"),
	preload("res://Scenes/magic/effects/explosion.tscn"),
]

## What Magic has left after the explosion.
@export var health_left := 1.0
## How hard the explosion pushes her away.
@export var push := 240.0


func _touch() -> void:
	is_dead = true
	remove_from_group("enemy")
	for scene: PackedScene in EFFECTS:
		var effect := scene.instantiate()
		effect.position = global_position
		get_tree().current_scene.add_child(effect)
	magic.leave_with(health_left)
	magic.knock_back(global_position.direction_to(magic.global_position) * push)
	queue_free()
