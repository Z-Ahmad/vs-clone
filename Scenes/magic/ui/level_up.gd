extends ColorRect
## Pauses the game and offers a choice of upgrades.

signal chosen(id: String)

## Ignores taps for a moment, so a finger that was steering can't choose.
const TAP_DELAY = 0.35
const MAGIC_FACE = preload("res://Sprites/magic/magic_neutral.png")
const NAP = {"name": "Cat Nap", "text": "Heal 30 health", "icon": null}


func offer(level: int, ids: Array[String], levels: Dictionary) -> void:
	$Title.text = "Level %d! Choose one" % level
	for card in $Cards.get_children():
		$Cards.remove_child(card)
		card.queue_free()
	# Everything is maxed out, so offer a rest instead.
	if ids.is_empty():
		ids = ["nap"]
	for id in ids:
		$Cards.add_child(_make_card(id, levels.get(id, 0)))
	show()
	await get_tree().create_timer(TAP_DELAY).timeout
	for card: Button in $Cards.get_children():
		card.disabled = false
	if not DisplayServer.is_touchscreen_available():
		$Cards.get_child(0).grab_focus()


func _make_card(id: String, owned: int) -> Button:
	var upgrade: Dictionary = Upgrades.ALL.get(id, NAP)
	var card := Button.new()
	card.name = id
	card.custom_minimum_size = Vector2(160, 170)
	card.disabled = true
	card.pressed.connect(_choose.bind(id))

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)

	var icon := TextureRect.new()
	icon.texture = upgrade.icon if upgrade.icon else _face()
	icon.custom_minimum_size = Vector2(48, 48)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(icon)

	var tag := ""
	if upgrade.has("weapon"):
		tag = "New weapon"
	elif upgrade.get("max", 1) > 1:
		tag = "%d of %d" % [owned + 1, upgrade.max]
	box.add_child(_make_label(upgrade.name, 15, Color.WHITE))
	box.add_child(_make_label(tag, 10, Color(0.65, 0.95, 0.72)))
	box.add_child(_make_label(upgrade.text, 11, Color(0.82, 0.8, 0.9)))
	return card


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _face() -> AtlasTexture:
	var face := AtlasTexture.new()
	face.atlas = MAGIC_FACE
	face.region = Rect2(16, 7, 32, 32)
	return face


func _choose(id: String) -> void:
	hide()
	chosen.emit(id)
