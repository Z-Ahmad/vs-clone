class_name Cats
## The cats to choose from and the weapon each one starts with. "top" is where
## the ears begin in the sprite sheet, and "tail" is what Tail Whip swings.

const ALL = {
	"magic": {
		"name": "Magic", "text": "Strong up close", "weapon": "scratch",
		"frames": preload("res://Scenes/magic/player/magic_frames.tres"),
		"top": 7,
		"tail": preload("res://Sprites/magic/tail_whip.png"),
	},
	"pickles": {
		"name": "Pickles", "text": "Goes through crowds", "weapon": "bananarang",
		"frames": preload("res://Scenes/magic/player/pickles_frames.tres"),
		"top": 5,
		"tail": preload("res://Sprites/magic/tail_whip.png"),
	},
	"chucky": {
		"name": "Chucky", "text": "Leaves enemies bleeding", "weapon": "katana",
		"frames": preload("res://Scenes/magic/player/chucky_frames.tres"),
		"top": 2,
		"tail": preload("res://Sprites/magic/tail_whip_orange.png"),
	},
}

## The last cat chosen. Static so it survives a restart.
static var current := "magic"


static func face(id: String) -> AtlasTexture:
	return _cut_out(id, Rect2(16, ALL[id].top, 32, 32))


static func portrait(id: String) -> AtlasTexture:
	return _cut_out(id, Rect2(14, 2, 36, 42))


static func _cut_out(id: String, area: Rect2) -> AtlasTexture:
	var picture := AtlasTexture.new()
	picture.atlas = ALL[id].frames.get_frame_texture("neutral", 0).atlas
	picture.region = area
	return picture
