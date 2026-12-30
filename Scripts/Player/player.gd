extends CharacterBody3D

# Movement related speeds
@export var WALK_SPEED = 5.0
@export var SPRINT_SPEED = 8.5
@export var GRAVITY = 9.8

# Mouse sensitivity
@export var TILT_SENSITIVITY = 0.002

# Head bob 
@export var BOB_FREQUENCY = 2.0 # How fast the bobbing cycle repeats
@export var BOB_AMPLITUDE = 0.04 # How far up and down the camera bounces
@onready var camera: Camera3D = $Neck/Camera3D # Referance to the camera
var t_bob = 0.0  # Timer to track where we are in the walking cycle
var default_cam_y = 0.0 # to store the camera's starting height

@onready var neck = $Neck # referance to the neck node

#Menu
@export var player_can_move = true

# Mouse Capture
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	#Head bob
	default_cam_y = camera.position.y

#Camera movement
func _unhandled_input(event):
	if player_can_move == false:
		return
	
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * TILT_SENSITIVITY)
		neck.rotate_x(-event.relative.y * TILT_SENSITIVITY)
		neck.rotation.x = clamp(neck.rotation.x, deg_to_rad(-80), deg_to_rad(80))
	
	# Dev Debug, Spawns "example_item" when E pressed. #Change Letter key to different letter??? -O
	# if event is InputEventKey:
	# 	if event.keycode == KEY_E && event.pressed:
	# 		var itemPos = camera.global_basis.z
	# 		ItemHandler.spawnItemObject("example_item", position - (itemPos * 2))

# Runs updates before the movement guard so E clears when menus/minigames open.
func _update_interact_prompt() -> void:
	# Hide E immediately whenever movement/input is locked for a minigame or menu.
	if not player_can_move:
		%TextureRect.hide()
		return

	# Reset every tick so looking away from a station clears the prompt.
	%TextureRect.hide()
	if %SeeCast.is_colliding():
		var target = %SeeCast.get_collider()
		# Null guard prevents errors if a collider was freed between physics ticks.
		if target != null and target.has_method("interact"):
			%TextureRect.show()
			if Input.is_action_just_pressed("Interact"):
				target.interact()
				# Re-check lock right after interacting so opening a minigame hides E on the same frame.
				if not player_can_move:
					%TextureRect.hide()

#Movement
func _physics_process(delta):
	_update_interact_prompt()
	if player_can_move == false:
		return
	
	if not is_on_floor():
		velocity.y -= GRAVITY * delta # Pulls you to the ground if you're not on it
		
		#Sprint
	var is_sprinting = Input.is_key_pressed(KEY_SHIFT) and is_on_floor()
	var current_speed = SPRINT_SPEED if is_sprinting else WALK_SPEED
		
	var input_dir = Input.get_vector("Left", "Right", "Forward", "Backward")
	var direction = Vector3(input_dir.x, 0, input_dir.y)
	direction = (transform.basis * direction).normalized()
	if direction != Vector3.ZERO:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = 0
		velocity.z = 0


	#Interaction with raycast     (BUG - IF STOPS LOOKING AT INTERACTABLE OBJECT AND KEEPS MOVING, E KEY UI DOES NOT DISSAPEAR)
	# Handled in _update_interact_prompt() above.

	
	#HeadBob
	var new_y = default_cam_y # y of the cam
	if is_on_floor() and direction != Vector3.ZERO:
		t_bob += delta * velocity.length()
		new_y = default_cam_y + sin(t_bob * BOB_FREQUENCY) * BOB_AMPLITUDE
	else:
		t_bob = 0.0
	camera.position.y = new_y
	move_and_slide()
