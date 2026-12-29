class_name Upgrades
## Everything a level-up can offer. "needs" is the weapon that must be owned
## first, "after" lists upgrades that must have been taken a number of times,
## and "max" is how many times it can be taken. What each one does is in
## magic.gd, using the amounts below.

const BIGGER_STEP = 0.2
const MOVE_STEP = 0.1
const PROJECTILE_SPEED_STEP = 0.25
const ATTACK_SPEED_STEP = 0.15
## Milk helps every weapon. The others only help their own, but by more.
const MILK_STEP = 0.1
const WEAPON_DAMAGE_STEP = 0.25
## Each Quick Catch makes bananarangs ready this much faster.
const CATCH_STEP = 0.25
const RECHARGE_STEP = 0.2
## Each Stinkier Breath makes it hurt this much more often.
const BREATH_STEP = 0.2
## Extra frames (60 a second) from each Longer Beam.
const BEAM_STEP = 12
## Extra bleeds from each Deep Cuts.
const BLEED_STEP = 2

const SCRATCH = preload("res://Sprites/magic/scratch.png")
const TAIL = preload("res://Sprites/magic/tail_whip.png")
const HAIRBALL = preload("res://Sprites/magic/hairball.png")
const BANANARANG = preload("res://Sprites/magic/bananarang.png")
const KATANA = preload("res://Sprites/magic/katana.png")
const LASER = preload("res://Sprites/magic/laser_pointer.png")
const FISH_BREATH = preload("res://Sprites/magic/fish_breath_icon.png")
const MILK = preload("res://Sprites/magic/milk.png")

const WEAPONS = {
	"scratch": {"name": "Scratch", "icon": SCRATCH},
	"tail_whip": {"name": "Tail Whip", "icon": TAIL},
	"hairball": {"name": "Hairball", "icon": HAIRBALL},
	"bananarang": {"name": "Bananarang", "icon": BANANARANG},
	"katana": {"name": "Katana", "icon": KATANA},
	"laser": {"name": "Laser Pointer", "icon": LASER},
	"fish_breath": {"name": "Fish Breath", "icon": FISH_BREATH},
}

