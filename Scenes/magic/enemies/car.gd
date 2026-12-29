class_name Car
extends NightTerror
## Drives straight across the screen as part of a swarm. Never turns, stops or
## follows Magic, and is gone once it has passed her.

## 1 drives right, -1 drives left. Set by the main scene.
var direction := 1.0
## Disappears once it is this far past Magic.
var leave_distance := 300.0


func _ready() -> void:
	super()
	sprite.flip_h = direction < 0


func _physics_process(delta: float) -> void:
	_animation_time += delta
	sprite.frame = int(_animation_time * animation_fps) % frame_count
	_cooldown -= delta
	_update_bleeding(delta)
	if is_dead:
		return
	global_position.x += direction * movement_speed * delta
	if (global_position.x - magic.global_position.x) * direction > leave_distance:
		queue_free()
	elif _cooldown <= 0 and not magic.is_dead and hurtbox.overlaps_body(magic):
		_cooldown = damage_interval
		magic.take_damage(damage * damage_scale)
