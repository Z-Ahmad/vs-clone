extends Node2D

@export var max_health: float = 100.0
var current_health: float

# Called when the node enters the scene tree for the first time.
func _ready():
	current_health = max_health  # Initialize current_health with max_health
	$TextureProgressBar.max_value = max_health
	$TextureProgressBar.value = current_health

func take_damage(damage: float) -> bool:
	current_health = max(current_health - damage, 0)
	$TextureProgressBar.value = current_health
	return current_health <= 0

func heal(amount: float) -> void:
	current_health = min(current_health + amount, max_health)
	$TextureProgressBar.value = current_health
