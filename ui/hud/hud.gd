class_name HUD
extends Control

const HITMARKER_DURATION: float = 0.1

var _hitmarker_time_remaining: float = 0.0

@onready var reticle: Label = $CenterContainer/Reticle
@onready var hitmarker: Label = $CenterContainer/HitMarker
@onready var healthbar: ProgressBar = $Healthbar


func _process(delta: float) -> void:
	if _hitmarker_time_remaining <= 0.0:
		return
	
	_hitmarker_time_remaining = maxf(_hitmarker_time_remaining - delta, 0.0)
	
	if _hitmarker_time_remaining == 0.0:
		reticle.show()
		hitmarker.hide()


func connect_player(player: Player) -> void:
	player.enemy_hit.connect(_on_enemy_hit)
	player.hurtbox.health_changed.connect(_on_player_health_changed)
	healthbar.max_value = player.hurtbox.max_health
	healthbar.value = player.hurtbox.health


func _on_enemy_hit() -> void:
	reticle.hide()
	hitmarker.show()
	_hitmarker_time_remaining = HITMARKER_DURATION


func _on_player_health_changed(health: int, max_health: int) -> void:
	healthbar.value = health
	healthbar.max_value = max_health
