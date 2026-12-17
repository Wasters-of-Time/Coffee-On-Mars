extends CharacterBody3D

# Movement related speeds
@export var SPEED = 5.0               # Horizontal walking speed in meters per second
@export var GRAVITY = 9.8             # Downward acceleration applied while airborne

# Mouse sensitivity
@export var TILT_SENSITIVITY = 0.002  # Scales mouse movement into rotation radians

# Head bob
@export var BOB_FREQUENCY = 2.4       # Controls how quickly the camera bobs up and down
@export var BOB_AMPLITUDE = 0.06      # Controls the height (in meters) of each bob
@onready var camera = $Neck/Camera3D  # Grabs the Camera3D child under Neck once the scene loads
var t_bob = 0.0                       # Accumulates time/distance to drive the sine wave bob
var default_cam_y = 0.0               # Saves the camera's starting vertical position

@onready var neck = $Neck             # Grabs the Neck node so pitch (looking up/down) stays separate

# Mouse Capture
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # Hides cursor and locks it to center for FPS look
	# Head bob
	default_cam_y = camera.position.y              # Records baseline camera height before bobbing starts

# Camera movement
func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * TILT_SENSITIVITY)          # Turns body left/right (yaw)
		neck.rotate_x(-event.relative.y * TILT_SENSITIVITY)     # Tilts neck up/down (pitch)
		neck.rotation.x = clamp(neck.rotation.x, deg_to_rad(-80), deg_to_rad(80))  # Prevents flipping upside down

# Movement
func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= GRAVITY * delta  # Pulls you to the ground if you're not on it
	
	%TextureRect.hide()
	if %SeeCast.is_colliding():
		var target = %SeeCast.get_collider()
		if target.has_method("interact"):
			%TextureRect.show()
			if Input.is_action_just_pressed("Interact"):
				target.interact()
	

	var input_dir = Input.get_vector("Left", "Right", "Forward", "Backward")  # Reads 2D movement input
	var direction = Vector3(input_dir.x, 0, input_dir.y)                    # Maps 2D input onto X/Z plane
	direction = (transform.basis * direction).normalized()                  # Aligns movement with facing direction
	if direction != Vector3.ZERO:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = 0
		velocity.z = 0

	# HeadBob
	var new_y = default_cam_y  # Starts with baseline camera height
	if is_on_floor() and direction != Vector3.ZERO:
		t_bob += delta * velocity.length()  # Advances bob cycle while moving on ground
		new_y = default_cam_y + sin(t_bob * BOB_FREQUENCY) * BOB_AMPLITUDE  # Smooth wave offset
	else:
		t_bob = 0.0  # Resets cycle when idle or airborne
	camera.position.y = new_y
	move_and_slide()  # Moves CharacterBody3D using velocity and resolves collisions
