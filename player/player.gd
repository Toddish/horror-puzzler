class_name Player
extends CharacterBody3D

@export_group("Movement")
@export var walk_speed := 3.0
@export var sprint_speed := 5.0
@export var crouch_speed := 1.5
@export var jump_velocity := 3.6

@export_group("Head bob")
@export var bob_height := 0.02
@export var bob_sway := 0.01
@export var step_length := 1.5
# The speed to go from 0 to bob and back when the bob starts/ends
@export var bob_transition_speed := 6.0

@export_group("Crouch")
@export var crouch_height := 1.1
@export var crouch_transition_speed := 2.8

@export_group("Look")
@export_range(0.0005, 0.01, 0.0005) var mouse_sensitivity := 0.002
@export_range(0.0, 90.0, 0.1, "radians_as_degrees") var max_pitch := deg_to_rad(85.0)

@export_group("Misc")
@export var interactor: Interactor

var _bob_phase := 0.0
var _bob_strength := 0.0
var _is_crouching := false
# This is for if the player is under something, and can't stand up
var _wants_to_crouch := false

@onready var head: Node3D = $Head
@onready var inventory: Inventory = $Inventory
@onready var _camera: Camera3D = $Head/Camera3D
@onready var _body_collision_shape: CollisionShape3D = $CollisionShape3D
# This is needed for types, as using _body_collision_shape.shape.height
# loses the shape type for some reason
@onready var _capsule: CapsuleShape3D = _body_collision_shape.shape
@onready var _standing_height: float = _capsule.height
@onready var _standing_head_height := head.position.y


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	_update_crouch(delta)

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed(&"jump") and is_on_floor():
		velocity.y = jump_velocity

	var speed := sprint_speed if Input.is_action_pressed(&"sprint") else walk_speed

	var input_dir := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()
	_update_head_bob(delta)


func _unhandled_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion

	if motion:
		_look(motion.screen_relative)
	elif event.is_action_pressed(&"interact"):
		interactor.interact(self)
	elif event.is_action_pressed(&"ui_cancel"):
		Input.mouse_mode = (
			Input.MOUSE_MODE_CAPTURED
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED
			else Input.MOUSE_MODE_VISIBLE
		)


func _look(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	head.rotation.x = clampf(
		head.rotation.x - relative.y * mouse_sensitivity, -max_pitch, max_pitch
	)


func _update_head_bob(delta: float) -> void:
	var speed := Vector2(velocity.x, velocity.z).length()
	var strength := 0.0

	if is_on_floor():
		# Strength is 1 at walk speed, and slower/faster when crouching/running. 0 at stationary
		strength = speed / walk_speed

	_bob_strength = move_toward(_bob_strength, strength, bob_transition_speed * delta)
	_bob_phase = wrapf(_bob_phase + (speed * delta / step_length) * PI, 0.0, TAU)
	var offset := Vector3(sin(_bob_phase) * bob_sway, sin(_bob_phase * 2.0) * bob_height, 0.0)
	_camera.position = offset * _bob_strength


func _update_crouch(delta) -> void:
	if Input.is_action_pressed(&"crouch"):
		print("Crouch")
		_wants_to_crouch = true
	else:
		print("No crouch")
		_wants_to_crouch = false

	if _wants_to_crouch:
		_set_crouching(true)
	else:
		_try_to_stand()

	var head_height := _standing_head_height
	if _is_crouching:
		head_height -= _standing_head_height - crouch_height
	head.position.y = move_toward(head.position.y, head_height, crouch_transition_speed * delta)


func _set_crouching(value: bool) -> void:
	if value == _is_crouching:
		return

	_is_crouching = value
	_capsule.height = crouch_height if value else _standing_height
	# Centered on the capusle, so reset y it stays on the floor
	_body_collision_shape.position.y = _capsule.height * 0.5


func _try_to_stand() -> bool:
	if _is_crouching:
		var rise := Vector3.UP * (_standing_height - crouch_height)
		if test_move(global_transform, rise):
			return false
		_set_crouching(false)
	return true
