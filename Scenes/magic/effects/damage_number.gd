class_name DamageNumber
extends Node2D
## A number that pops out of an enemy when it is hit, floats up and fades.

const DIGITS: Array[Texture2D] = [
	preload("res://Sprites/magic/digits/0.png"),
	preload("res://Sprites/magic/digits/1.png"),
	preload("res://Sprites/magic/digits/2.png"),
	preload("res://Sprites/magic/digits/3.png"),
	preload("res://Sprites/magic/digits/4.png"),
	preload("res://Sprites/magic/digits/5.png"),
	preload("res://Sprites/magic/digits/6.png"),
	preload("res://Sprites/magic/digits/7.png"),
	preload("res://Sprites/magic/digits/8.png"),
	preload("res://Sprites/magic/digits/9.png"),
]
const SIZE = 0.5
## Gap between digits, in sprite pixels.
const SPACING = 1.0
const RISE = 16.0
const DURATION = 0.6

## The drawn part of each digit, without the empty space around it.
static var _areas: Array[Rect2] = []

var _text := ""


static func spawn(parent: Node, at: Vector2, amount: float) -> void:
	var number := DamageNumber.new()
	number._text = str(maxi(1, roundi(amount)))
	number.position = at + Vector2(randf_range(-6.0, 6.0), 0)
	parent.add_child(number)


func _ready() -> void:
	z_index = 10
	scale = Vector2.ONE * SIZE
	if _areas.is_empty():
		for digit in DIGITS:
			_areas.append(Rect2(digit.get_image().get_used_rect()))
	var tween := create_tween().set_parallel().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position:y", position.y - RISE, DURATION).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(self, "modulate:a", 0.0, DURATION / 2.0).set_delay(DURATION / 2.0)
	tween.chain().tween_callback(queue_free)


func _draw() -> void:
	var width := -SPACING
	for character in _text:
		width += _areas[int(character)].size.x + SPACING
	var x := -width / 2.0
	for character in _text:
		var area := _areas[int(character)]
		# Lined up along the bottom, since the digits differ in height.
		draw_texture_rect_region(DIGITS[int(character)], Rect2(Vector2(x, -area.size.y), area.size), area)
		x += area.size.x + SPACING
