class_name Player
extends CharacterBody3D

@export_group("Movement")
@export var walk_speed := 3.0
@export var sprint_speed := 5.0
@export var jump_velocity := 3.6

@export_group("Look")
@export_range(0.0005, 0.01, 0.0005) var mouse_sensitivity := 0.002
@export_range(0.0, 90.0, 0.1, "radians_as_degrees") var max_pitch := deg_to_rad(85.0)

@export_group("Head bob")
@export var bob_height := 0.02
@export var bob_sway := 0.01
@export var step_length := 1.5
# The speed to go from 0 bob to bob and back
@export var bob_fade_speed := 6.0

@export_group("Misc")
@export var interactor: Interactor

var _bob_phase := 0.0
var _bob_strength := 0.0

@onready var head: Node3D = $Head
@onready var inventory: Inventory = $Inventory
@onready var _camera: Camera3D = $Head/Camera3D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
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

	_bob_strength = move_toward(_bob_strength, strength, bob_fade_speed * delta)
	_bob_phase = wrapf(_bob_phase + (speed * delta / step_length) * PI, 0.0, TAU)
	var offset := Vector3(sin(_bob_phase) * bob_sway, sin(_bob_phase * 2.0) * bob_height, 0.0)
	_camera.position = offset * _bob_strength
