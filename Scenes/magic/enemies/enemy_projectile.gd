class_name EnemyProjectile
extends Area2D
## Flies straight at where Magic was when it was thrown, so she can dodge.
## Most weapons destroy it.

const POOF = preload("res://Scenes/enemies/effects/death-poof.tscn")
## The layer of the cat's attacks.
const ATTACKS = 8

@export var speed := 110.0
## Health Magic loses when it hits her.
@export var damage := 10.0
## Distance it flies before disappearing.
@export var reach := 130.0

var _direction: Vector2
var _travelled := 0.0


func _ready() -> void:
	_direction = Vector2.from_angle(rotation)
	body_entered.connect(_on_body_entered)
	collision_mask |= ATTACKS
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	position += _direction * speed * delta
	_travelled += speed * delta
	if _travelled >= reach:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion() or area is not MagicAttack or not area.breaks_projectiles:
		return
	var magic := get_tree().get_first_node_in_group("player")
	if magic:
		magic.stats.projectiles_broken += 1
	var poof := POOF.instantiate()
	poof.position = global_position
	poof.scale *= 0.6
	get_tree().current_scene.add_child.call_deferred(poof)
	queue_free()
