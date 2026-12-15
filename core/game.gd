class_name Game
extends Node

signal game_over

const ENEMY_SCENE: PackedScene = preload("res://enemy/enemy.tscn")

@export var player: Player

var _spawn_markers: Array[Marker3D] = []

@onready var _enemy_container: Node = $Enemies
@onready var _spawn_timer: Timer = $SpawnTimer

func _ready() -> void:
	assert(player, "Player must be assigned.")
	player.died.connect(game_over.emit)
	_get_spawn_markers()
	_spawn_timer.timeout.connect(_spawn_enemy)


func _get_spawn_markers() -> void:
	_spawn_markers.clear()
	
	for node: Node in get_tree().get_nodes_in_group("spawn_markers"):
		assert(
				node is Marker3D,
				"spawn_markers group must only contain Marker3D nodes."
		)
		
		_spawn_markers.append(node)
	
	assert(not _spawn_markers.is_empty(), "No spawn markers found.")


func _spawn_enemy() -> void:
	var enemy: Enemy = ENEMY_SCENE.instantiate()
	_enemy_container.add_child(enemy)
	
	var spawn_marker: Marker3D = _spawn_markers.pick_random()
	enemy.global_position = spawn_marker.global_position
	
	enemy.target = player
