class_name Cats
## The cats to choose from and the weapon each one starts with. "top" is where
## the ears begin in the sprite sheet, and "tail" is what Tail Whip swings.
## Each level makes the cat's own "grows" stat better by "step", up to "most"
## (INF for no limit).

const ALL = {
	"magic": {
		"name": "Magic", "text": "+2% damage per level", "weapon": "scratch",
		"grows": "damage", "step": 0.02, "most": 2.0,
		"frames": preload("res://Scenes/magic/player/magic_frames.tres"),
		"top": 7,
		"tail": preload("res://Sprites/magic/tail_whip.png"),
	},
	"pickles": {
		"name": "Pickles", "text": "+1% speed per level", "weapon": "bananarang",
		"grows": "speed", "step": 0.01, "most": INF,
		"frames": preload("res://Scenes/magic/player/pickles_frames.tres"),
		"top": 5,
		"tail": preload("res://Sprites/magic/tail_whip.png"),
	},
	"chucky": {
		"name": "Chucky", "text": "+2% attack speed per level", "weapon": "katana",
		"grows": "cooldown", "step": 0.02, "most": 2.0,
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


## What the cat's levels have added up to, such as "Magic: +8% damage so far".
static func growth_text(id: String, level: int) -> String:
	var cat: Dictionary = ALL[id]
	var percent := roundi(minf(cat.step * (level - 1), cat.most) * 100.0)
	var words := {"damage": "+%d%% damage", "speed": "+%d%% speed", "cooldown": "+%d%% attack speed"}
	return "%s: %s so far" % [cat.name, words[cat.grows] % percent]
