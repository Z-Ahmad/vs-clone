extends Node2D
## Main scene: spawns night terrors around Magic, tracks kills and
## XP, and runs the level-up and pause menus.

const CAT_TREAT = preload("res://Scenes/magic/pickups/cat_treat.tscn")
const GOLDEN_TREAT = preload("res://Scenes/magic/pickups/golden_treat.tscn")
const CATS_EYE = preload("res://Scenes/magic/pickups/cats_eye.tscn")
const BLUE_CATS_EYE = preload("res://Scenes/magic/pickups/blue_cats_eye.tscn")
## A blue gem is worth this many of the enemy's normal gems.
const BLUE_GEM_WORTH = 4
const GOLD_CATS_EYE = preload("res://Scenes/magic/pickups/gold_cats_eye.tscn")
const GOLD_GEM_WORTH = 12
## Gold gems drop this often compared to blue ones.
const GOLD_GEM_SHARE = 0.5
const TOOTH = preload("res://Scenes/magic/enemies/tooth.tscn")
const SPIDER = preload("res://Scenes/magic/enemies/spider.tscn")
const CLOCK = preload("res://Scenes/magic/enemies/clock.tscn")
## Tougher enemies join over time. "from" is seconds into the night, "chance"
## is how often a spawn is this enemy, and "limit" is how many can be alive.
const SPECIALS = [
	{"scene": preload("res://Scenes/magic/enemies/clown.tscn"), "from": 120.0, "chance": 0.03, "limit": 2},
	{"scene": preload("res://Scenes/magic/enemies/data_center.tscn"), "from": 90.0, "chance": 0.08, "limit": 2},
	{"scene": preload("res://Scenes/magic/enemies/grim_reaper.tscn"), "from": 40.0, "chance": 0.15, "limit": 4},
]
const CAR = preload("res://Scenes/magic/enemies/car.tscn")
## How far above and below Magic a swarm of cars spreads, how far apart the
## cars follow each other, and the room each one needs.
const SWARM_SPREAD = 60.0
const SWARM_GAP = 26.0
const CAR_ROOM = Vector2(52, 26)

## How far off screen the middle of an enemy must be for all of it to be hidden.
const HIDDEN = 64.0

const CHOICES = 3
const NAP_HEAL = 33.0

## Enemies appear at least this far away, and always just off screen.
@export var spawn_radius := 200.0
@export var slowest_spawn := 1.8
@export var fastest_spawn := 0.45
## Seconds until spawning reaches its fastest rate.
@export var ramp_time := 150.0
@export var max_enemies := 150
## Spiders take the place of this many of the teeth, from 0 to 1, starting this
## many seconds into the night.
@export var spider_share := 0.42
@export var spider_from := 20.0
## After that, spawning keeps speeding up by this much every minute.
@export var spawn_growth := 0.2
## New enemies also get this much more health every minute, on top of the last
## minute's, once the first health_growth_from seconds are over.
@export var health_growth := 0.1
@export var health_growth_from := 60.0
## Enemies also get faster by this much of their normal speed every minute, up
## to max_speed_scale times as fast.
@export var speed_growth := 0.1
@export var max_speed_scale := 2.5
## New enemies hurt this much more for each minute of the night, up to
## max_damage_scale times as much.
@export var damage_growth := 0.1
@export var max_damage_scale := 2.0
## Chance that an enemy drops a blue gem instead of a normal one, how much
## each minute of the night adds, and the most it can be.
@export var blue_gem_chance := 0.01
@export var blue_gem_growth := 0.005
@export var max_blue_gem_chance := 0.1
## Enemies left this far beyond where new ones appear are moved to the other
## side of the screen, so they can't be outrun for good.
@export var straggler_margin := 40.0
## One clock at a time, starting this many seconds into the night, and the next
## one this long after the last is gone.
@export var clock_from := 180.0
@export var clock_interval := 30.0
## Swarms of cars speed across the screen from one side, starting this many
## seconds into the night and then this often.
@export var swarm_from := 60.0
@export var swarm_interval := 35.0
## Cars in the first swarm, how many more each minute adds, and the most.
@export var swarm_size := 8
@export var swarm_growth := 1.0
@export var max_swarm_size := 18
## XP needed for the first level-up, and how much more each one after needs.
@export var first_level_xp := 3
@export var xp_growth := 2

