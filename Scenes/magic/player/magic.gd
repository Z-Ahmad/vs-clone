extends CharacterBody2D
## The cat being played. Moves with the ui_* actions and attacks automatically.
## Magic unless the main scene calls become() with another one from cats.gd.

signal health_changed(current: float, maximum: float)
signal died

## Moving within this many degrees of straight up or down counts as walking
## forward instead of sideways.
const FRONT_ANGLE = 25.0
## Where the right hand is. The left one is mirrored.
const HAND = Vector2(10.5, 4.5)
## The laser pointer is held up this many degrees while it isn't firing.
const POINTER_REST = 35.0
## How quickly a push wears off.
const KNOCKBACK_FADE = 8.0

@export var movement_speed := 85.0
## Short grace period after a hit so a crowd can't delete her instantly.
@export var invulnerable_time := 0.4
## The same, after a hit that takes nearly everything.
@export var big_hit_invulnerable_time := 1.0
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
## Seconds between the claws of Triple Scratch. Matches its sound.
@export var claw_gap := 0.11
@export var scratch_scene: PackedScene
@export var tail_whip_scene: PackedScene
@export var hairball_scene: PackedScene
@export var bananarang_scene: PackedScene
@export var katana_scene: PackedScene
@export var laser_scene: PackedScene
@export var fish_breath_scene: PackedScene
## When several bananarangs are ready, wait this long between throws.
@export var bananarang_gap := 0.25

# "range" is how close a target must be before the attack fires. The tail whip
# has none: it never aims, and swings whenever it is ready. The katana only
# counts enemies on the side the cat faces. Fish breath is always on, so its
# "cooldown" is how often it hurts the same enemy.
# "timer" counts down the seconds until it can fire again. Bananarangs have a
# timer each instead, and it only starts once that one has been caught.
@onready var attacks := {
	"scratch": {"scene": scratch_scene, "range": 40.0, "cooldown": 0.5, "timer": 0.0, "unlocked": false},
	"tail_whip": {"scene": tail_whip_scene, "cooldown": 1.0, "timer": 0.0, "unlocked": false},
	"hairball": {"scene": hairball_scene, "range": 170.0, "cooldown": 0.8, "timer": 0.0, "unlocked": false},
	"bananarang": {"scene": bananarang_scene, "range": 135.0, "cooldown": 0.6, "timer": 0.0, "unlocked": false},
	"katana": {"scene": katana_scene, "range": 100.0, "cooldown": 10.0, "timer": 0.0, "unlocked": false},
	"laser": {"scene": laser_scene, "range": 200.0, "cooldown": 1.6, "timer": 0.0, "unlocked": false},
	"fish_breath": {"scene": fish_breath_scene, "cooldown": 0.6, "timer": 0.0, "unlocked": false},
}

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var healthbar = $healthbar
@onready var flash := HitFlash.new($AnimatedSprite2D, Color.WHITE)

## Upgrades taken so far and how many times, such as {"bigger": 2}.
## The starting weapon counts, so its own upgrades can be offered.
var levels := {}
## Set by the main scene. Makes the cat's own stat better.
var run_level := 1:
	set(value):
		run_level = value
		if level("fish_breath") > 0:
			_update_breath()
var stats := RunStats.new()
var facing_left := false
var is_dead := false
var cat := ""
var _invulnerable := 0.0
var _knockback := Vector2.ZERO
var _beam: Laser
var _beam_hand := Vector2.ZERO
var _breath: FishBreath
## Seconds until each bananarang can be thrown. INF while it is in the air.
var _bananarang_timers: Array[float] = []
var _bananarang_wait := 0.0


func _ready() -> void:
	if cat == "":
		become("magic")


## Starts over as this cat, with only its own weapon.
func become(id: String) -> void:
	cat = id
	animated_sprite.sprite_frames = Cats.ALL[id].frames
	animated_sprite.play("neutral")
	levels = {}
	run_level = 1
	stats = RunStats.new()
	for attack: Dictionary in attacks.values():
		attack.unlocked = false
	if is_instance_valid(_breath):
		_breath.queue_free()
		_breath = null
	take_upgrade(Cats.ALL[id].weapon)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_invulnerable -= delta
	_move(delta)
	_update_attacks(delta)
	_hold_pointer()


