class_name UserInterface
extends CanvasLayer

signal restart_requested

@onready var hud: HUD = $HUD
@onready var game_over_screen: GameOverScreen = $GameOverScreen


func _ready() -> void:
	game_over_screen.restart_requested.connect(restart_requested.emit)


func connect_player(player: Player) -> void:
	hud.connect_player(player)


func show_game_over() -> void:
	hud.hide()
	game_over_screen.show()
	


func hide_game_over() -> void:
	game_over_screen.hide()
	hud.show()
