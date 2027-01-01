class_name RunStats
extends RefCounted
## Everything counted during a run, for the death screen and for sharing.

## By the name of the enemy's scene. "area" is the picture in its sheet.
const ENEMIES = {
	"tooth": {"name": "Teeth", "emoji": "🦷", "sheet": preload("res://Sprites/magic/tooth.png"), "area": Rect2(0, 0, 32, 32)},
	"spider": {"name": "Spiders", "emoji": "🕷️", "sheet": preload("res://Sprites/magic/spider.png"), "area": Rect2(3, 8, 90, 56)},
	"grim_reaper": {"name": "Grim Reapers", "emoji": "💀", "sheet": preload("res://Sprites/magic/grim_reaper.png"), "area": Rect2(0, 2, 58, 58)},
	"data_center": {"name": "Data Centers", "emoji": "🖥️", "sheet": preload("res://Sprites/magic/data_center.png"), "area": Rect2(14, 4, 108, 108)},
	"car": {"name": "Cars", "emoji": "🚗", "sheet": preload("res://Sprites/magic/car.png"), "area": Rect2(0, 0, 64, 32)},
	"clock": {"name": "Clocks", "emoji": "⏰", "sheet": preload("res://Sprites/magic/clock.png"), "area": Rect2(8, 4, 112, 116)},
	"clown": {"name": "Clowns", "emoji": "🤡", "sheet": preload("res://Sprites/magic/clown.png"), "area": Rect2(6, 12, 116, 116)},
}
## "used" finishes a sentence that starts with a number.
const WEAPONS = {
	"scratch": {"emoji": "🐾", "used": "scratches"},
	"tail_whip": {"emoji": "🐈", "used": "whips"},
	"hairball": {"emoji": "🧶", "used": "coughed up"},
	"bananarang": {"emoji": "🍌", "used": "thrown"},
	"katana": {"emoji": "⚔️", "used": "swings"},
	"laser": {"emoji": "🔦", "used": "beams"},
	"fish_breath": {"emoji": "🐟", "used": ""},
}
const CAT_EMOJI = {"magic": "🐈‍⬛", "pickles": "🥒", "chucky": "🐯"}
## Squares in the shared picture for all of the damage together.
const SQUARES = 10

## Seconds into the run. Kept up to date by the main scene.
var time := 0.0
var kills := {}
var damage := {}
var uses := {}
## When each weapon was picked up.
var owned_since := {}
var damage_taken := 0.0
var healed := 0.0
var projectiles_broken := 0


func add(counts: Dictionary, id: String, amount: float = 1.0) -> void:
	counts[id] = counts.get(id, 0.0) + amount


func total(counts: Dictionary) -> float:
	var sum := 0.0
	for amount: float in counts.values():
		sum += amount
	return sum


func dps() -> float:
	return total(damage) / maxf(time, 1.0)


## Only counts the time since the weapon was picked up.
func weapon_dps(id: String) -> float:
	return damage.get(id, 0.0) / maxf(time - owned_since.get(id, 0.0), 1.0)


## Owned weapons, the one that did the most damage first.
func best_weapons() -> Array:
	var ids := owned_since.keys()
	ids.sort_custom(func(a, b): return damage.get(a, 0.0) > damage.get(b, 0.0))
	return ids


func clock() -> String:
	@warning_ignore("integer_division")
	return "%d:%02d" % [int(time) / 60, int(time) % 60]


## 950 stays "950", 41234 becomes "41.2k".
static func short(number: float) -> String:
	if number >= 999950.0:
		return "%.1fm" % (number / 1000000.0)
	if number >= 10000.0:
		return "%.1fk" % (number / 1000.0)
	return str(roundi(number))


## A few lines with emoji that can be pasted anywhere.
func share_text(cat: String, level_id: String, level: int) -> String:
	var lines: Array[String] = [
		"Magic Fights Nightmares %s" % CAT_EMOJI[cat],
		"%s survived %s in %s (level %d)" % [Cats.ALL[cat].name, clock(), Levels.ALL[level_id].name, level],
		"",
	]
	var all := total(damage)
	for id: String in best_weapons():
		var share: float = damage.get(id, 0.0) / maxf(all, 1.0)
		var filled := clampi(roundi(share * SQUARES), 0, SQUARES)
		lines.append("%s %s%s %d%%" % [WEAPONS[id].emoji, "🟩".repeat(filled), "⬛".repeat(SQUARES - filled), roundi(share * 100.0)])
	lines.append("")
	var beaten: Array[String] = []
	for id: String in ENEMIES:
		if kills.get(id, 0.0) > 0:
			beaten.append("%s %d" % [ENEMIES[id].emoji, kills[id]])
	if beaten:
		lines.append("  ".join(beaten))
	lines.append("💥 %s damage, %s per second" % [short(all), short(dps())])
	return "\n".join(lines)
