extends Node2D
## A cat's eye gem worth XP. Drifts to Magic once she comes close enough.

signal collected(value: int)

const PICKUP_DISTANCE = 12.0

@export var value := 1
@export var magnet_radius := 48.0
@export var start_speed := 30.0
@export var acceleration := 260.0
@export var animation_fps := 8.0
@export var frame_count := 10

@onready var magic: Node2D = get_tree().get_first_node_in_group("player")

var _age := randf()
var _speed := 0.0


func _physics_process(delta: float) -> void:
	_age += delta
	$Sprite2D.frame = int(_age * animation_fps) % frame_count
	if magic == null or magic.is_dead:
		return
	var distance := global_position.distance_to(magic.global_position)
	if distance <= PICKUP_DISTANCE:
		collected.emit(value)
		queue_free()
	elif _speed > 0.0 or distance <= magnet_radius:
		# Once caught it keeps coming, speeding up so it can't be outrun.
		_speed = maxf(_speed, start_speed) + acceleration * delta
		global_position = global_position.move_toward(magic.global_position, _speed * delta)
