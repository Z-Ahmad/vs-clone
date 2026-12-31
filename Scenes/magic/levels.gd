class_name Levels
## The levels to choose from. "patches" are tiles for the spots where the
## ground changes, and "flowers" is a sheet of swaying flowers.
## "volume" evens out how loud the songs are.

const TILE = 32

const ALL = {
	"dreamland": {
		"name": "Dreamland", "text": "Purple with starry holes",
		"music": preload("res://Audio/magic/caves.wav"), "volume": -8.0,
		"ground": [
			preload("res://Sprites/magic/floor/ground_1.png"), preload("res://Sprites/magic/floor/ground_2.png"),
			preload("res://Sprites/magic/floor/ground_3.png"), preload("res://Sprites/magic/floor/ground_4.png"),
		],
		"patches": [
			preload("res://Sprites/magic/floor/sky_1.png"), preload("res://Sprites/magic/floor/sky_2.png"),
			preload("res://Sprites/magic/floor/sky_3.png"), preload("res://Sprites/magic/floor/sky_4.png"),
		],
		"flowers": null,
	},
	"meadow": {
		"name": "Meadow", "text": "Green with sunflowers",
		"music": preload("res://Audio/magic/meadow.wav"), "volume": -3.0,
		"ground": [
			preload("res://Sprites/magic/floor/green_1.png"), preload("res://Sprites/magic/floor/green_2.png"),
			preload("res://Sprites/magic/floor/green_3.png"), preload("res://Sprites/magic/floor/green_4.png"),
		],
		"patches": [
			preload("res://Sprites/magic/floor/dirt_1.png"), preload("res://Sprites/magic/floor/dirt_2.png"),
			preload("res://Sprites/magic/floor/dirt_3.png"), preload("res://Sprites/magic/floor/dirt_4.png"),
		],
		"flowers": preload("res://Sprites/magic/floor/sunflowers.png"),
	},
}

## Static so a restart remembers it.
static var current := "dreamland"


## A small patch of the level's floor, with a patch in one corner and a flower
## in the other if it has them.
static func preview(id: String, size: int) -> Texture2D:
	var level: Dictionary = ALL[id]
	var across := ceili(size / float(TILE))
	var patch := Image.create_empty(across * TILE, across * TILE, false, Image.FORMAT_RGBA8)
	for y in across:
		for x in across:
			var in_patch: bool = x >= across - 2 and y >= across - 1
			var tiles: Array = level.patches if in_patch else level.ground
			var tile: Image = tiles[(x + y * 2) % tiles.size()].get_image()
			tile.convert(Image.FORMAT_RGBA8)
			patch.blit_rect(tile, Rect2i(0, 0, TILE, TILE), Vector2i(x, y) * TILE)
	if level.flowers:
		var flowers: Image = level.flowers.get_image()
		flowers.convert(Image.FORMAT_RGBA8)
		patch.blend_rect(flowers, Rect2i(0, 0, 64, 64), Vector2i(-6, -10))
	return ImageTexture.create_from_image(patch.get_region(Rect2i(0, 0, size, size)))
