class_name UserInterface
extends CanvasLayer

signal restart_requested

@onready var game_over_screen: GameOverScreen = $GameOverScreen


func _ready() -> void:
	game_over_screen.restart_requested.connect(restart_requested.emit)


func show_game_over() -> void:
	game_over_screen.show()


func hide_game_over() -> void:
	game_over_screen.hide()
