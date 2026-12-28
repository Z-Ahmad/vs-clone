extends MagicAttack
## A beam from the cat to past the edge of the screen. Does the same damage to
## every enemy in the line.

## The sheet has four pictures of a short piece of beam, thin to bright. Each
## is stretched along the whole beam and stays for this many frames.
const SHEET = preload("res://Sprites/magic/laser.png")
const PICTURE_FRAMES: Array[int] = [2, 2, 3, 7]
const PICTURE_SIZE = 32.0
## Where the piece of beam is within each picture.
const PIECE = Rect2(8, 13, 16, 5)

var _length := 0.0
var _picture := 0


func _ready() -> void:
	super()
	var zoom := get_viewport().get_camera_2d().zoom.x if get_viewport().get_camera_2d() else 1.0
	_length = get_viewport_rect().size.length() / zoom / 2.0 + 20.0
	var shape := RectangleShape2D.new()
	shape.size = Vector2(_length, PIECE.size.y)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position.x = _length / 2.0


func _physics_process(_delta: float) -> void:
	frame += 1
	if frame < PICTURE_FRAMES[_picture]:
		return
	frame = 0
	_picture += 1
	if _picture == PICTURE_FRAMES.size():
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	var piece := Rect2(PIECE.position + Vector2(_picture * PICTURE_SIZE, 0), PIECE.size)
	draw_texture_rect_region(SHEET, Rect2(0, -PIECE.size.y / 2.0, _length, PIECE.size.y), piece)
