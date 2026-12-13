class_name Hurtbox
extends Area3D

signal health_depleted

@export var max_health: int = 100

@onready var _health: int = max_health


func take_damage(damage: int) -> void:
	if _health <= 0:
		return
	
	_health = max(0, _health - damage)
	
	if _health == 0:
		health_depleted.emit()
	
	print(_health)
