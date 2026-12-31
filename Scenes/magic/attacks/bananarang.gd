class_name Bananarang
extends MagicAttack
## Flies out, slows down, then speeds back to whoever threw it. Goes through
## every enemy and hits each one once on the way out and once on the way back,
## a bit weaker each time.

signal caught

const CATCH_DISTANCE = 12.0

@export var throw_speed := 320.0
## How far out it turns around.
@export var reach := 125.0
@export var max_return_speed := 380.0
@export var turns_per_second := 2.5
## Each hit does this much of the last one's damage, down to a lowest share of
## the first one's.
@export var damage_kept := 0.85
@export var lowest_damage := 0.4

var thrower: Node2D
var _direction: Vector2
var _speed: float
var _slowing: float
var _returning := false
## Enemies hit since it was thrown or turned around.
var _hit: Array[Node2D] = []
var _strength := 1.0


func _ready() -> void:
	super()
	_direction = Vector2.from_angle(rotation)
	_speed = throw_speed
	_slowing = throw_speed * throw_speed / (2.0 * reach)


func _physics_process(delta: float) -> void:
	$Sprite2D.rotation += turns_per_second * TAU * delta
	if _returning:
		_speed = minf(_speed + _slowing * delta, max_return_speed)
		global_position = global_position.move_toward(thrower.global_position, _speed * delta)
		if global_position.distance_to(thrower.global_position) <= CATCH_DISTANCE:
			caught.emit()
			queue_free()
			return
	else:
		_speed -= _slowing * delta
		position += _direction * maxf(_speed, 0.0) * delta
		if _speed <= 0.0:
			_returning = true
			_speed = 0.0
			_hit.clear()
	# Enemies it turned around on top of never "enter" it a second time.
	for body in get_overlapping_bodies():
		_on_body_entered(body)


func _on_body_entered(body: Node2D) -> void:
	if body in _hit or not body.has_method("take_damage"):
		return
	_hit.append(body)
	body.take_damage(damage * _strength, weapon)
	# Always away from the cat, even on the way back.
	_push(body, thrower.global_position.direction_to(body.global_position))
	_strength = maxf(_strength * damage_kept, lowest_damage)


func damage_text() -> String:
	return "%s-%s" % [short_number(damage * lowest_damage), short_number(damage)]
