extends ColorRect
## Shown when the cat dies: what was beaten, what each weapon did, and buttons
## to play again or copy the result.

signal restarted

const GOOD = Color(0.65, 0.95, 0.72)
const PLAIN = Color(0.82, 0.8, 0.9)
const FONT_SIZE = 14
const ICON_SIZE = 22.0
## Stops a finger that was steering from pressing a button by accident.
const TAP_DELAY = 0.6
const COPIED_SECONDS = 1.6

@onready var _enemies: GridContainer = $Rows/Columns/Run/Lists/Enemies
@onready var _numbers: GridContainer = $Rows/Columns/Run/Lists/Numbers
@onready var _weapons: GridContainer = $Rows/Columns/Weapons/List
@onready var _again: Button = $Rows/Buttons/Again
@onready var _share: Button = $Rows/Buttons/Share

var _share_text := ""


func _ready() -> void:
	_again.pressed.connect(restarted.emit)
	_share.pressed.connect(_copy)


func open(stats: RunStats, cat: String, level_id: String, level: int) -> void:
	_share_text = stats.share_text(cat, level_id, level)
	$Rows/Summary.text = "%s lasted %s in %s and reached level %d" % [Cats.ALL[cat].name, stats.clock(), Levels.ALL[level_id].name, level]
	_show_enemies(stats)
	_show_numbers(stats)
	_show_weapons(stats, cat)
	_again.disabled = true
	_share.disabled = true
	show()
	await get_tree().create_timer(TAP_DELAY).timeout
	_again.disabled = false
	_share.disabled = false
	if not DisplayServer.is_touchscreen_available():
		_again.grab_focus()


func _show_enemies(stats: RunStats) -> void:
	for id: String in RunStats.ENEMIES:
		var enemy: Dictionary = RunStats.ENEMIES[id]
		var picture := AtlasTexture.new()
		picture.atlas = enemy.sheet
		picture.region = enemy.area
		_enemies.add_child(_icon(picture))
		_enemies.add_child(_label(enemy.name, PLAIN, true))
		_enemies.add_child(_number(str(int(stats.kills.get(id, 0)))))


func _show_numbers(stats: RunStats) -> void:
	for row in [
		["Total beaten", str(int(stats.total(stats.kills)))],
		["Total damage", RunStats.short(stats.total(stats.damage))],
		["Damage per second", RunStats.short(stats.dps())],
		["Health lost", RunStats.short(stats.damage_taken)],
		["Health healed", RunStats.short(stats.healed)],
		["Attacks smashed", str(stats.projectiles_broken)],
	]:
		_numbers.add_child(_label(row[0], PLAIN, true))
		_numbers.add_child(_number(row[1]))


func _show_weapons(stats: RunStats, cat: String) -> void:
	for title in ["", "Weapon", "Used", "Damage", "DPS"]:
		var heading := _label(title, GOOD) if title in ["", "Weapon", "Used"] else _number(title, GOOD)
		_weapons.add_child(heading)
	for id: String in stats.best_weapons():
		_weapons.add_child(_icon(Upgrades.icon(Upgrades.WEAPONS[id], cat)))
		_weapons.add_child(_label(Upgrades.WEAPONS[id].name, Color.WHITE, true))
		var used: String = RunStats.WEAPONS[id].used
		_weapons.add_child(_label("%d %s" % [stats.uses.get(id, 0), used] if used else "always on", PLAIN))
		_weapons.add_child(_number(RunStats.short(stats.damage.get(id, 0.0))))
		_weapons.add_child(_number(RunStats.short(stats.weapon_dps(id))))


func _copy() -> void:
	DisplayServer.clipboard_set(_share_text)
	_share.text = "Copied!"
	await get_tree().create_timer(COPIED_SECONDS).timeout
	_share.text = "Share"


func _icon(texture: Texture2D) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = MenuCard.icon_filter(texture, ICON_SIZE)
	return icon


func _number(text: String, color := Color.WHITE) -> Label:
	var label := _label(text, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return label


func _label(text: String, color: Color, wide := false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	if wide:
		label.size_flags_horizontal = SIZE_EXPAND_FILL
	return label