@onready var magic = $Entities/Magic
@onready var camera: Camera2D = $Camera2D
@onready var icons := {"tail_whip": $HUD/Safe/Attacks/TailWhip, "hairball": $HUD/Safe/Attacks/Hairball,
	"scratch": $HUD/Safe/Attacks/Scratch, "bananarang": $HUD/Safe/Attacks/Bananarang,
	"katana": $HUD/Safe/Attacks/Katana, "laser": $HUD/Safe/Attacks/Laser,
	"fish_breath": $HUD/Safe/Attacks/FishBreath}

var kills := 0
var level := 1
var xp := 0
var elapsed := 0.0
var _spawn_timer := 0.5
var _swarm_timer := 0.0
var _clock_timer := 0.0
var _clock: Clock
var _dials := {}


func _ready() -> void:
	Settings.load_saved()
	_swarm_timer = swarm_from
	_clock_timer = clock_from
	$HUD/Safe/Hearts.setup(magic.healthbar.current_health, magic.healthbar.max_health)
	magic.health_changed.connect(_on_health_changed)
	magic.died.connect(_on_magic_died)
	_show_owned_weapons()
	_update_kills()
	_update_xp()
	$HUD/LevelUp.chosen.connect(_on_upgrade_chosen)
	$HUD/PauseMenu.resumed.connect(_resume)
	$HUD/PauseMenu.restarted.connect(_restart)
	$HUD/GameOver.restarted.connect(_restart)
	$HUD/Safe/Pause.pressed.connect(_open_pause_menu)
	get_viewport().size_changed.connect(_fit_safe_area)
	_fit_safe_area()
	_add_cooldown_dials()
	_choose_cat_and_level()


## Every run starts by choosing a cat, then a level.
func _choose_cat_and_level() -> void:
	_pause()
	$HUD/CatSelect.open()
	Cats.current = await $HUD/CatSelect.chosen
	magic.become(Cats.current)
	_show_owned_weapons()
	$HUD/LevelSelect.open()
	Levels.current = await $HUD/LevelSelect.chosen
	$Floor.show_level(Levels.current)
	_play_music(Levels.current)
	get_tree().paused = false


## The menus play Dreamland's song, so there it just keeps going.
func _play_music(id: String) -> void:
	if $Music.stream == Levels.ALL[id].music:
		return
	$Music.stream = Levels.ALL[id].music
	$Music.volume_db = Levels.ALL[id].volume
	$Music.play()


## In the order they were picked up.
func _show_owned_weapons() -> void:
	icons.tail_whip.texture = Cats.ALL[magic.cat].tail
	for id: String in icons:
		icons[id].visible = magic.level(id) > 0
	var place := 0
	for id: String in magic.levels:
		if icons.has(id) and icons[id].visible:
			$HUD/Safe/Attacks.move_child(icons[id], place)
			place += 1


func _add_cooldown_dials() -> void:
	for id: String in icons:
		_dials[id] = CooldownDial.new()
		icons[id].add_child(_dials[id])
		icons[id].hide()


func _update_cooldown_dials() -> void:
	for id: String in _dials:
		_dials[id].left = magic.cooldown_left(id)


## Keeps the HUD clear of the notch and rounded corners on phones.
func _fit_safe_area() -> void:
	if not OS.has_feature("mobile"):
		return
	var window := Vector2(DisplayServer.window_get_size())
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var to_ui := get_viewport_rect().size / window
	$HUD/Safe.offset_left = safe.position.x * to_ui.x
	$HUD/Safe.offset_top = safe.position.y * to_ui.y
	$HUD/Safe.offset_right = minf(0.0, (safe.end.x - window.x) * to_ui.x)


