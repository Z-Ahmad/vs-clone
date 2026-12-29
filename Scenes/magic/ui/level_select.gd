extends CardMenu


func _ids() -> Array:
	return Levels.ALL.keys()


func _last_choice() -> String:
	return Levels.current


func _make_card(id: String) -> MenuCard:
	var level: Dictionary = Levels.ALL[id]
	return MenuCard.create(Levels.preview(id, PICTURE_SIZE), PICTURE_SIZE, level.name, "", level.text)
