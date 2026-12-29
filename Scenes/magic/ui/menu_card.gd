class_name MenuCard
extends Button
## A big button with a picture, a name, a small green tag and a description.


static func create(icon_texture: Texture2D, icon_size: float, title: String, tag: String, description: String) -> MenuCard:
	var card := MenuCard.new()
	card.custom_minimum_size = Vector2(160, 170)
	card.disabled = true # the menu turns it on once a stray tap can't hit it

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)

	var picture := TextureRect.new()
	picture.texture = icon_texture
	picture.custom_minimum_size = Vector2(icon_size, icon_size)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = icon_filter(icon_texture, icon_size)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(picture)

	box.add_child(_label(title, 15, Color.WHITE))
	if tag:
		box.add_child(_label(tag, 10, Color(0.65, 0.95, 0.72)))
	box.add_child(_label(description, 11, Color(0.82, 0.8, 0.9)))
	return card


## Art that has to shrink a lot looks jagged without smoothing.
static func icon_filter(texture: Texture2D, size_shown: float) -> TextureFilter:
	if texture.get_width() > size_shown * 2.0:
		return TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return TEXTURE_FILTER_PARENT_NODE


static func _label(words: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
