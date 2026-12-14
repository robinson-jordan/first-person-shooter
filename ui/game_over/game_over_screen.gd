class_name GameOverScreen
extends Control

signal restart_requested


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	
	if event.is_action_pressed("restart"):
		restart_requested.emit()
