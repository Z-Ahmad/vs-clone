class_name Hearts
extends Control
## The cat's health as a row of hearts that each hold an equal share of it.
## A heart loses its colour and cracks as its share drains, breaks when that is
## gone, and grows back when the cat heals.

const BREAK = preload("res://Sprites/magic/heart_death.png")
const GROW = preload("res://Sprites/magic/heart_spawn.png")
const FRAME_SIZE = Vector2(32, 32)
const COLUMNS = 8
## Frame of the break sheet with the most cracks before the heart falls apart.
const MOST_CRACKED = 6
const BREAK_FRAMES = 16
const GROW_FRAMES = 14
## Pixels up, for each step of the idle bob.
const BOB = [0, 1, 2, 3, 2, 1, 0, 0]
## Empty space around the heart inside its frame.
const MARGIN = Vector2(4, 2)

@export var hearts := 9
@export var spacing := 27.0
@export var idle_fps := 8.0
@export var change_fps := 16.0
@export var empty_color := Color(1, 0, 0, 0.35)
## How much colour a heart has left just before it breaks.
@export var lowest_color := 0.35

var _time := 0.0
var _share := 1.0
## Health left in each heart.
var _left: Array[float] = []
## Frame of the break sheet each heart shows now. Moves towards its target.
var _crack: Array[float] = []
## Frame of the grow sheet, past its end once a heart has grown.
var _grow: Array[float] = []


## Fills the row without any animation.
func setup(current: float, maximum: float) -> void:
	_share = maximum / hearts
	for list in [_left, _crack, _grow]:
		list.resize(hearts)
	change(current)
	_grow.fill(INF)
	for i in hearts:
		_crack[i] = _target(i)


func change(current: float) -> void:
	for i in hearts:
		var left := clampf(current - i * _share, 0.0, _share)
		if left > 0.0 and _left[i] <= 0.0:
			_grow[i] = 0.0
			_crack[i] = 0.0
		elif left <= 0.0:
			_grow[i] = INF
		_left[i] = left


func _target(i: int) -> float:
	if _left[i] <= 0.0:
		return BREAK_FRAMES
	return ceilf((1.0 - _left[i] / _share) * MOST_CRACKED - 0.001)


func _process(delta: float) -> void:
	_time += delta
	for i in hearts:
		_grow[i] += delta * change_fps
		if _grow[i] >= GROW_FRAMES:
			_crack[i] = move_toward(_crack[i], _target(i), delta * change_fps)
	queue_redraw()


func _draw() -> void:
	for i in hearts:
		var at := Vector2(i * spacing, 0) - MARGIN
		if _left[i] <= 0.0:
			_draw_frame(BREAK, 0, at, empty_color)
		if _grow[i] < GROW_FRAMES and _left[i] > 0.0:
			_draw_frame(GROW, int(_grow[i]), at)
		elif _crack[i] < BREAK_FRAMES:
			if _left[i] > 0.0:
				# Each heart bobs a little after the one before it.
				at.y -= BOB[posmod(int(_time * idle_fps) - i, BOB.size())]
			var worn := minf(_crack[i] / MOST_CRACKED, 1.0)
			_draw_frame(BREAK, int(_crack[i]), at, Color(lerpf(1.0, lowest_color, worn), 1, 1))


func _draw_frame(sheet: Texture2D, frame: int, at: Vector2, color := Color.WHITE) -> void:
	var cell := Vector2(frame % COLUMNS, frame / COLUMNS)
	draw_texture_rect_region(sheet, Rect2(at, FRAME_SIZE), Rect2(cell * FRAME_SIZE, FRAME_SIZE), color)
