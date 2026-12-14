class_name HUD
extends Control

const HITMARKER_DURATION: float = 0.1

var _hitmarker_time_remaining: float = 0.0

@onready var reticle: Label = $CenterContainer/Reticle
@onready var hitmarker: Label = $CenterContainer/HitMarker


func _process(delta: float) -> void:
	if _hitmarker_time_remaining <= 0.0:
		return
	
	_hitmarker_time_remaining = maxf(_hitmarker_time_remaining - delta, 0.0)
	
	if is_zero_approx(_hitmarker_time_remaining):
		reticle.show()
		hitmarker.hide()


func _on_enemy_hit() -> void:
	reticle.hide()
	hitmarker.show()
	_hitmarker_time_remaining = HITMARKER_DURATION
