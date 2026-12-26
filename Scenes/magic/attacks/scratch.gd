extends MagicAttack
## Close range, high damage. Flickers 2 frames on, 2 off, for 10 frames.

const TOTAL_FRAMES = 10
const FLICKER_FRAMES = 2


func _physics_process(_delta: float) -> void:
	if frame >= TOTAL_FRAMES:
		queue_free()
		return
	$Sprite2D.visible = (frame / FLICKER_FRAMES) % 2 == 0
	frame += 1
