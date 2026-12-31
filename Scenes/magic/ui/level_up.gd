extends ColorRect
## Pauses the game and offers a choice of upgrades.

signal chosen(id: String)

## Ignores taps for a moment, so a finger that was steering can't choose.
const TAP_DELAY = 0.35
const NAP = {"name": "Cat Nap", "text": "Heal 3 hearts", "icon": null}


func offer(level: int, ids: Array[String], levels: Dictionary) -> void:
	$Title.text = "Level %d! Choose one" % level
	$Growth.text = Cats.growth_text(Cats.current, level)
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


func _make_card(id: String, owned: int) -> MenuCard:
	var upgrade: Dictionary = Upgrades.ALL.get(id, NAP)
	var tag := ""
	if upgrade.has("weapon"):
		tag = "New weapon"
	elif upgrade.get("max", 1) > 1:
		tag = "%d of %d" % [owned + 1, upgrade.max]
	var icon: Texture2D = Upgrades.icon(upgrade, Cats.current) if upgrade.icon else Cats.face(Cats.current)
	var card := MenuCard.create(icon, 48, upgrade.name, tag, upgrade.text)
	card.name = id
	card.pressed.connect(_choose.bind(id))
	return card


func _choose(id: String) -> void:
	hide()
	chosen.emit(id)
