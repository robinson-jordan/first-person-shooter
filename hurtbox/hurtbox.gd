class_name Hurtbox
extends Area3D

signal health_changed(health: int, max_health: int)
signal health_depleted

@export var max_health: int = 100

@onready var health: int = max_health


func take_damage(damage: int) -> void:
	if health <= 0:
		return
	
	health = max(0, health - damage)
	
	health_changed.emit(health, max_health)
	
	if health == 0:
		health_depleted.emit()
