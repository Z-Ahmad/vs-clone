class_name Hearts
extends Control
## Magic's health as a row of hearts, one per point. Hearts break from the
## right when she is hurt and grow back when she heals.

const IDLE = preload("res://Sprites/magic/heart.png")
const BREAK = preload("res://Sprites/magic/heart_death.png")
const GROW = preload("res://Sprites/magic/heart_spawn.png")
const FRAME_SIZE = Vector2(32, 32)
const COLUMNS = 8
const IDLE_FRAMES = 8
const BREAK_FRAMES = 10
const GROW_FRAMES = 12
## Empty space around the heart inside its frame.
const MARGIN = Vector2(4, 2)

## Distance from one heart to the next.
@export var spacing := 27.0
@export var idle_fps := 8.0
@export var change_fps := 16.0
## What a missing heart leaves behind.
@export var empty_color := Color(0, 0, 0, 0.35)

var _full := 0
var _time := 0.0
## Seconds since each heart last broke or grew back.
var _since: Array[float] = []


## Fills the row without any animation.
func setup(current: float, maximum: float) -> void:
	_full = ceili(current)
	_since.resize(ceili(maximum))
	_since.fill(INF)
	queue_redraw()


func change(current: float) -> void:
	var now := ceili(current)
	for i in range(mini(now, _full), maxi(now, _full)):
		_since[i] = 0.0
	_full = now


func _process(delta: float) -> void:
	_time += delta
	for i in _since.size():
		_since[i] += delta
	queue_redraw()


func _draw() -> void:
	for i in _since.size():
		var at := Vector2(i * spacing, 0) - MARGIN
		var frame := _since[i] * change_fps
		if i < _full:
			if frame < GROW_FRAMES:
				_draw_frame(GROW, int(frame), at)
			else:
				# Each heart bobs a little after the one before it.
				_draw_frame(IDLE, posmod(int(_time * idle_fps) - i, IDLE_FRAMES), at)
		else:
			_draw_frame(IDLE, 0, at, empty_color)
			if frame < BREAK_FRAMES:
				_draw_frame(BREAK, int(frame), at)


func _draw_frame(sheet: Texture2D, frame: int, at: Vector2, color := Color.WHITE) -> void:
	var cell := Vector2(frame % COLUMNS, frame / COLUMNS)
	draw_texture_rect_region(sheet, Rect2(at, FRAME_SIZE), Rect2(cell * FRAME_SIZE, FRAME_SIZE), color)
