extends MagicAttack
## Medium range, medium damage. Stretches outward over 5 frames.

const TOTAL_FRAMES = 5
const START_SCALE = Vector2(0.8, 1.8)
const END_SCALE = Vector2(2.8, 1.2)


func _physics_process(_delta: float) -> void:
	if frame >= TOTAL_FRAMES:
		queue_free()
		return
	# Pivot sits at Magic, so only the far end of the tail reaches out.
	$Pivot.scale = START_SCALE.lerp(END_SCALE, frame / float(TOTAL_FRAMES - 1))
	frame += 1
