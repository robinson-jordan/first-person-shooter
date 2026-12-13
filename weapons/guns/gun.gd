class_name Gun
extends Node3D

const FIRE_ANIMATION: StringName = &"fire"

@export_group("Gun Data")
@export var damage: int = 10
@export var max_range: float = 1000.0

@export_group("Model Data")
@export var animation_player: AnimationPlayer
@export var grip_marker: Marker3D


func fire() -> bool:
	if not animation_player:
		return false
	
	if animation_player.is_playing():
		# Only fire when the gun is ready.
		return false
	
	animation_player.play(FIRE_ANIMATION)
	return true
