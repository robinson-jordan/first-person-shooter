class_name Gun
extends Node3D

@export var damage: int = 10
@export var max_range: float = 1000.0
@export var full_auto: bool = false
@export var grip_marker: Marker3D
@export var animation_player: AnimationPlayer


func fire() -> bool:
	if not animation_player:
		return false
	
	if animation_player.is_playing():
		# Only fire when the gun is ready.
		return false
	
	animation_player.play(&"fire")
	return true
