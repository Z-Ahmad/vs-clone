extends Node2D
## Main scene: spawns night terrors around Magic, tracks kills and unlocks attacks.

const CAT_TREAT = preload("res://Scenes/magic/pickups/cat_treat.tscn")
const TOOTH = preload("res://Scenes/magic/enemies/tooth.tscn")
## Tougher enemies join over time. "from" is seconds into the night, "chance"
## is how often a spawn is this enemy, and "limit" is how many can be alive.
const SPECIALS = [
	{"scene": preload("res://Scenes/magic/enemies/data_center.tscn"), "from": 90.0, "chance": 0.08, "limit": 2},
	{"scene": preload("res://Scenes/magic/enemies/grim_reaper.tscn"), "from": 40.0, "chance": 0.15, "limit": 4},
]
const FLOOR_TILE = 64.0

## Kills needed for each extra attack. Scratch is available from the start.
const UNLOCKS = {5: "tail_whip", 15: "hairball"}
## Stops a finger that was steering from restarting the game by accident.
const RESTART_DELAY = 0.6
const ATTACK_NAMES = {"tail_whip": "Tail Whip", "hairball": "Hairball"}

## Enemies appear at least this far away, and always just off screen.
@export var spawn_radius := 200.0
@export var slowest_spawn := 1.8
@export var fastest_spawn := 0.45
## Seconds until spawning reaches its fastest rate.
@export var ramp_time := 150.0
@export var max_enemies := 60

@onready var magic = $Entities/Magic
@onready var camera: Camera2D = $Camera2D
@onready var icons := {"tail_whip": $HUD/Safe/Attacks/TailWhip, "hairball": $HUD/Safe/Attacks/Hairball}

var kills := 0
var elapsed := 0.0
var _spawn_timer := 0.5
var _can_restart := false


func _ready() -> void:
	magic.health_changed.connect(_on_health_changed)
	magic.died.connect(_on_magic_died)
	for icon in icons.values():
		icon.modulate.a = 0.2
	_update_kills()
	get_viewport().size_changed.connect(_fit_safe_area)
	_fit_safe_area()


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
	# The floor follows the camera in whole tiles, so it looks endless.
	$Floor.position = (camera.global_position / FLOOR_TILE).floor() * FLOOR_TILE
	if magic.is_dead:
		return
	elapsed += delta
	$HUD/Safe/Time.text = "%d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	_spawn_timer -= delta
	if _spawn_timer <= 0:
		_spawn_timer = lerpf(slowest_spawn, fastest_spawn, minf(elapsed / ramp_time, 1.0))
		_spawn_enemy()


func _unhandled_input(event: InputEvent) -> void:
	var tapped: bool = event is InputEventScreenTouch and event.pressed
	if _can_restart and (tapped or event.is_action_pressed("ui_accept")):
		get_tree().reload_current_scene()


func _spawn_enemy() -> void:
	if get_tree().get_nodes_in_group("enemy").size() >= max_enemies:
		return
	var enemy := _pick_enemy().instantiate()
	var half_screen := get_viewport_rect().size / camera.zoom / 2.0
	var distance := maxf(spawn_radius, half_screen.length() + 20.0)
	enemy.position = magic.position + Vector2.from_angle(randf() * TAU) * distance
	enemy.defeated.connect(_on_enemy_defeated.bind(enemy))
	$Entities.add_child(enemy)


func _pick_enemy() -> PackedScene:
	for special in SPECIALS:
		if elapsed < special.from or randf() > special.chance:
			continue
		var alive := get_tree().get_nodes_in_group("enemy").filter(
			func(enemy): return enemy.scene_file_path == special.scene.resource_path)
		if alive.size() < special.limit:
			return special.scene
	return TOOTH


func _drop_treat(at: Vector2) -> void:
	var treat := CAT_TREAT.instantiate()
	treat.position = at
	# Deferred because enemies die in the middle of a collision check.
	$Pickups.add_child.call_deferred(treat)


func _on_enemy_defeated(enemy: Node2D) -> void:
	if randf() < enemy.treat_chance:
		_drop_treat(enemy.global_position)
	kills += 1
	if UNLOCKS.has(kills):
		var attack: String = UNLOCKS[kills]
		magic.unlock(attack)
		icons[attack].modulate.a = 1.0
		_announce("%s unlocked!" % ATTACK_NAMES[attack])
	_update_kills()


func _update_kills() -> void:
	$HUD/Safe/Kills.text = "Terrors: %d" % kills
	$HUD/Safe/Next.text = ""
	for needed in UNLOCKS:
		if kills < needed:
			$HUD/Safe/Next.text = "%s at %d" % [ATTACK_NAMES[UNLOCKS[needed]], needed]
			break


func _announce(text: String) -> void:
	$HUD/Safe/Message.text = text
	$HUD/Safe/Message.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(1.5)
	tween.tween_property($HUD/Safe/Message, "modulate:a", 0.0, 0.5)


func _on_health_changed(current: float, maximum: float) -> void:
	$HUD/Safe/Health.max_value = maximum
	$HUD/Safe/Health.value = current
	$HUD/Safe/Health/Label.text = "%d / %d" % [current, maximum]


func _on_magic_died() -> void:
	var prompt := "Tap" if DisplayServer.is_touchscreen_available() else "Press Space or Enter"
	$HUD/GameOver/Label.text = "The night terrors won...\n\nYou lasted %s and beat %d terrors\n\n%s to try again" % [$HUD/Safe/Time.text, kills, prompt]
	$HUD/GameOver.show()
	await get_tree().create_timer(RESTART_DELAY).timeout
	_can_restart = true
