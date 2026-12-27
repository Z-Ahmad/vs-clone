class_name Hitboxes
extends Node2D
## Draws the hitboxes of Magic, enemies and attacks. Turned on from the
## pause menu.

const MAGIC = Color(0.3, 1.0, 0.45)
const DANGER = Color(1.0, 0.25, 0.25)
const ATTACK = Color(1.0, 0.9, 0.2)

## Static so it survives a restart.
static var showing := false


func _process(_delta: float) -> void:
	visible = showing
	if showing:
		queue_redraw()


func _draw() -> void:
	for node: CollisionShape2D in get_parent().find_children("*", "CollisionShape2D", true, false):
		if node.disabled or not node.is_visible_in_tree():
			continue
		var color: Color
		if node.owner is MagicAttack:
			color = ATTACK
		elif node.owner is EnemyProjectile or node.owner.is_in_group("enemy"):
			color = DANGER
		elif node.owner.is_in_group("player"):
			color = MAGIC
		else:
			continue # pickups
		draw_set_transform_matrix(global_transform.affine_inverse() * node.global_transform)
		_draw_shape(node.shape, color)


func _draw_shape(shape: Shape2D, color: Color) -> void:
	var fill := Color(color, 0.25)
	if shape is CircleShape2D:
		draw_circle(Vector2.ZERO, shape.radius, fill)
		draw_arc(Vector2.ZERO, shape.radius, 0, TAU, 32, color, 1.0)
	elif shape is RectangleShape2D:
		draw_rect(shape.get_rect(), fill)
		draw_rect(shape.get_rect(), color, false, 1.0)
	else:
		shape.draw(get_canvas_item(), fill)
