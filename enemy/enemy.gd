class_name Enemy
extends CharacterBody3D

const MOVE_SPEED: float = 3.0
const ATTACK_RANGE: float = 1.5
const ATTACK_COOLDOWN: float = 1.0
const ATTACK_DAMAGE: int = 1

@export var target: Player

var _cooldown_remaining: float = 0.0

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var zombie_model: Node3D = $zombie
@onready var animation_player: AnimationPlayer = $zombie/AnimationPlayer


func _ready() -> void:
	hurtbox.health_depleted.connect(_on_health_depleted)
	animation_player.play("walk")
	animation_player.seek(
		randf_range(0.0, animation_player.current_animation_length),
		true
	)


func _physics_process(delta: float) -> void:
	_cooldown_remaining = maxf(_cooldown_remaining - delta, 0.0)
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if not target:
		return
	
	var offset: Vector3 = target.global_position - global_position
	offset.y = 0.0
	
	var distance: float = offset.length()
	var direction: Vector3 = offset.normalized()
	
	zombie_model.rotation.y = atan2(offset.x, offset.z)
	
	if distance > ATTACK_RANGE:
		# Chase
		velocity.x = direction.x * MOVE_SPEED
		velocity.z = direction.z * MOVE_SPEED
	else:
		# Attack
		velocity.x = 0.0
		velocity.z = 0.0
		
		if _cooldown_remaining == 0.0:
			target.hurtbox.take_damage(ATTACK_DAMAGE)
			_cooldown_remaining = ATTACK_COOLDOWN
	
	move_and_slide()


func _on_health_depleted() -> void:
	queue_free()
