class_name Hairball
extends MagicAttack
## Long range, low damage, but hits harder the closer the target is to where
## it was fired. Flies at full size, then shrinks and fades over 10 frames.

const TRAVEL_FRAMES = 34
const SHRINK_FRAMES = 10
## How far a ricochet can jump to its next target.
const BOUNCE_RANGE = 110.0

@export var speed := 240.0
@export var close_damage := 9.0
@export var far_damage := 6.0
## Distance at which damage has dropped all the way to far_damage.
@export var far_distance := 150.0
## How many more enemies it bounces to after the first hit.
@export var bounces := 0

var _origin: Vector2
var _direction: Vector2
var _spent := false
var _hit: Array[Node2D] = []
## Distance covered before the last bounce, so ricochets keep getting weaker.
var _distance_before := 0.0


func _ready() -> void:
	super()
	_origin = global_position
	_direction = Vector2.from_angle(rotation)


func _physics_process(delta: float) -> void:
	position += _direction * speed * delta
	frame += 1
	# A bounce can start already touching the next enemy, which never "enters".
	if not _hit.is_empty():
		for body in get_overlapping_bodies():
			_on_body_entered(body)
	if frame > TRAVEL_FRAMES:
		var remaining := 1.0 - (frame - TRAVEL_FRAMES) / float(SHRINK_FRAMES)
		if remaining <= 0.0:
			queue_free()
			return
		$Sprite2D.scale = Vector2.ONE * remaining
		$Sprite2D.modulate.a = remaining


func damage_at(distance: float) -> float:
	return lerpf(close_damage, far_damage, clampf(distance / far_distance, 0.0, 1.0))


func _on_body_entered(body: Node2D) -> void:
	if _spent or body in _hit or not body.has_method("take_damage"):
		return
	_hit.append(body)
	_distance_before += _origin.distance_to(body.global_position)
	body.take_damage(damage_at(_distance_before), weapon)
	_push(body, _direction)
	var next := _next_target() if bounces > 0 else null
	if next == null:
		_spent = true
		queue_free()
		return
	bounces -= 1
	frame = 0
	$Sprite2D.scale = Vector2.ONE
	$Sprite2D.modulate.a = 1.0
	_origin = global_position
	_direction = global_position.direction_to(next.global_position)
	rotation = _direction.angle()


func _next_target() -> Node2D:
	var nearest: Node2D = null
	var best := BOUNCE_RANGE
	for enemy: Node2D in get_tree().get_nodes_in_group("enemy"):
		var distance := global_position.distance_to(enemy.global_position)
		if enemy not in _hit and distance < best:
			best = distance
			nearest = enemy
	return nearest


func scale_damage(multiplier: float) -> void:
	close_damage *= multiplier
	far_damage *= multiplier


func damage_text() -> String:
	return "%s-%s" % [short_number(far_damage), short_number(close_damage)]
