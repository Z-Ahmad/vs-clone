class_name Katana
extends MagicAttack
## Sweeps in front of the cat from top to bottom, hits everything it passes
## and leaves it bleeding.

const TOTAL_FRAMES = 12
## Degrees above and below straight ahead.
const SWEEP = 80.0

## Damage of each bleed, twice a second, and how many there are.
@export var bleed_damage := 5.0
@export var bleed_ticks := 4

var _forward: float
var _mirrored: float


func _ready() -> void:
	super()
	_forward = rotation
	_mirrored = signf(scale.y)
	_turn()


func _physics_process(_delta: float) -> void:
	frame += 1
	if frame > TOTAL_FRAMES:
		queue_free()
		return
	_turn()


func _turn() -> void:
	var angle := lerpf(-SWEEP, SWEEP, frame / float(TOTAL_FRAMES))
	rotation = _forward + deg_to_rad(angle) * _mirrored


func _on_body_entered(body: Node2D) -> void:
	super(body)
	if body.has_method("bleed"):
		body.bleed(bleed_damage, bleed_ticks)


func scale_damage(multiplier: float) -> void:
	super(multiplier)
	bleed_damage *= multiplier