const ALL = {
	"scratch": {"name": "Scratch", "text": "Claws hard at the nearest enemy", "icon": SCRATCH, "needs": "", "max": 1, "weapon": true},
	"tail_whip": {"name": "Tail Whip", "text": "Swings behind and hits everything it touches", "icon": TAIL, "needs": "", "max": 1, "weapon": true},
	"hairball": {"name": "Hairball", "text": "Long range shot that hurts more up close", "icon": HAIRBALL, "needs": "", "max": 1, "weapon": true},
	"bananarang": {"name": "Bananarang", "text": "Flies there and back, a bit weaker with each hit", "icon": BANANARANG, "needs": "", "max": 1, "weapon": true},
	"katana": {"name": "Katana", "text": "Halves the health of everything on one side", "icon": KATANA, "needs": "", "max": 1, "weapon": true},
	"laser": {"name": "Laser Pointer", "text": "Burns through every enemy in a line", "icon": LASER, "needs": "", "max": 1, "weapon": true},
	"fish_breath": {"name": "Fish Breath", "text": "A stinky cloud that hurts everything close by", "icon": FISH_BREATH, "needs": "", "max": 1, "weapon": true},
	"milk": {"name": "Milk", "text": "All weapons do 10% more damage", "icon": MILK, "needs": "", "max": 5},
	"scratch_damage": {"name": "Sharp Claws", "text": "Scratch does 25% more damage", "icon": SCRATCH, "needs": "scratch", "max": 4},
	"triple_scratch": {"name": "Triple Scratch", "text": "Scratch claws 3 times in a row", "icon": SCRATCH, "needs": "scratch", "after": {"scratch_damage": 3}, "max": 1},
	"tail_whip_damage": {"name": "Strong Tail", "text": "Tail Whip does 25% more damage", "icon": TAIL, "needs": "tail_whip", "max": 4},
	"hairball_damage": {"name": "Dense Hairballs", "text": "Hairballs do 25% more damage", "icon": HAIRBALL, "needs": "hairball", "max": 4},
	"more_bananarangs": {"name": "Extra Bananarang", "text": "+1 bananarang to throw", "icon": BANANARANG, "needs": "bananarang", "max": 3},
	"bananarang_damage": {"name": "Ripe Bananas", "text": "Bananarangs do 25% more damage", "icon": BANANARANG, "needs": "bananarang", "max": 4},
	"bananarang_cooldown": {"name": "Quick Catch", "text": "Bananarangs are ready 25% faster after a catch", "icon": BANANARANG, "needs": "bananarang", "max": 4},
	"katana_damage": {"name": "Sharp Steel", "text": "Katana bleeding does 25% more damage", "icon": KATANA, "needs": "katana", "max": 4},
	"katana_bleed": {"name": "Deep Cuts", "text": "Katana bleeding lasts 1s longer", "icon": KATANA, "needs": "katana", "max": 3},
	"laser_damage": {"name": "Brighter Laser", "text": "Laser Pointer does 25% more damage", "icon": LASER, "needs": "laser", "max": 4},
	"laser_cooldown": {"name": "Fresh Batteries", "text": "Laser Pointer is ready 20% faster", "icon": LASER, "needs": "laser", "max": 3},
	"laser_length": {"name": "Longer Beam", "text": "Laser Pointer burns for 0.2s longer", "icon": LASER, "needs": "laser", "max": 3},
	"fish_breath_speed": {"name": "Stinkier Breath", "text": "Fish Breath hurts 20% more often", "icon": FISH_BREATH, "needs": "fish_breath", "max": 4},
	"more_hairballs": {"name": "Extra Hairball", "text": "+1 hairball per shot", "icon": HAIRBALL, "needs": "hairball", "max": 3},
	"ricochet": {"name": "Ricochet", "text": "Hairballs bounce to 1 more enemy", "icon": HAIRBALL, "needs": "hairball", "max": 3},
	"projectile_speed": {"name": "Fast Hairballs", "text": "Hairballs fly 25% faster and farther", "icon": HAIRBALL, "needs": "hairball", "max": 3},
	"both_sides": {"name": "Double Whip", "text": "Tail Whip swings again in front", "icon": TAIL, "needs": "tail_whip", "max": 1},
	"knockback": {"name": "Heavy Tail", "text": "Tail Whip knocks enemies back", "icon": TAIL, "needs": "tail_whip", "max": 3},
	"bigger": {"name": "Bigger Weapons", "text": "All weapons are 20% bigger", "icon": SCRATCH, "needs": "", "max": 4},
	"attack_speed": {"name": "Quick Claws", "text": "All weapons attack 15% faster", "icon": SCRATCH, "needs": "", "max": 5},
	"move_speed": {"name": "Zoomies", "text": "Move 10% faster", "icon": null, "needs": "", "max": 4},
}


## The picture for a weapon or upgrade. The tail matches the cat.
static func icon(entry: Dictionary, cat: String) -> Texture2D:
	return Cats.ALL[cat].tail if entry.icon == TAIL else entry.icon


## Picks up to "count" different upgrades. One is always a new weapon while
## there are any left to find.
static func pick(levels: Dictionary, count: int) -> Array[String]:
	var weapons: Array[String] = []
	var others: Array[String] = []
	for id: String in ALL:
		var upgrade: Dictionary = ALL[id]
		if levels.get(id, 0) >= upgrade.max:
			continue
		if upgrade.needs != "" and levels.get(upgrade.needs, 0) == 0:
			continue
		var after: Dictionary = upgrade.get("after", {})
		if after.keys().any(func(other): return levels.get(other, 0) < after[other]):
			continue
		if upgrade.has("weapon"):
			weapons.append(id)
		else:
			others.append(id)
	weapons.shuffle()
	var picked: Array[String] = []
	if not weapons.is_empty():
		picked.append(weapons.pop_back())
	others.append_array(weapons)
	others.shuffle()
	while picked.size() < count and not others.is_empty():
		picked.append(others.pop_back())
	picked.shuffle()
	return picked
