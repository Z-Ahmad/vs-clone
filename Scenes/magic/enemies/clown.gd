class_name Clown
extends NightTerror
## Plods along until it gets close to Magic, then turns angry and charges,
## pushing other enemies out of its way. Once angry it stays angry.

const ANGRY = preload("res://Sprites/magic/clown_angry.png")
const ANGRY_FRAMES = 5

## Gets angry once this close.
@export var charge_range := 130.0
@export var charge_speed := 170.0
@export var charge_fps := 11.0

var angry := false


func _physics_process(delta: float) -> void:
	if not angry and not is_dead and global_position.distance_to(magic.global_position) < charge_range:
		_get_angry()
	super(delta)


func _get_angry() -> void:
	angry = true
	movement_speed = charge_speed
	gets_faster = false
	collision_mask = 0 # not stopped by other enemies, but they still make room
	animation_fps = charge_fps
	frame_count = ANGRY_FRAMES
	sprite.texture = ANGRY
	sprite.hframes = ANGRY_FRAMES
