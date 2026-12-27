extends Control
## Drag anywhere to move. The stick appears where the finger lands and feeds
## the same ui_* actions as the keyboard, so Magic needs no touch code.

const RADIUS = 34.0
const DEAD_ZONE = 6.0
const ACTIONS = ["ui_left", "ui_right", "ui_up", "ui_down"]

## Touches on this control press it instead of steering.
@export var pause_button: Control

var _finger := -1
var _origin := Vector2.ZERO
var _offset := Vector2.ZERO


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _finger == -1 and not pause_button.get_global_rect().has_point(event.position):
			_finger = event.index
			_origin = event.position
			_move_stick(Vector2.ZERO)
		elif not event.pressed and event.index == _finger:
			release()
	elif event is InputEventScreenDrag:
		# A finger still held down after a menu closes starts steering again.
		if _finger == -1:
			_finger = event.index
			_origin = event.position
		if event.index == _finger:
			_move_stick(event.position - _origin)


func _notification(what: int) -> void:
	# iOS may never send the finger-up event when the app is interrupted.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		release()


func _exit_tree() -> void:
	release()


func release() -> void:
	if _finger == -1:
		return
	_finger = -1
	_move_stick(Vector2.ZERO)


func _move_stick(offset: Vector2) -> void:
	_offset = offset.limit_length(RADIUS)
	var direction := offset.normalized() if offset.length() > DEAD_ZONE else Vector2.ZERO
	var strengths := [-direction.x, direction.x, -direction.y, direction.y]
	for i in ACTIONS.size():
		if strengths[i] > 0.0:
			Input.action_press(ACTIONS[i], strengths[i])
		else:
			Input.action_release(ACTIONS[i])
	queue_redraw()


func _draw() -> void:
	if _finger == -1:
		return
	draw_circle(_origin, RADIUS, Color(1, 1, 1, 0.12))
	draw_arc(_origin, RADIUS, 0, TAU, 40, Color(1, 1, 1, 0.35), 1.5)
	draw_circle(_origin + _offset, 13.0, Color(1, 1, 1, 0.45))
