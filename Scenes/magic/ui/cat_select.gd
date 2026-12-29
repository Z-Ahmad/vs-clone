extends CardMenu


func _ids() -> Array:
	return Cats.ALL.keys()


func _last_choice() -> String:
	return Cats.current


func _make_card(id: String) -> MenuCard:
	var cat: Dictionary = Cats.ALL[id]
	var tag: String = "Starts with " + Upgrades.WEAPONS[cat.weapon].name
	return MenuCard.create(Cats.portrait(id), PICTURE_SIZE, cat.name, tag, cat.text)
