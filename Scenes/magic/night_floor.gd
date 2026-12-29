extends Node2D
## Endless floor made of 32x32 tiles. Only the tiles around the camera are
## drawn, and the same spot always gets the same tile.

const TILE = 32.0
## Extra tiles beyond each edge of the screen.
const MARGIN = 2

## Holes in the ground that show the night sky. Higher means fewer.
@export_range(-1.0, 1.0) var sky_threshold := 0.42
## Lower makes the holes bigger and farther apart.
@export var sky_frequency := 0.09

@export var camera: Camera2D

var _ground: Array = []
var _sky: Array = []
var _noise := FastNoiseLite.new()
var _drawn := Rect2i()


func _ready() -> void:
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	_noise.frequency = sky_frequency
	show_level(Levels.current)


func show_level(id: String) -> void:
	_ground = Levels.ALL[id].ground
	_sky = Levels.ALL[id].sky
	queue_redraw()


func _process(_delta: float) -> void:
	if _cells_on_screen() != _drawn:
		queue_redraw()


func _cells_on_screen() -> Rect2i:
	var half := get_viewport_rect().size / camera.zoom / 2.0
	var from := Vector2i(((camera.global_position - half) / TILE).floor()) - Vector2i.ONE * MARGIN
	var to := Vector2i(((camera.global_position + half) / TILE).ceil()) + Vector2i.ONE * MARGIN
	return Rect2i(from, to - from)


func _draw() -> void:
	_drawn = _cells_on_screen()
	for y in range(_drawn.position.y, _drawn.end.y):
		for x in range(_drawn.position.x, _drawn.end.x):
			var cell := Vector2i(x, y)
			draw_texture(_tile_at(cell), Vector2(cell) * TILE)


func _tile_at(cell: Vector2i) -> Texture2D:
	var hole: bool = _sky and _noise.get_noise_2dv(cell) > sky_threshold
	var tiles := _sky if hole else _ground
	# The hash alone repeats in visible diagonals, so it only seeds the pick.
	return tiles[rand_from_seed(hash(cell))[0] % tiles.size()]