func _process(delta: float) -> void:
	if magic.is_dead:
		return
	elapsed += delta
	magic.stats.time = elapsed
	_update_cooldown_dials()
	$HUD/Safe/Time.text = "%d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	_move_stragglers()
	_spawn_timer -= delta
	if _spawn_timer <= 0:
		_spawn_timer = spawn_interval()
		_spawn_enemy()
	_swarm_timer -= delta
	if _swarm_timer <= 0:
		_swarm_timer = swarm_interval
		_spawn_swarm()
	if not is_instance_valid(_clock):
		_clock_timer -= delta
		if _clock_timer <= 0:
			_clock_timer = clock_interval
			_clock = CLOCK.instantiate()
			_add_enemy(_clock, _spawn_spot())


func _notification(what: int) -> void:
	# Leaving the app mid-game shouldn't cost a life.
	if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready():
		_open_pause_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_open_pause_menu()


## Seconds between spawns at this point in the night.
func spawn_interval() -> float:
	var interval := lerpf(slowest_spawn, fastest_spawn, minf(elapsed / ramp_time, 1.0))
	return interval / (1.0 + spawn_growth * maxf(elapsed - ramp_time, 0.0) / 60.0)


## How much tougher new enemies are than their normal health.
func enemy_health_scale() -> float:
	return pow(1.0 + health_growth, maxf(elapsed - health_growth_from, 0.0) / 60.0)


func enemy_speed_scale() -> float:
	return minf(1.0 + speed_growth * elapsed / 60.0, max_speed_scale)


func enemy_damage_scale() -> float:
	return minf(1.0 + damage_growth * elapsed / 60.0, max_damage_scale)


func current_blue_gem_chance() -> float:
	return minf(blue_gem_chance + blue_gem_growth * elapsed / 60.0, max_blue_gem_chance)


func _half_screen() -> Vector2:
	return get_viewport_rect().size / camera.zoom / 2.0


## New enemies appear this far from Magic, always just off screen.
func _spawn_distance() -> float:
	return maxf(spawn_radius, _half_screen().length() + HIDDEN)


func _spawn_spot() -> Vector2:
	return magic.position + Vector2.from_angle(randf() * TAU) * _spawn_distance()


## Moves enemies that Magic has left behind to just off screen ahead of her.
func _move_stragglers() -> void:
	var edge := _half_screen() + Vector2(HIDDEN, HIDDEN)
	for enemy: Node2D in get_tree().get_nodes_in_group("enemy"):
		if enemy is Car:
			continue
		var to_magic: Vector2 = magic.global_position - enemy.global_position
		if to_magic.length() < _spawn_distance() + straggler_margin:
			continue
		var direction := to_magic.normalized().rotated(randf_range(-0.6, 0.6))
		var reach := minf(edge.x / maxf(absf(direction.x), 0.001), edge.y / maxf(absf(direction.y), 0.001))
		enemy.global_position = magic.global_position + direction * reach
		enemy.reset_physics_interpolation() # jump there instead of sliding across
		enemy.speed_scale = enemy_speed_scale()


func _spawn_enemy() -> void:
	if get_tree().get_nodes_in_group("enemy").size() >= max_enemies:
		return
	var enemy: NightTerror = _pick_enemy().instantiate()
	enemy.speed_scale = enemy_speed_scale()
	_add_enemy(enemy, _spawn_spot())


func _add_enemy(enemy: NightTerror, at: Vector2) -> void:
	enemy.position = at
	enemy.get_node("healthbar").max_health *= enemy_health_scale()
	enemy.damage_scale = enemy_damage_scale()
	enemy.defeated.connect(_on_enemy_defeated.bind(enemy))
	$Entities.add_child(enemy)


## Cars that start just off one side and drive straight to the other, through
## where Magic is now.
func _spawn_swarm() -> void:
	var direction: float = [-1.0, 1.0].pick_random()
	var start := _half_screen().x + CAR_ROOM.x
	var count := mini(swarm_size + int(swarm_growth * (elapsed - swarm_from) / 60.0), max_swarm_size)
	var spots: Array[Vector2] = []
	for i in count:
		var spot := Vector2(-direction * (start + i * SWARM_GAP), 0)
		for attempt in 20: # look for a height that doesn't overlap another car
			spot.y = randf_range(-SWARM_SPREAD, SWARM_SPREAD)
			if not spots.any(func(other): return absf(other.x - spot.x) < CAR_ROOM.x and absf(other.y - spot.y) < CAR_ROOM.y):
				break
		spots.append(spot)
		var car: Car = CAR.instantiate()
		car.direction = direction
		car.leave_distance = start
		_add_enemy(car, magic.position + spot)


