extends CharacterBody3D

# Movement speed in metres per second
const SPEED = 8.0
# Jump height
const JUMP_VELOCITY = 4.5
# How sensitive the mouse is for looking around
const MOUSE_SENSITIVITY = 0.002

# Gets the gravity value from Godot's project settings
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

# @onready means: find this node when the scene starts
# $Camera3D means: the child node named Camera3D
@onready var camera := $Camera3D


func _ready() -> void:
	# Lock the mouse cursor inside the game window
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _input(event: InputEvent) -> void:
	# This runs every time the player does anything (mouse move, key press, etc.)
	if event is InputEventMouseMotion:
		# Moving mouse left/right rotates the whole player left/right
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		# Moving mouse up/down tilts only the camera up/down
		camera.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
		# Clamp stops you from rotating the camera past straight up or down
		camera.rotation.x = clamp(camera.rotation.x, -PI / 2, PI / 2)


func _physics_process(delta: float) -> void:
	# delta is the time since the last frame — keeps movement smooth

	# Apply gravity when not on the floor
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Jump when spacebar is pressed and on the floor
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Read WASD keys as a direction (returns a Vector2: left/right, forward/back)
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	# Convert that 2D input into 3D world-space movement
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		# Move in that direction at SPEED
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		# Slowly decelerate to a stop when no key is held
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	# Actually move the body and handle any collisions
	move_and_slide()
