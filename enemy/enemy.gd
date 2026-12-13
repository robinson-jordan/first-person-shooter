class_name Enemy
extends CharacterBody3D

@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	hurtbox.health_depleted.connect(_on_health_depleted)


func _on_health_depleted() -> void:
	queue_free()
