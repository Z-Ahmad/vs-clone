class_name Levels
## The levels to choose from. "sky" tiles fill holes in the ground, and a level
## without any has solid ground. "volume" evens out how loud the songs are.

const TILE = 32

const ALL = {
	"dreamland": {
		"name": "Dreamland", "text": "Purple with starry holes",
		"music": preload("res://Audio/magic/caves.wav"), "volume": -8.0,
		"ground": [
			preload("res://Sprites/magic/floor/ground_1.png"), preload("res://Sprites/magic/floor/ground_2.png"),
			preload("res://Sprites/magic/floor/ground_3.png"), preload("res://Sprites/magic/floor/ground_4.png"),
		],
		"sky": [
			preload("res://Sprites/magic/floor/sky_1.png"), preload("res://Sprites/magic/floor/sky_2.png"),
			preload("res://Sprites/magic/floor/sky_3.png"), preload("res://Sprites/magic/floor/sky_4.png"),
		],
	},
	"meadow": {
		"name": "Meadow", "text": "Wide open green",
		"music": preload("res://Audio/magic/meadow.wav"), "volume": -3.0,
		"ground": [
			preload("res://Sprites/magic/floor/green_1.png"), preload("res://Sprites/magic/floor/green_2.png"),
			preload("res://Sprites/magic/floor/green_3.png"), preload("res://Sprites/magic/floor/green_4.png"),
		],
		"sky": [],
	},
}

## Static so a restart remembers it.
static var current := "dreamland"


## A small patch of the level's floor, with a hole in the corner if it has any.
static func preview(id: String, size: int) -> Texture2D:
	var level: Dictionary = ALL[id]
	var across := ceili(size / float(TILE))
	var patch := Image.create_empty(across * TILE, across * TILE, false, Image.FORMAT_RGBA8)
	for y in across:
		for x in across:
			var hole: bool = level.sky and x >= across - 2 and y >= across - 1
			var tiles: Array = level.sky if hole else level.ground
			var tile: Image = tiles[(x + y * 2) % tiles.size()].get_image()
			tile.convert(Image.FORMAT_RGBA8)
			patch.blit_rect(tile, Rect2i(0, 0, TILE, TILE), Vector2i(x, y) * TILE)
	return ImageTexture.create_from_image(patch.get_region(Rect2i(0, 0, size, size)))
