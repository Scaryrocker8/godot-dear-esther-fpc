extends CharacterBody3D
class_name Player

@export_group("Player Movement")
@export var speed: float = 2.0 # m/s
@export var acceleration: float = 12.0 # m/s^2
@export_group("Camera Sensitivity")
@export var camera_sensitivity: float = 2.0
@export_group("Headbob")
@export var bob_frequency: float = 5.0
@export var bob_amplitude: float = 0.01
@export_group("Footsteps")
@export var footsteps_player: AudioStreamPlayer
@export var footstep_sounds: Array[AudioStreamWAV]
@export var min_footstep_volume: float = -12.0
@export var max_footstep_volume: float = -10.0
@export var min_footstep_pitch: float = 0.8
@export var max_footstep_pitch: float = 1.2
@export_group("Camera Zoom")
@export var base_fov: float = 75.0
@export var zoom_fov: float = 45.0
@export var zoom_lerp_speed: float = 5.0
@export_group("Out of Bounds Settings")
@export var out_of_bounds_y_threshold: float = -100.0

var move_direction: Vector2
var look_direction: Vector2
var walk_velocity: Vector3
var gravity_velocity: Vector3
var mouse_captured: bool = true
var time_bob: float
var can_play_footstep: bool

@onready var spawn_position: Vector3 = position
@onready var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@onready var camera: Camera3D = $Camera
@onready var camera_height: float = camera.transform.origin.y
@onready var footstep_threshold: float = camera_height - bob_amplitude + 0.01

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		look_direction = event.relative * 0.001
		if mouse_captured: _rotate_camera()

func _physics_process(delta: float) -> void:
	if mouse_captured: _handle_joypad_camera_rotation(delta)
	velocity = _walk(delta) + _gravity(delta)
	_headbob(delta)
	_zoom(delta)
	_check_out_of_bounds()
	move_and_slide()

#region Main Controller Functions

func _rotate_camera(sensitivity_modulation: float = 1.0) -> void:
	camera.rotation.y -= look_direction.x * camera_sensitivity * sensitivity_modulation
	camera.rotation.x = clamp(camera.rotation.x - look_direction.y * camera_sensitivity * sensitivity_modulation, -1.5, 1.5)

func _handle_joypad_camera_rotation(delta: float, sens_mod: float = 1.0) -> void:
	var joypad_direction: Vector2 = Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if joypad_direction.length() > 0:
		look_direction += joypad_direction * delta
		_rotate_camera(sens_mod)
		look_direction = Vector2.ZERO

func _walk(delta: float) -> Vector3:
	move_direction = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var _forward: Vector3 = camera.global_transform.basis * Vector3(move_direction.x, 0, move_direction.y)
	var walk_direction: Vector3 = Vector3(_forward.x, 0, _forward.z).normalized()
	walk_velocity = walk_velocity.move_toward(walk_direction * speed * move_direction.length(), acceleration * delta)
	return walk_velocity

func _gravity(delta: float) -> Vector3:
	gravity_velocity = Vector3.ZERO if is_on_floor() else gravity_velocity.move_toward(Vector3(0, velocity.y - gravity, 0), gravity * delta)
	return gravity_velocity

func _headbob(time: float) -> void:
	time_bob += time * velocity.length() * float(is_on_floor())
	camera.transform.origin = _calculate_headbob(time_bob)

func _calculate_headbob(time: float) -> Vector3:
	var position: Vector3
	position.y = sin(time * bob_frequency) * bob_amplitude + camera_height
	position.x = cos(time * bob_frequency / 2) * bob_amplitude

	# NOTE - idk why footstep playing logic has to be in here to work. It just does.
	if position.y < footstep_threshold and can_play_footstep:
		_play_footstep()
		can_play_footstep = false

	if position.y > footstep_threshold:
		can_play_footstep = true

	return position

func _play_footstep() -> void:
	footsteps_player.stream = footstep_sounds.pick_random()
	footsteps_player.volume_db = randf_range(min_footstep_volume, max_footstep_volume)
	footsteps_player.pitch_scale - randf_range(min_footstep_pitch, max_footstep_pitch)
	footsteps_player.play()

func _zoom(time: float) -> void:
	var target_fov: float = base_fov
	if Input.is_action_pressed("zoom"):
		target_fov = zoom_fov
	
	camera.fov = lerp(camera.fov, target_fov, time * zoom_lerp_speed)

func _check_out_of_bounds() -> void:
	if position.y < -100:
		position = spawn_position

#endregion
