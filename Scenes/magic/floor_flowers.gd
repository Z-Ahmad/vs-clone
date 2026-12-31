extends Node2D
## Swaying flowers on the floor, for levels that have them. Only the ones
## around the camera are drawn, and the same spot always has the same flower.

const FRAMES = 4
const FRAME_SIZE = Vector2(64, 64)
## The middle of the flower in each picture, since the sheet has empty edges.
const MIDDLE = Vector2(26, 35)

## One in this many ground tiles has a flower.
@export var rarity := 18
## Flowers are up to this far from the middle of their tile.
@export var spread := 3
@export var animation_fps := 4.0
## Each picture shows for this many frames in a row, for a slower sway.
@export var repeat := 2
@export var size := 0.8

var sheet: Texture2D
var _age := 0.0
var _step := 0

@onready var _floor: Node2D = get_parent()


func _process(delta: float) -> void:
	if sheet == null:
		return
	_age += delta
	if int(_age * animation_fps / repeat) != _step:
		_step = int(_age * animation_fps / repeat)
		queue_redraw()


func _draw() -> void:
	if sheet == null:
		return
	var cells: Rect2i = _floor.cells_on_screen()
	for y in range(cells.position.y, cells.end.y):
		for x in range(cells.position.x, cells.end.x):
			var cell := Vector2i(x, y)
			var pick: int = rand_from_seed(hash([cell, "flower"]))[0]
			if pick % rarity != 0 or _floor.is_patch(cell):
				continue
			@warning_ignore("integer_division")
			var more := pick / rarity
			var nudge := Vector2(more % (2 * spread + 1), more / 16 % (2 * spread + 1)) - Vector2.ONE * spread
			var at: Vector2 = Vector2(cell) * _floor.TILE + Vector2.ONE * _floor.TILE / 2.0 + nudge - MIDDLE * size
			# Each starts on a different picture, so they don't sway in step.
			var frame := (_step + more / 256) % FRAMES
			draw_texture_rect_region(sheet, Rect2(at, FRAME_SIZE * size), Rect2(Vector2(frame * FRAME_SIZE.x, 0), FRAME_SIZE))
