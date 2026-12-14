class_name Player
extends CharacterBody3D

signal died
signal enemy_hit

const WORLD_PHYSICS_LAYER: int = 1 << 0 # Layer 1
const HURTBOX_PHYSICS_LAYER: int = 1 << 2 # Layer 3

const MOUSE_SENSITIVITY: float = 0.002
const MIN_CAMERA_PITCH: float = deg_to_rad(-85.0)
const MAX_CAMERA_PITCH: float = deg_to_rad(85.0)

const MOVE_SPEED: float = 5.0
const JUMP_VELOCITY: float = 4.5

@export var equipped_gun: Gun

@onready var yaw_pivot: Node3D = $YawPivot
@onready var pitch_pivot: Node3D = $YawPivot/PitchPivot
@onready var camera: Camera3D = $YawPivot/PitchPivot/Camera3D
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	# Emit died when health depleted.
	hurtbox.health_depleted.connect(died.emit)


func _unhandled_input(event: InputEvent) -> void:
	var mouse_motion := event as InputEventMouseMotion
	
	if mouse_motion:
		# screen_relative ensures mouse motion is unaffected by content scaling.
		_handle_look(mouse_motion.screen_relative * MOUSE_SENSITIVITY)


func _physics_process(delta: float) -> void:
	var jump_input: bool = Input.is_action_just_pressed("jump")
	var attack_input: bool = Input.is_action_just_pressed("attack")
	
	if equipped_gun and equipped_gun.full_auto:
		attack_input = Input.is_action_pressed("attack")
	
	var move_input: Vector2 = Input.get_vector(
			"move_left",
			"move_right",
			"move_backward",
			"move_forward"
	)
	
	_handle_gravity(delta)
	_handle_jump(jump_input)
	_handle_movement(move_input)
	_handle_attack(attack_input)
	move_and_slide()


func _handle_look(look_delta: Vector2) -> void:
	yaw_pivot.rotation.y = wrapf(yaw_pivot.rotation.y - look_delta.x, -PI, PI)
	
	pitch_pivot.rotation.x = clamp(
			pitch_pivot.rotation.x - look_delta.y,
			MIN_CAMERA_PITCH,
			MAX_CAMERA_PITCH
	)


func _handle_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta


func _handle_jump(jump_input: bool) -> void:
	if jump_input and is_on_floor():
		velocity.y = JUMP_VELOCITY


func _handle_movement(move_input: Vector2) -> void:
	if move_input.is_zero_approx():
		velocity.x = 0.0
		velocity.z = 0.0
		return
	
	# Movement is relative to the camera's world-space yaw direction.
	# CharacterBody3D rotation does not affect movement direction.
	var move_direction: Vector3 = (
			yaw_pivot.global_basis * Vector3(move_input.x, 0.0, -move_input.y)
	).normalized()
	
	velocity.x = move_direction.x * MOVE_SPEED
	velocity.z = move_direction.z * MOVE_SPEED


func _handle_attack(attack_input: bool) -> void:
	if not attack_input:
		return
	
	# Fire gun if one is equipped.
	if not equipped_gun or not equipped_gun.fire():
		return
	
	var hit_result: Dictionary = _perform_hitscan(equipped_gun.max_range)
	
	if hit_result.is_empty():
		return
	
	var hit_collider: Object = hit_result["collider"]
	var hit_hurtbox := hit_collider as Hurtbox
	
	if hit_hurtbox:
		hit_hurtbox.take_damage(equipped_gun.damage)
		enemy_hit.emit()


## Must be called from _physics_process() due to physics space query.
func _perform_hitscan(max_range: float) -> Dictionary:
	var space_state := get_world_3d().direct_space_state
	
	# The ray points forward from the center of the camera to the max range.
	var origin: Vector3 = camera.global_position
	var direction: Vector3 = -camera.global_basis.z
	var end: Vector3 = origin + direction * max_range
	
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_areas = true
	query.collision_mask = WORLD_PHYSICS_LAYER | HURTBOX_PHYSICS_LAYER
	query.exclude = [hurtbox]
	
	return space_state.intersect_ray(query)
