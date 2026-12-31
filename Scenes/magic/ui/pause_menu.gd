extends ColorRect
## Pause menu. Magic's stats on the left, her weapons and their upgrades on
## the right, and an options page.

signal resumed
signal restarted

const GOOD = Color(0.65, 0.95, 0.72)
const PLAIN = Color(0.82, 0.8, 0.9)
const FONT_SIZE = 14
## The weapon list scrolls once it is taller than this.
const MAX_LIST_HEIGHT = 310.0

@onready var stats: GridContainer = $Columns/Stats/Rows
@onready var weapons: VBoxContainer = $Columns/Weapons/Scroll/List


func _ready() -> void:
	$Columns/Buttons/Resume.pressed.connect(resumed.emit)
	$Columns/Buttons/Restart.pressed.connect(restarted.emit)
	$Columns/Buttons/Options.pressed.connect(_show_options.bind(true))
	$Options/Rows/Back.pressed.connect(_show_options.bind(false))
	for bus: String in Settings.volumes:
		var slider := _volume_slider(bus)
		slider.value_changed.connect(_on_volume_changed.bind(bus))
		slider.drag_ended.connect(_on_volume_drag_ended.bind(bus))
	$Options/Rows/Toggles/Hitboxes.pressed.connect(_toggle_hitboxes)
	$Options/Rows/Toggles/Fps.pressed.connect(_toggle_fps)


## The game itself ignores keys while paused, so Escape is handled here.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if $Options.visible:
			_show_options(false)
		else:
			resumed.emit()


func open(magic: Node2D) -> void:
	_show_stats(magic)
	_show_weapons(magic)
	for bus: String in Settings.volumes:
		_volume_slider(bus).set_value_no_signal(Settings.volumes[bus] * 100.0)
		_update_volume(bus)
	_update_hitboxes()
	_update_fps()
	_show_options(false)
	show()
	if not DisplayServer.is_touchscreen_available():
		$Columns/Buttons/Resume.grab_focus()


func _show_stats(magic: Node2D) -> void:
	_clear(stats)
	_add_stat("Health", "%d / %d" % [ceili(magic.healthbar.current_health), magic.healthbar.max_health])
	_add_stat("Move Speed", _percent(magic.move_scale()), magic.move_scale() != 1.0)
	_add_stat("Cooldown", _percent(magic.cooldown_scale()), magic.cooldown_scale() != 1.0)
	_add_stat("Damage", "x" + MagicAttack.short_number(magic.overall_damage()), magic.overall_damage() != 1.0)
	_add_stat("Weapon Size", _percent(magic.weapon_size()), magic.weapon_size() != 1.0)
	_add_stat("Luck", str(magic.luck), magic.luck != 0)


func _add_stat(stat: String, value: String, changed := false) -> void:
	var title := _label(stat, PLAIN)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	stats.add_child(title)
	var amount := _label(value, GOOD if changed else Color.WHITE)
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stats.add_child(amount)


func _show_weapons(magic: Node2D) -> void:
	_clear(weapons)
	for id: String in magic.attacks:
		if not magic.attacks[id].unlocked:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		weapons.add_child(row)

		var icon := TextureRect.new()
		icon.texture = Upgrades.icon(Upgrades.WEAPONS[id], magic.cat)
		icon.custom_minimum_size = Vector2(32, 32)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = MenuCard.icon_filter(icon.texture, 32)
		icon.size_flags_vertical = SIZE_SHRINK_BEGIN
		icon.mouse_filter = MOUSE_FILTER_PASS
		row.add_child(icon)

		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", -2)
		row.add_child(lines)
		lines.add_child(_label(Upgrades.WEAPONS[id].name, Color.WHITE, FONT_SIZE + 2))
		lines.add_child(_label(magic.describe_attack(id), PLAIN))
		for upgrade_id: String in Upgrades.ALL:
			var upgrade: Dictionary = Upgrades.ALL[upgrade_id]
			if upgrade.needs == id and magic.level(upgrade_id) > 0:
				lines.add_child(_label("%s  %d/%d" % [upgrade.name, magic.level(upgrade_id), upgrade.max], GOOD))
	var size_needed := weapons.get_combined_minimum_size()
	$Columns/Weapons/Scroll.custom_minimum_size = Vector2(size_needed.x + 12, minf(size_needed.y, MAX_LIST_HEIGHT))
	$Columns/Weapons/Scroll.scroll_vertical = 0


func _label(text: String, color: Color, font_size := FONT_SIZE) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


## 1.2 becomes "+20%", 0.87 becomes "-13%".
func _percent(multiplier: float) -> String:
	return "%+d%%" % roundi((multiplier - 1.0) * 100.0)


func _clear(container: Container) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _show_options(showing: bool) -> void:
	$Options.visible = showing
	$Columns.visible = not showing
	if not DisplayServer.is_touchscreen_available():
		($Options/Rows/Back if showing else $Columns/Buttons/Resume).grab_focus()


func _volume_slider(bus: String) -> HSlider:
	return get_node("Options/Rows/%s/Slider" % bus)


func _on_volume_changed(value: float, bus: String) -> void:
	Settings.set_volume(bus, value / 100.0)
	_update_volume(bus)


## Nothing else makes a sound while paused, so this lets you hear the effects.
func _on_volume_drag_ended(_changed: bool, bus: String) -> void:
	Settings.save()
	if bus == "Effects":
		$Preview.play()


func _update_volume(bus: String) -> void:
	get_node("Options/Rows/%s/Amount" % bus).text = "%d%%" % roundi(Settings.volumes[bus] * 100.0)


func _toggle_fps() -> void:
	FpsCounter.showing = not FpsCounter.showing
	_update_fps()


func _update_fps() -> void:
	$Options/Rows/Toggles/Fps.text = "FPS: on" if FpsCounter.showing else "FPS: off"


func _toggle_hitboxes() -> void:
	Hitboxes.showing = not Hitboxes.showing
	_update_hitboxes()


func _update_hitboxes() -> void:
	$Options/Rows/Toggles/Hitboxes.text = "Hitboxes: on" if Hitboxes.showing else "Hitboxes: off"
