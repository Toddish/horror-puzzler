class_name Player
extends CharacterBody3D

@export_group("Movement")
@export var walk_speed := 3.0
@export var sprint_speed := 5.0
@export var jump_velocity := 3.6

@export_group("Look")
@export_range(0.0005, 0.01, 0.0005) var mouse_sensitivity := 0.002
@export_range(0.0, 90.0, 0.1, "radians_as_degrees") var max_pitch := deg_to_rad(85.0)

@export_group("Misc")
@export var interactor: Interactor

@onready var head: Node3D = $Head
@onready var inventory: Inventory = $Inventory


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
