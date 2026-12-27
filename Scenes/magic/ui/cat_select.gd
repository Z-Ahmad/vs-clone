extends ColorRect
## Shown before every run to choose a cat.

signal chosen(id: String)

## Ignores taps for a moment, so the tap that restarted can't also choose.
const TAP_DELAY = 0.35


func open() -> void:
	for id: String in Cats.ALL:
		var cat: Dictionary = Cats.ALL[id]
		var tag: String = "Starts with " + Upgrades.WEAPONS[cat.weapon].name
		var card := MenuCard.create(Cats.portrait(id), 80, cat.name, tag, cat.text)
		card.name = id
		card.pressed.connect(_choose.bind(id))
		$Cards.add_child(card)
	show()
	await get_tree().create_timer(TAP_DELAY).timeout
	for card: MenuCard in $Cards.get_children():
		card.disabled = false
	if not DisplayServer.is_touchscreen_available():
		$Cards.get_node(Cats.current).grab_focus()


func _choose(id: String) -> void:
	Cats.current = id
	hide()
	chosen.emit(id)
