class_name Laser
extends MagicAttack
## A beam from the pointer in the cat's hand to past the edge of the screen. It starts and ends as a
## harmless thin line. In between it burns every enemy in it, over and over.

## The sheet has four pictures of a short piece of beam, thin to bright, each
## stretched along the whole beam. The beam grows through them, then shrinks
## back to thin. STEP_FRAMES is how many frames each step stays.
const SHEET = preload("res://Sprites/magic/laser.png")
const PICTURES: Array[int] = [0, 1, 2, 3, 2, 1, 0]
const STEP_FRAMES: Array[int] = [4, 2, 3, 27, 2, 2, 3]
const BRIGHTEST = 3
const PICTURE_SIZE = 32.0
## Where the piece of beam is within each picture.
const PIECE = Rect2(8, 13, 16, 5)
## Frames between burns, counted for each enemy from when the beam first
## touches it. "damage" is what each burn does.
const BURN_EVERY = 12
## The sound loops for as long as the beam lasts, and gets this much quieter
## each frame while the beam shrinks away.
const FADE_PER_FRAME = 3.0
## Each burn slows the enemy for a bit longer than the wait for the next burn.
const SLOW_SECONDS = 0.3

## How much slower enemies walk while they burn. 0.3 is 30%.
@export var slow := 0.3

## The beam shows from the tip of the pointer, this far from the hand. It
## already burns from the hand on, so enemies right at the cat aren't missed.
const TIP = 9.0

## Extra frames at its brightest, from upgrades.
var longer := 0
var _length := 0.0
var _step := 0
var _burning := 0
## The frame each enemy can be burned again.
var _next_burn := {}


func _ready() -> void:
	var zoom := get_viewport().get_camera_2d().zoom.x if get_viewport().get_camera_2d() else 1.0
	_length = get_viewport_rect().size.length() / zoom / 2.0 + 20.0
	var shape := RectangleShape2D.new()
	shape.size = Vector2(_length, PIECE.size.y)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position.x = _length / 2.0
	$CollisionShape2D.disabled = true


func _physics_process(_delta: float) -> void:
	frame += 1
	if _step > BRIGHTEST:
		$Sound.volume_db -= FADE_PER_FRAME
	if frame >= STEP_FRAMES[_step] + (longer if _step == BRIGHTEST else 0):
		frame = 0
		_step += 1
		if _step == PICTURES.size():
			queue_free()
			return
		$CollisionShape2D.set_deferred("disabled", PICTURES[_step] == 0)
		queue_redraw()
	if PICTURES[_step] == 0:
		return
	for body in get_overlapping_bodies():
		if _burning >= _next_burn.get(body.get_instance_id(), 0):
			_next_burn[body.get_instance_id()] = _burning + BURN_EVERY
			_on_body_entered(body)
			if body is NightTerror:
				body.slow_down(slow, SLOW_SECONDS)
	_burning += 1


## How many times it burns an enemy that stays in the beam.
func burns() -> int:
	var frames := longer
	for i in PICTURES.size():
		if PICTURES[i] != 0:
			frames += STEP_FRAMES[i]
	return ceili(frames / float(BURN_EVERY))


func damage_text() -> String:
	return short_number(damage * burns())


func _draw() -> void:
	var piece := Rect2(PIECE.position + Vector2(PICTURES[_step] * PICTURE_SIZE, 0), PIECE.size)
	draw_texture_rect_region(SHEET, Rect2(TIP, -PIECE.size.y / 2.0, _length - TIP, PIECE.size.y), piece)
