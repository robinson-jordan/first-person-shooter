extends Node

const GAME_SCENE: PackedScene = preload("res://core/game.tscn")

var _game: Game
var _game_over: bool

@onready var user_interface: UserInterface = $UserInterface


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	user_interface.restart_requested.connect(_on_restart_requested)
	_start_game()


func _unhandled_input(event: InputEvent) -> void:
	if _game_over:
		return
		
	if event.is_action_pressed("ui_cancel"):
		_pause_game(not get_tree().paused)


func _pause_game(pause: bool) -> void:
	if pause:
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _start_game() -> void:
	_game_over = false
	
	if _game:
		_game.queue_free()
	
	_game = GAME_SCENE.instantiate()
	add_child(_game)
	
	_pause_game(false)
	
	_game.game_over.connect(_on_game_over)


func _on_game_over() -> void:
	_game_over = true
	_pause_game(true)
	user_interface.show_game_over()


func _on_restart_requested() -> void:
	user_interface.hide_game_over()
	_start_game()
