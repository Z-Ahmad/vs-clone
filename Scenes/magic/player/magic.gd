extends CharacterBody2D
## Magic the cat. Moves with the ui_* actions and attacks automatically.

signal health_changed(current: float, maximum: float)
signal died

## Moving within this many degrees of straight up or down counts as walking
## forward instead of sideways.
const FRONT_ANGLE = 25.0

@export var movement_speed := 85.0
## Short grace period after a hit so a crowd can't delete her instantly.
@export var invulnerable_time := 0.4
## All weapon damage is multiplied by this.
@export var damage_multiplier := 1.0
## Shown in the pause menu, but nothing uses it yet.
@export var luck := 0

@export_group("Attacks")
## Degrees between hairballs when several are fired at once.
@export var hairball_spread := 14.0
## Seconds between the two swings of Double Whip.
@export var second_whip_delay := 0.12
## Push from the first Heavy Tail, and how much each further one adds.
@export var knockback_base := 200.0
@export var knockback_step := 70.0
@export var scratch_scene: PackedScene
@export var tail_whip_scene: PackedScene
@export var hairball_scene: PackedScene

# "range" is how close a target must be before the attack fires. The tail whip
# has none: it never aims, and swings whenever it is ready.
# "timer" counts down the seconds until it can fire again.
@onready var attacks := {
	"scratch": {"scene": scratch_scene, "range": 40.0, "cooldown": 0.5, "timer": 0.0, "unlocked": true},
	"tail_whip": {"scene": tail_whip_scene, "cooldown": 1.0, "timer": 0.0, "unlocked": false},
	"hairball": {"scene": hairball_scene, "range": 170.0, "cooldown": 0.8, "timer": 0.0, "unlocked": false},
}

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var healthbar = $healthbar
@onready var flash := HitFlash.new($AnimatedSprite2D, Color.WHITE)

## Upgrades taken so far and how many times, such as {"bigger": 2}.
## She starts with Scratch, so its own upgrades can be offered.
var levels := {"scratch": 1}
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
	velocity = direction * movement_speed * move_scale()
	var walking_front := absf(direction.x) <= absf(direction.y) * tan(deg_to_rad(FRONT_ANGLE))
	if not walking_front:
		facing_left = direction.x < 0
	if direction == Vector2.ZERO:
		animated_sprite.play("neutral")
	elif walking_front:
		animated_sprite.play("walk_front")
	else:
		animated_sprite.play("walk_left" if facing_left else "walk_right")
	move_and_slide()


func _update_attacks(delta: float) -> void:
	var target := _nearest_enemy()
	for id: String in attacks:
		var attack: Dictionary = attacks[id]
		attack.timer -= delta
		if not attack.unlocked or attack.timer > 0:
			continue
		var direction := Vector2.ZERO
		if attack.has("range"):
			if target == null or not _in_range(id, target):
				continue
			direction = global_position.direction_to(target.global_position)
		attack.timer = attack.cooldown * cooldown_scale()
		_attack(id, direction)


func _in_range(id: String, target: Node2D) -> bool:
	# Scratch reaches farther as it grows. Hairballs just get fatter.
	var reach: float = attacks[id].range * (1.0 if id == "hairball" else weapon_size())
	return global_position.distance_to(target.global_position) <= reach


func _attack(id: String, direction: Vector2) -> void:
	match id:
		"tail_whip":
			_swing_tail()
		"hairball":
			var count := 1 + level("more_hairballs")
			for i in count:
				var turn := deg_to_rad(hairball_spread) * (i - (count - 1) / 2.0)
				var ball: Hairball = _spawn(id, direction.rotated(turn))
				ball.position = global_position
				ball.speed *= 1.0 + Upgrades.PROJECTILE_SPEED_STEP * level("projectile_speed")
				ball.bounces = level("ricochet")
				get_tree().current_scene.add_child(ball)
		_:
			add_child(_spawn(id, direction)) # stays attached to Magic


## Her tail is behind her, so it first swings behind and low, with the
## tail upside down. Double Whip follows up in front and high, right way up.
func _swing_tail() -> void:
	var behind := Vector2.RIGHT if facing_left else Vector2.LEFT
	_whip(behind)
	if level("both_sides") > 0:
		await get_tree().create_timer(second_whip_delay, false).timeout
		if not is_dead:
			_whip(-behind, true)


func _whip(direction: Vector2, in_front := false) -> void:
	var whip := _spawn("tail_whip", direction)
	if in_front:
		whip.scale.y *= -1
	if level("knockback") > 0:
		whip.knockback = knockback_base + knockback_step * (level("knockback") - 1)
	add_child(whip)


func _spawn(id: String, direction: Vector2) -> MagicAttack:
	var attack: MagicAttack = attacks[id].scene.instantiate()
	attack.rotation = direction.angle()
	attack.scale = Vector2.ONE * weapon_size()
	attack.scale_damage(weapon_damage(id))
	# Mirror instead of turning upside down when aiming left.
	if direction.x < 0:
		attack.scale.y *= -1
	return attack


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


func level(id: String) -> int:
	return levels.get(id, 0)


func move_scale() -> float:
	return 1.0 + Upgrades.MOVE_STEP * level("move_speed")


func cooldown_scale() -> float:
	return 1.0 / (1.0 + Upgrades.ATTACK_SPEED_STEP * level("attack_speed"))


## One line for the pause menu, such as "20 damage every 0.5s".
func describe_attack(id: String) -> String:
	var attack: MagicAttack = attacks[id].scene.instantiate()
	attack.scale_damage(weapon_damage(id))
	var text := "%s damage every %ss" % [attack.damage_text(), MagicAttack.short_number(attacks[id].cooldown * cooldown_scale())]
	attack.free()
	return text


## Damage of every weapon compared to normal.
func overall_damage() -> float:
	return damage_multiplier * (1.0 + Upgrades.MILK_STEP * level("milk"))


## Damage of one weapon compared to normal, its own upgrades included.
func weapon_damage(id: String) -> float:
	return overall_damage() * (1.0 + Upgrades.WEAPON_DAMAGE_STEP * level(id + "_damage"))


func weapon_size() -> float:
	return 1.0 + Upgrades.BIGGER_STEP * level("bigger")


func take_upgrade(id: String) -> void:
	levels[id] = level(id) + 1
	if attacks.has(id):
		attacks[id].unlocked = true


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
