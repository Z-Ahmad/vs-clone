extends CharacterBody2D
## A loose tooth. Chases Magic (via the Movement component) and can only
## hurt her at close range.
##
## Health is 60, so with the current attack damage it takes 3 scratches (20),
## 5 tail whips (12) or 7-10 hairballs (9 up close, 6 far away).

signal defeated

const POOF = preload("res://Scenes/enemies/effects/death-poof.tscn")

@export var movement_speed := 38.0
@export var damage := 10.0
@export var attack_reach := 20.0
@export var attack_cooldown := 0.9
## Pause between reaching Magic and the first bite.
@export var attack_windup := 0.5
@export var animation_fps := 6.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var flash := HitFlash.new($Sprite2D, Color.RED)
@onready var magic: Node2D = get_tree().get_first_node_in_group("player")

var is_dead := false
var _cooldown := 0.0
var _animation_time := randf()


func _ready() -> void:
	# The sheet is one row of square frames, however many there are.
	sprite.hframes = maxi(1, sprite.texture.get_width() / sprite.texture.get_height())


func _physics_process(delta: float) -> void:
	_animation_time += delta
	sprite.frame = int(_animation_time * animation_fps) % sprite.hframes
	_cooldown -= delta

	if magic == null or magic.is_dead:
		$Movement.movement_speed = 0.0
		return
	var in_reach := global_position.distance_to(magic.global_position) <= attack_reach
	$Movement.movement_speed = 0.0 if in_reach else movement_speed
	if not in_reach:
		_cooldown = maxf(_cooldown, attack_windup)
	elif _cooldown <= 0:
		_cooldown = attack_cooldown
		magic.take_damage(damage)


func take_damage(amount: float) -> void:
	if is_dead:
		return
	flash.play()
	is_dead = $healthbar.take_damage(amount)
	if is_dead:
		_die()


func _die() -> void:
	remove_from_group("enemy")
	defeated.emit()
	$Movement.set_physics_process(false)
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	# Let the red flash of the killing blow show before the poof.
	await get_tree().create_timer(HitFlash.DURATION, false).timeout
	var poof := POOF.instantiate()
	poof.position = global_position
	get_tree().current_scene.add_child(poof)
	queue_free()
