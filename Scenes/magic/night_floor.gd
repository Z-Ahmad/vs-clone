extends Node2D
## Endless floor made of 32x32 tiles. Only the tiles around the camera are
## drawn, and the same spot always gets the same tile.

const TILE = 32.0
## Extra tiles beyond each edge of the screen.
const MARGIN = 2

## Patches in the ground: holes that show the night sky, or dirt. Higher means
## fewer.
@export_range(-1.0, 1.0) var patch_threshold := 0.42
## Lower makes the patches bigger and farther apart.
@export var patch_frequency := 0.09

@export var camera: Camera2D

var _ground: Array = []
var _patches: Array = []
var _noise := FastNoiseLite.new()
var _drawn := Rect2i()


func _ready() -> void:
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	_noise.frequency = patch_frequency
	show_level(Levels.current)


func show_level(id: String) -> void:
	_ground = Levels.ALL[id].ground
	_patches = Levels.ALL[id].patches
	$Flowers.sheet = Levels.ALL[id].flowers
	$Flowers.queue_redraw()
	queue_redraw()


func _process(_delta: float) -> void:
	if cells_on_screen() != _drawn:
		queue_redraw()
		$Flowers.queue_redraw()


func cells_on_screen() -> Rect2i:
	var half := get_viewport_rect().size / camera.zoom / 2.0
	var from := Vector2i(((camera.global_position - half) / TILE).floor()) - Vector2i.ONE * MARGIN
	var to := Vector2i(((camera.global_position + half) / TILE).ceil()) + Vector2i.ONE * MARGIN
	return Rect2i(from, to - from)


func _draw() -> void:
	_drawn = cells_on_screen()
	for y in range(_drawn.position.y, _drawn.end.y):
		for x in range(_drawn.position.x, _drawn.end.x):
			var cell := Vector2i(x, y)
			draw_texture(_tile_at(cell), Vector2(cell) * TILE)


func is_patch(cell: Vector2i) -> bool:
	return not _patches.is_empty() and _noise.get_noise_2dv(cell) > patch_threshold


func _tile_at(cell: Vector2i) -> Texture2D:
	var tiles := _patches if is_patch(cell) else _ground
	# The hash alone repeats in visible diagonals, so it only seeds the pick.
	return tiles[rand_from_seed(hash(cell))[0] % tiles.size()]