func _move(delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * movement_speed * move_scale() + _knockback
	_knockback *= exp(-KNOCKBACK_FADE * delta)
	var walking_front := absf(direction.x) <= absf(direction.y) * tan(deg_to_rad(FRONT_ANGLE))
	if not walking_front:
		facing_left = direction.x < 0
	# Cats without a drawing for walking left use the mirrored right one.
	animated_sprite.flip_h = false
	if direction == Vector2.ZERO:
		animated_sprite.play("neutral")
	elif walking_front:
		animated_sprite.play("walk_front")
	elif facing_left and animated_sprite.sprite_frames.has_animation("walk_left"):
		animated_sprite.play("walk_left")
	else:
		animated_sprite.play("walk_right")
		animated_sprite.flip_h = facing_left
	move_and_slide()


func _update_attacks(delta: float) -> void:
	var target := _nearest_enemy()
	for id: String in attacks:
		var attack: Dictionary = attacks[id]
		if id == "fish_breath":
			continue # always on
		if id == "bananarang":
			_update_bananarangs(delta, target)
			continue
		attack.timer -= delta
		if not attack.unlocked or attack.timer > 0:
			continue
		if id == "laser" and is_instance_valid(_beam):
			continue # one beam at a time
		var direction := Vector2.ZERO
		if id == "katana":
			if not _enemy_in_front(attack.range):
				continue
		elif attack.has("range"):
			if target == null or not _in_range(id, target):
				continue
			direction = global_position.direction_to(target.global_position)
			if id == "laser":
				# Aim from the hand on that side, so the beam goes through the target.
				_beam_hand = _hand(direction.x < 0)
				var from_hand := target.global_position - global_position - _beam_hand
				if from_hand.length() > 1.0:
					direction = from_hand.normalized()
		attack.timer = weapon_cooldown(id)
		_attack(id, direction)


## Throws at most one at a time, however many are ready.
func _update_bananarangs(delta: float, target: Node2D) -> void:
	if not attacks.bananarang.unlocked:
		return
	while _bananarang_timers.size() < 1 + level("more_bananarangs"):
		_bananarang_timers.append(0.0)
	_bananarang_wait -= delta
	for i in _bananarang_timers.size():
		_bananarang_timers[i] -= delta
	if _bananarang_wait > 0 or target == null or not _in_range("bananarang", target):
		return
	for i in _bananarang_timers.size():
		if _bananarang_timers[i] <= 0:
			_bananarang_wait = bananarang_gap
			_bananarang_timers[i] = INF
			var banana: Bananarang = _spawn("bananarang", global_position.direction_to(target.global_position))
			banana.position = global_position
			banana.thrower = self
			banana.caught.connect(_on_bananarang_caught.bind(i))
			get_tree().current_scene.add_child(banana)
			$BananarangSound.play()
			stats.add(stats.uses, "bananarang")
			return


func _on_bananarang_caught(index: int) -> void:
	_bananarang_timers[index] = weapon_cooldown("bananarang")


func _enemy_in_front(reach: float) -> bool:
	for enemy: Node2D in get_tree().get_nodes_in_group("enemy"):
		var offset := enemy.global_position - global_position
		if offset.length() - enemy.extra_reach <= reach and (offset.x < 0) == facing_left:
			return true
	return false


func _in_range(id: String, target: Node2D) -> bool:
	# Scratch reaches farther as it grows. Things that fly just get fatter.
	var reach: float = attacks[id].range * (weapon_size() if id == "scratch" else 1.0)
	return _distance_to(target) <= reach


func _attack(id: String, direction: Vector2) -> void:
	if id != "hairball" and id != "tail_whip":
		stats.add(stats.uses, id)
	match id:
		"scratch":
			_scratch(direction)
		"tail_whip":
			_swing_tail()
		"katana":
			var katana: Katana = _spawn(id, Vector2.LEFT if facing_left else Vector2.RIGHT)
			katana.bleed_ticks += Upgrades.BLEED_STEP * level("katana_bleed")
			add_child(katana)
		"laser":
			_beam = _spawn(id, direction)
			_beam.position = _beam_hand
			add_child(_beam)
		"hairball":
			var count := 1 + level("more_hairballs")
			stats.add(stats.uses, id, count)
			for i in count:
				var turn := deg_to_rad(hairball_spread) * (i - (count - 1) / 2.0)
				var ball: Hairball = _spawn(id, direction.rotated(turn))
				ball.position = global_position
				ball.speed *= 1.0 + Upgrades.PROJECTILE_SPEED_STEP * level("projectile_speed")
				ball.bounces = level("ricochet")
				get_tree().current_scene.add_child(ball)
		_:
			add_child(_spawn(id, direction)) # stays attached to Magic


## Triple Scratch claws three times in the same spot, the middle one mirrored.
func _scratch(direction: Vector2) -> void:
	if level("triple_scratch") == 0:
		$ScratchSound.play()
		add_child(_spawn("scratch", direction))
		return
	$TripleScratchSound.play()
	for i in 3:
		var claw := _spawn("scratch", direction)
		if i == 1:
			claw.scale.y *= -1
		add_child(claw)
		await get_tree().create_timer(claw_gap, false).timeout
		if is_dead:
			return


## Fish breath has no cooldown. The cloud is made once, then every upgrade
## brings its size, damage and speed up to date.
func _update_breath() -> void:
	if not is_instance_valid(_breath):
		_breath = fish_breath_scene.instantiate()
		_breath.set_meta("damage", _breath.damage)
		_breath.weapon = "fish_breath"
		add_child(_breath)
	_breath.scale = Vector2.ONE * weapon_size()
	_breath.damage = _breath.get_meta("damage") * weapon_damage("fish_breath")
	_breath.hurt_every = weapon_cooldown("fish_breath")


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
	stats.add(stats.uses, "tail_whip")
	whip.get_node("Pivot/Sprite2D").texture = Cats.ALL[cat].tail
	if in_front:
		whip.scale.y *= -1
	if level("knockback") > 0:
		whip.knockback = knockback_base + knockback_step * (level("knockback") - 1)
	add_child(whip)


func _spawn(id: String, direction: Vector2) -> MagicAttack:
	var attack: MagicAttack = attacks[id].scene.instantiate()
	attack.weapon = id
	attack.rotation = direction.angle()
	attack.scale = Vector2.ONE * weapon_size()
	attack.scale_damage(weapon_damage(id))
	if attack is Laser:
		attack.longer = Upgrades.BEAM_STEP * level("laser_length")
	# Mirror instead of turning upside down when aiming left.
	if direction.x < 0:
		attack.scale.y *= -1
	return attack


func _hand(left: bool) -> Vector2:
	return HAND * Vector2(-1, 1) if left else HAND


## Shows the laser pointer in the cat's hand, along the beam while it fires.
func _hold_pointer() -> void:
	$LaserPointer.visible = attacks.laser.unlocked
	$LaserPointer.scale = Vector2.ONE * weapon_size()
	if is_instance_valid(_beam):
		$LaserPointer.position = _beam_hand
		$LaserPointer.rotation = _beam.rotation
	else:
		var up := deg_to_rad(POINTER_REST)
		$LaserPointer.position = _hand(facing_left)
		$LaserPointer.rotation = up - PI if facing_left else -up


func _nearest_enemy() -> Node2D:
	var nearest: Node2D = null
	var best := INF
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy.is_queued_for_deletion():
			continue
		var distance := _distance_to(enemy)
		if distance < best:
			best = distance
			nearest = enemy
	return nearest


func _distance_to(enemy: Node2D) -> float:
	return global_position.distance_to(enemy.global_position) - enemy.extra_reach


func level(id: String) -> int:
	return levels.get(id, 0)


## How much better this cat's own stat has become. 1 for the other stats.
func growth(stat: String) -> float:
	var kind: Dictionary = Cats.ALL.get(cat, {})
	if kind.get("grows", "") != stat:
		return 1.0
	return 1.0 + minf(kind.step * (run_level - 1), kind.most)


func move_scale() -> float:
	return (1.0 + Upgrades.MOVE_STEP * level("move_speed")) * growth("speed")


func cooldown_scale() -> float:
	return 1.0 / ((1.0 + Upgrades.ATTACK_SPEED_STEP * level("attack_speed")) * growth("cooldown"))


## How much of a weapon's cooldown is left, from 1 to 0. Bananarangs count from
## the catch, and only the next one that is ready matters.
func cooldown_left(id: String) -> float:
	var seconds: float = attacks[id].timer
	if id == "bananarang":
		seconds = _bananarang_timers.min() if _bananarang_timers else 0.0
	return clampf(seconds / weapon_cooldown(id), 0.0, 1.0)


## Seconds between attacks. For a bananarang, from catching it to throwing it.
func weapon_cooldown(id: String) -> float:
	var seconds: float = attacks[id].cooldown * cooldown_scale()
	if id == "bananarang":
		seconds /= 1.0 + Upgrades.CATCH_STEP * level("bananarang_cooldown")
	elif id == "laser":
		seconds /= 1.0 + Upgrades.RECHARGE_STEP * level("laser_cooldown")
	elif id == "fish_breath":
		seconds /= 1.0 + Upgrades.BREATH_STEP * level("fish_breath_speed")
	return seconds


## One line for the pause menu, such as "20 damage every 0.5s".
func describe_attack(id: String) -> String:
	if id == "katana":
		return "Half of their health every %ss" % MagicAttack.short_number(weapon_cooldown(id))
	var attack: MagicAttack = attacks[id].scene.instantiate()
	attack.scale_damage(weapon_damage(id))
	if attack is Laser:
		attack.longer = Upgrades.BEAM_STEP * level("laser_length")
	var wording := "%s damage, %ss after a catch" if id == "bananarang" else "%s damage every %ss"
	if id == "scratch" and level("triple_scratch") > 0:
		wording = "3 x " + wording
	elif id == "fish_breath":
		wording = "Always on, " + wording
	var text := wording % [attack.damage_text(), MagicAttack.short_number(weapon_cooldown(id))]
	attack.free()
	return text


## Damage of every weapon compared to normal.
func overall_damage() -> float:
	return damage_multiplier * (1.0 + Upgrades.MILK_STEP * level("milk")) * growth("damage")


## Damage of one weapon compared to normal, its own upgrades included.
func weapon_damage(id: String) -> float:
	return overall_damage() * (1.0 + Upgrades.WEAPON_DAMAGE_STEP * level(id + "_damage"))


func weapon_size() -> float:
	return 1.0 + Upgrades.BIGGER_STEP * level("bigger")


func take_upgrade(id: String) -> void:
	levels[id] = level(id) + 1
	if attacks.has(id):
		attacks[id].unlocked = true
		stats.owned_since.get_or_add(id, stats.time)
	if level("fish_breath") > 0:
		_update_breath()


func take_damage(amount: float) -> void:
	if is_dead or _invulnerable > 0:
		return
	_invulnerable = invulnerable_time
	$HurtSound.play()
	flash.play()
	stats.damage_taken += minf(amount, healthbar.current_health)
	is_dead = healthbar.take_damage(amount)
	health_changed.emit(healthbar.current_health, healthbar.max_health)
	if is_dead:
		hide()
		died.emit()


## Takes away all but this much health, even right after another hit. She is
## safe for a moment afterwards, or the next touch would always be the end.
func leave_with(health: float) -> void:
	if healthbar.current_health <= health:
		return
	_invulnerable = 0.0
	take_damage(healthbar.current_health - health)
	_invulnerable = big_hit_invulnerable_time


## Pushes her away. She can still walk while it wears off.
func knock_back(push: Vector2) -> void:
	_knockback = push


## Returns false when there is nothing to heal, so the pickup can stay.
func heal(amount: float) -> bool:
	if is_dead or healthbar.current_health >= healthbar.max_health:
		return false
	stats.healed += minf(amount, healthbar.max_health - healthbar.current_health)
	healthbar.heal(amount)
	$HealSound.play()
	health_changed.emit(healthbar.current_health, healthbar.max_health)
	animated_sprite.modulate = Color(0.5, 1.6, 0.5)
	create_tween().tween_property(animated_sprite, "modulate", Color.WHITE, 0.3)
	return true
