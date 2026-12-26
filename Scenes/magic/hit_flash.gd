class_name HitFlash
extends RefCounted
## Flashes a sprite a solid color for a moment.

const SHADER = preload("res://Scenes/magic/flash.gdshader")
const DURATION = 0.12

var _material := ShaderMaterial.new()
var _sprite: CanvasItem
var _tween: Tween


func _init(sprite: CanvasItem, color: Color) -> void:
	_sprite = sprite
	_material.shader = SHADER
	_material.set_shader_parameter("flash_color", color)
	_material.set_shader_parameter("amount", 0.0)
	sprite.material = _material


func play() -> void:
	if _tween:
		_tween.kill()
	_material.set_shader_parameter("amount", 1.0)
	_tween = _sprite.create_tween()
	_tween.tween_interval(DURATION)
	_tween.tween_callback(_material.set_shader_parameter.bind("amount", 0.0))
