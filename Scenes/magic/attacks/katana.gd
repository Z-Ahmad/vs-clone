class_name Katana
extends MagicAttack
## Halves the health of every enemy on the side the cat faces, out to the edge
## of the screen, and leaves them bleeding. Halving never kills, bleeding does.

const TOTAL_FRAMES = 12
## Degrees the blade swings above and below straight ahead.
const SWEEP = 80.0
const FLASH = Color(1.0, 0.95, 0.9, 0.3)

## Damage of each bleed, twice a second, and how many there are.
@export var bleed_damage := 5.0
@export var bleed_ticks := 6

var _area: Rect2


func _ready() -> void:
	super()
	var camera := get_viewport().get_camera_2d()
	var half := get_viewport_rect().size / (camera.zoom if camera else Vector2.ONE) / 2.0
	# Bigger Weapons makes the blade bigger, but the side of the screen stays.
	half /= scale.abs()
	_area = Rect2(0, -half.y, half.x, half.y * 2.0)
	var shape := RectangleShape2D.new()
	shape.size = _area.size
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = _area.get_center()
	_turn_blade()


func _physics_process(_delta: float) -> void:
	frame += 1
	if frame > TOTAL_FRAMES:
		queue_free()
		return
	_turn_blade()
	queue_redraw()


func _turn_blade() -> void:
	$Blade.rotation_degrees = lerpf(-SWEEP, SWEEP, frame / float(TOTAL_FRAMES))


func _draw() -> void:
	draw_rect(_area, Color(FLASH, FLASH.a * (1.0 - frame / float(TOTAL_FRAMES))))


func _on_body_entered(body: Node2D) -> void:
	if body is NightTerror:
		body.take_damage(body.current_health() / 2.0, weapon)
		body.bleed(bleed_damage, bleed_ticks, weapon)


func scale_damage(multiplier: float) -> void:
	bleed_damage *= multiplier
