class_name Cats
## The cats to choose from and the weapon each one starts with.

const ALL = {
	"magic": {
		"name": "Magic", "text": "Strong up close", "weapon": "scratch",
		"frames": preload("res://Scenes/magic/player/magic_frames.tres"),
	},
	"pickles": {
		"name": "Pickles", "text": "Goes through crowds", "weapon": "bananarang",
		"frames": preload("res://Scenes/magic/player/pickles_frames.tres"),
	},
}

## The last cat chosen. Static so it survives a restart.
static var current := "magic"


static func face(id: String) -> AtlasTexture:
	return _cut_out(id, Rect2(16, 6, 32, 32))


static func portrait(id: String) -> AtlasTexture:
	return _cut_out(id, Rect2(14, 5, 36, 40))


static func _cut_out(id: String, area: Rect2) -> AtlasTexture:
	var picture := AtlasTexture.new()
	picture.atlas = ALL[id].frames.get_frame_texture("neutral", 0).atlas
	picture.region = area
	return picture
