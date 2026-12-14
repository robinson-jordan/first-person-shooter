class_name Game
extends Node

signal game_over

@export var player: Player


func _ready() -> void:
	assert(player, "Player must be assigned.")
	player.died.connect(game_over.emit)
