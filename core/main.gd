extends Node

const GAME_SCENE: PackedScene = preload("res://core/game.tscn")

var _game: Game = null
var _game_over: bool = false

@onready var _user_interface: UserInterface = $UserInterface


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_user_interface.restart_requested.connect(_on_restart_requested)
	_start_game()


func _unhandled_input(event: InputEvent) -> void:
	if _game_over:
		return
	
	# Allow the user to pause the game.
	if event.is_action_pressed("ui_cancel"):
		_pause_game(not get_tree().paused)


func _start_game() -> void:
	if _game:
		_game.queue_free()
		await _game.tree_exited
	
	_game = GAME_SCENE.instantiate()
	add_child(_game)
	
	_user_interface.connect_player(_game.player)
	_game.game_over.connect(_on_game_over)


func _pause_game(pause: bool) -> void:
	if pause:
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_game_over() -> void:
	_game_over = true
	_pause_game(true)
	_user_interface.show_game_over()


func _on_restart_requested() -> void:
	_game_over = false
	_user_interface.hide_game_over()
	_pause_game(false)
	_start_game()