func _pick_enemy() -> PackedScene:
	for special in SPECIALS:
		if elapsed < special.from or randf() > special.chance:
			continue
		var alive := get_tree().get_nodes_in_group("enemy").filter(
			func(enemy): return enemy.scene_file_path == special.scene.resource_path)
		if alive.size() < special.limit:
			return special.scene
	return SPIDER if elapsed >= spider_from and randf() < spider_share else TOOTH


func _pause() -> void:
	$HUD/Joystick.release()
	get_tree().paused = true


func _resume() -> void:
	$HUD/PauseMenu.hide()
	get_tree().paused = false


func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _open_pause_menu() -> void:
	if magic.is_dead or get_tree().paused:
		return
	_pause()
	$HUD/PauseMenu.open(magic)


func _drop_treat(scene: PackedScene, at: Vector2) -> void:
	var treat := scene.instantiate()
	treat.position = at
	# Deferred because enemies die in the middle of a collision check.
	$Pickups.add_child.call_deferred(treat)


func _drop_gem(scene: PackedScene, at: Vector2, value: int) -> void:
	var gem := scene.instantiate()
	gem.position = at
	gem.value = value
	gem.collected.connect(_on_gem_collected)
	$Pickups.add_child.call_deferred(gem)


func _on_enemy_defeated(enemy: Node2D) -> void:
	var at := enemy.global_position
	var blue_chance := current_blue_gem_chance()
	var gold_chance := blue_chance * GOLD_GEM_SHARE
	var roll := randf()
	if roll < gold_chance:
		_drop_gem(GOLD_CATS_EYE, at, enemy.gem_value * GOLD_GEM_WORTH)
	elif roll < gold_chance + blue_chance:
		_drop_gem(BLUE_CATS_EYE, at, enemy.gem_value * BLUE_GEM_WORTH)
	elif kills == 0 or randf() < enemy.gem_chance: # the first one always drops a gem
		_drop_gem(CATS_EYE, at, enemy.gem_value)
	var beside := at + Vector2(14, 0) # beside the gem, if there is one
	if randf() < enemy.golden_treat_chance:
		_drop_treat(GOLDEN_TREAT, beside)
	elif randf() < enemy.treat_chance:
		_drop_treat(CAT_TREAT, beside)
	kills += 1
	magic.stats.add(magic.stats.kills, enemy.scene_file_path.get_file().get_basename())
	_update_kills()


func _update_kills() -> void:
	$HUD/Safe/Kills.text = "Nightmares: %d" % kills


func xp_needed() -> int:
	return first_level_xp + xp_growth * (level - 1)


func _on_gem_collected(value: int) -> void:
	$GemSound.play()
	xp += value
	_try_level_up()


func _try_level_up() -> void:
	_update_xp()
	if xp < xp_needed() or magic.is_dead or get_tree().paused:
		return
	xp -= xp_needed()
	level += 1
	magic.run_level = level
	$LevelUpSound.play()
	_update_xp()
	_pause()
	$HUD/LevelUp.offer(level, Upgrades.pick(magic.levels, CHOICES), magic.levels)


func _on_upgrade_chosen(id: String) -> void:
	if Upgrades.ALL.has(id):
		magic.take_upgrade(id)
		_show_owned_weapons()
	else:
		magic.heal(NAP_HEAL)
	get_tree().paused = false
	_try_level_up() # a big gem can be worth more than one level


func _update_xp() -> void:
	$HUD/XP.max_value = xp_needed()
	$HUD/XP.value = xp
	$HUD/Safe/Level.text = "Level %d" % level


func _on_health_changed(current: float, _maximum: float) -> void:
	$HUD/Safe/Hearts.change(current)


func _on_magic_died() -> void:
	$HUD/Joystick.release()
	$HUD/Joystick.set_process_input(false)
	$HUD/Safe.hide()
	$HUD/XP.hide()
	$HUD/GameOver.open(magic.stats, magic.cat, Levels.current, level)
