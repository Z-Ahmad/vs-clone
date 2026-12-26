class_name Hairball
extends MagicAttack
## Long range, low damage, but hits harder the closer the target is to where
## it was fired. Flies at full size, then shrinks and fades over 10 frames.

const TRAVEL_FRAMES = 34
const SHRINK_FRAMES = 10

@export var speed := 240.0
@export var close_damage := 9.0
@export var far_damage := 6.0
## Distance at which damage has dropped all the way to far_damage.
@export var far_distance := 150.0

var _origin: Vector2
var _direction: Vector2
var _spent := false


func _ready() -> void:
	super()
	_origin = global_position
	_direction = Vector2.from_angle(rotation)


func _physics_process(delta: float) -> void:
	position += _direction * speed * delta
	frame += 1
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
	if _spent or not body.has_method("take_damage"):
		return
	_spent = true # one hairball, one target
	body.take_damage(damage_at(_origin.distance_to(body.global_position)))
	queue_free()
