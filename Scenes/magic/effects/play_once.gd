extends Sprite2D
## Plays its sheet from start to end, then disappears.

@export var animation_fps := 16.0
## Only needed to leave out frames at the end of the sheet. 0 plays them all.
@export var frame_count := 0

var _age := 0.0


func _physics_process(delta: float) -> void:
	_age += delta
	var step := int(_age * animation_fps)
	if step >= (frame_count if frame_count > 0 else hframes * vframes):
		queue_free()
	else:
		frame = step
