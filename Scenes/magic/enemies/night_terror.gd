class_name NightTerror
extends CharacterBody2D
## Any enemy. Chases Magic (via the Movement component) and hurts her while
## its Hurtbox touches her. Give it a projectile_scene and it also keeps its
## distance and throws things.

signal defeated

## How quickly knockback wears off.
const KNOCKBACK_FADE = 8.0
## A push slower than this is over.
const KNOCKBACK_OVER = 10.0
## Seconds between bleeds.
const BLEED_INTERVAL = 0.5

## The radius of a tooth, which the ranges of weapons are meant for.
const USUAL_RADIUS = 10.0

const POOF = preload("res://Scenes/enemies/effects/death-poof.tscn")

@export var movement_speed := 38.0
## Turn off for enemies that keep the same speed all night.
@export var gets_faster := true
## Raised over the night by the main scene.
@export var speed_scale := 1.0
## Health Magic loses each time it touches her.
@export var damage := 5.0
## Raised over the night by the main scene. Also applies to what it throws.
@export var damage_scale := 1.0
## Touching Magic hurts at once, then again this often while still touching.
@export var damage_interval := 0.9
## Chance of dropping a cat treat when defeated, from 0 to 1.
@export var treat_chance := 0.03
## Chance of dropping a golden treat instead, which heals three hearts.
@export var golden_treat_chance := 0.0
## Chance of dropping a cat's eye gem, and how much XP it is worth.
@export var gem_chance := 0.6
@export var gem_value := 1
## 1 takes full knockback and slowing, 0 can't be moved or slowed. Lower for
## bigger enemies.
@export var knockback_taken := 1.0
@export var animation_fps := 6.0
## Only needed when the sheet has several rows. 0 works it out from the sheet.
@export var frame_count := 0
## How far above its middle the damage numbers appear.
@export var number_height := 14.0
## Mirrors the sprite to face Magic.
@export var turns := false
## Which way the sheet is drawn. Only matters if it turns.
@export var drawn_facing_left := false

@export_group("Ranged attack")
## Leave empty for enemies that only hurt by touching.
@export var projectile_scene: PackedScene
## Stops approaching and starts throwing once this close (and on screen).
@export var throw_range := 0.0
@export var throw_interval := 2.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var hurtbox: Area2D = $Hurtbox
@onready var flash := HitFlash.new($Sprite2D, Color.RED)
@onready var magic: Node2D = get_tree().get_first_node_in_group("player")

## Weapons can reach bigger enemies from this much farther away, since their
## middle is farther from their edge.
@onready var extra_reach := maxf($CollisionShape2D.shape.get_rect().size.y / 2.0 - USUAL_RADIUS, 0.0)

var is_dead := false
var _cooldown := 0.0
var _throw_timer := 0.6
var _knockback := Vector2.ZERO
## Can't walk or hurt until the push is over. Nudges don't do this.
var _staggered := false
var _slowed_by := 0.0
var _slow_timer := 0.0
var _animation_time := randf()
var _bleed_damage := 0.0
var _bleeds_left := 0
var _bleed_timer := 0.0
var _bleed_weapon := ""


func _ready() -> void:
	if frame_count == 0:
		# One row of square frames, however many there are.
		sprite.hframes = maxi(1, sprite.texture.get_width() / sprite.texture.get_height())
		frame_count = sprite.hframes


func _physics_process(delta: float) -> void:
	_animation_time += delta
	sprite.frame = int(_animation_time * animation_fps) % frame_count
	_cooldown -= delta
	_update_bleeding(delta)
	if is_dead:
		return

	if magic == null or magic.is_dead:
		$Movement.movement_speed = 0.0
		return
	if turns:
		sprite.flip_h = (magic.global_position.x < global_position.x) != drawn_facing_left
	_slow_timer -= delta
	if _being_pushed():
		global_position += _knockback * delta
		_knockback *= exp(-KNOCKBACK_FADE * delta)
		if _staggered:
			$Movement.movement_speed = 0.0
			return
	var touching := hurtbox.overlaps_body(magic)
	var throwing := _can_throw()
	# Stop on contact so enemies crowd around Magic instead of covering her.
	$Movement.movement_speed = 0.0 if touching or throwing else walking_speed()
	if touching and _cooldown <= 0:
		_cooldown = damage_interval
		_touch()
	if throwing:
		_throw_timer -= delta
		if _throw_timer <= 0:
			_throw_timer = throw_interval
			_throw()


func _touch() -> void:
	magic.take_damage(damage * damage_scale)


func _can_throw() -> bool:
	if projectile_scene == null:
		return false
	if global_position.distance_to(magic.global_position) > throw_range:
		return false
	# Never attack from off screen, where the player can't see it coming.
	return get_viewport_rect().has_point(get_global_transform_with_canvas().origin)


func _throw() -> void:
	var projectile := projectile_scene.instantiate() as EnemyProjectile
	projectile.position = global_position
	projectile.rotation = global_position.direction_to(magic.global_position).angle()
	projectile.damage *= damage_scale
	get_tree().current_scene.add_child(projectile)


func knock_back(push: Vector2) -> void:
	_knockback = push * knockback_taken
	_staggered = true


## A tiny knock_back(). Waits for the last push to be over, so fast weapons
## can't hold an enemy in place.
func nudge(push: Vector2) -> void:
	if not _being_pushed():
		_knockback = push * knockback_taken
		_staggered = false


func _being_pushed() -> bool:
	return _knockback.length() > KNOCKBACK_OVER


func slow_down(amount: float, seconds: float) -> void:
	_slowed_by = amount * knockback_taken
	_slow_timer = seconds


func walking_speed() -> float:
	var speed := movement_speed * (speed_scale if gets_faster else 1.0)
	return speed * (1.0 - _slowed_by) if _slow_timer > 0 else speed


func current_health() -> float:
	return $healthbar.current_health


## Hurts again every BLEED_INTERVAL. Getting cut again starts it over instead
## of adding a second one.
func bleed(amount: float, times: int, weapon := "") -> void:
	_bleed_weapon = weapon
	if _bleeds_left == 0:
		_bleed_timer = BLEED_INTERVAL
	_bleed_damage = maxf(amount, _bleed_damage if _bleeds_left > 0 else 0.0)
	_bleeds_left = maxi(times, _bleeds_left)


func _update_bleeding(delta: float) -> void:
	if _bleeds_left == 0:
		return
	_bleed_timer -= delta
	if _bleed_timer <= 0:
		_bleed_timer += BLEED_INTERVAL
		_bleeds_left -= 1
		take_damage(_bleed_damage, _bleed_weapon)


func take_damage(amount: float, weapon := "") -> void:
	if is_dead:
		return
	if magic and weapon:
		magic.stats.add(magic.stats.damage, weapon, minf(amount, current_health()))
	flash.play()
	DamageNumber.spawn(get_tree().current_scene, global_position + Vector2(0, -number_height), amount)
	is_dead = $healthbar.take_damage(amount)
	if is_dead:
		_die()


func _die() -> void:
	remove_from_group("enemy")
	defeated.emit()
	if has_node("Movement"): # cars drive themselves
		$Movement.set_physics_process(false)
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	# Let the red flash of the killing blow show before the poof.
	await get_tree().create_timer(HitFlash.DURATION, false).timeout
	var poof := POOF.instantiate()
	poof.position = global_position
	get_tree().current_scene.add_child(poof)
	queue_free()
