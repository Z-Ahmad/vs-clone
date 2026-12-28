class_name FpsCounter
extends Label
## Frames drawn per second and what draws them. Turned on from the pause menu.

const INTERVAL = 0.5

## Static so it survives a restart.
static var showing := false

var _frames := 0
var _since := 0


func _process(_delta: float) -> void:
	visible = showing
	_frames += 1
	var now := Time.get_ticks_usec()
	var seconds := (now - _since) / 1000000.0
	if seconds >= INTERVAL:
		text = "%d fps, %s" % [roundi(_frames / seconds), RenderingServer.get_current_rendering_driver_name()]
		_frames = 0
		_since = now
