extends CharacterBody2D
## Magic the cat. Moves with the ui_* actions and attacks automatically.

signal health_changed(current: float, maximum: float)
signal died

@export var movement_speed := 85.0
## Short grace period after a hit so a crowd can't delete her instantly.
@export var invulnerable_time := 0.4

@export_group("Attacks")
@export var scratch_scene: PackedScene
@export var tail_whip_scene: PackedScene
@export var hairball_scene: PackedScene

# "range" is how close a target must be before the attack fires.
# "timer" counts down the seconds until it can fire again.
@onready var attacks := {
	"scratch": {"scene": scratch_scene, "range": 40.0, "cooldown": 0.5, "timer": 0.0, "unlocked": true},
	"tail_whip": {"scene": tail_whip_scene, "range": 62.0, "cooldown": 1.0, "timer": 0.0, "unlocked": false},
	"hairball": {"scene": hairball_scene, "range": 170.0, "cooldown": 0.8, "timer": 0.0, "unlocked": false},
}

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var healthbar = $healthbar
@onready var flash := HitFlash.new($AnimatedSprite2D, Color.WHITE)

var facing_left := false
var is_dead := false
var _invulnerable := 0.0


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_invulnerable -= delta
	_move()
	_update_attacks(delta)


func _move() -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * movement_speed
	if direction.x != 0:
		facing_left = direction.x < 0
	if direction == Vector2.ZERO:
		animated_sprite.play("neutral")
	else:
		animated_sprite.play("walk_left" if facing_left else "walk_right")
	move_and_slide()


func _update_attacks(delta: float) -> void:
	var target := _nearest_enemy()
	for attack in attacks.values():
		attack.timer -= delta
		if not attack.unlocked or attack.timer > 0 or target == null:
			continue
		if global_position.distance_to(target.global_position) <= attack.range:
			attack.timer = attack.cooldown
			_fire(attack.scene, global_position.direction_to(target.global_position))


func _fire(scene: PackedScene, direction: Vector2) -> void:
	var attack := scene.instantiate() as Node2D
	attack.rotation = direction.angle()
	# Mirror instead of turning upside down when aiming left.
	if direction.x < 0:
		attack.scale.y = -1
	if attack is Hairball:
		attack.position = global_position
		get_tree().current_scene.add_child(attack)
	else:
		add_child(attack) # melee attacks stay attached to Magic


func _nearest_enemy() -> Node2D:
	var nearest: Node2D = null
	var best := INF
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy.is_queued_for_deletion():
			continue
		var distance := global_position.distance_squared_to(enemy.global_position)
		if distance < best:
			best = distance
			nearest = enemy
	return nearest


func unlock(attack_name: String) -> void:
	attacks[attack_name].unlocked = true


func take_damage(amount: float) -> void:
	if is_dead or _invulnerable > 0:
		return
	_invulnerable = invulnerable_time
	flash.play()
	is_dead = healthbar.take_damage(amount)
	health_changed.emit(healthbar.current_health, healthbar.max_health)
	if is_dead:
		hide()
		died.emit()


## Returns false when there is nothing to heal, so the pickup can stay.
func heal(amount: float) -> bool:
	if is_dead or healthbar.current_health >= healthbar.max_health:
		return false
	healthbar.heal(amount)
	health_changed.emit(healthbar.current_health, healthbar.max_health)
	animated_sprite.modulate = Color(0.5, 1.6, 0.5)
	create_tween().tween_property(animated_sprite, "modulate", Color.WHITE, 0.3)
	return true
