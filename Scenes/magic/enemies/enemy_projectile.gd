class_name EnemyProjectile
extends Area2D
## Flies straight at where Magic was when it was thrown, so she can dodge.

@export var speed := 110.0
## In hearts.
@export var damage := 1.0
## Distance it flies before disappearing.
@export var reach := 130.0
## Turns per second. Leave at 0 to keep pointing where it flies.
@export var spin := 0.0

var _direction: Vector2
var _travelled := 0.0


func _ready() -> void:
	_direction = Vector2.from_angle(rotation)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += _direction * speed * delta
	_travelled += speed * delta
	$Sprite2D.rotation += spin * TAU * delta
	if _travelled >= reach:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
