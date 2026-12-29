class_name CardMenu
extends ColorRect
## A question with a card for each answer. Shown before every run.

signal chosen(id: String)

## Ignores taps for a moment, so the tap that opened this can't also choose.
const TAP_DELAY = 0.35
const PICTURE_SIZE = 80


func open() -> void:
	for id: String in _ids():
		var card := _make_card(id)
		card.name = id
		card.pressed.connect(_choose.bind(id))
		$Cards.add_child(card)
	show()
	await get_tree().create_timer(TAP_DELAY).timeout
	for card: MenuCard in $Cards.get_children():
		card.disabled = false
	if not DisplayServer.is_touchscreen_available():
		$Cards.get_node(_last_choice()).grab_focus()


func _choose(id: String) -> void:
	hide()
	chosen.emit(id)


func _ids() -> Array:
	return []


func _last_choice() -> String:
	return ""


func _make_card(_id: String) -> MenuCard:
	return null
