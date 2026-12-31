extends Control

# tells main.gd to update the HUD without this script knowing about global goals.
signal minigame_finished

# stuff in the inspector
@export var required_hits: int = 3           # How many hits win this minigame.
@export var speed_deg_per_sec: float = 180.0 # How fast the needle orbits (degrees/sec).
@export var hit_tolerance_deg: float = 22.0  # Forgiveness window (+/- degrees) on a hit.

# referancing stuff in the tree
@onready var zone_pivot: Control = $ZonePivot
@onready var needle_pivot: Control = $NeedlePivot
@onready var hit_label: Label = $HitLabel
@onready var spacebar_icon: TextureRect = $Spacebarkey # Adjust path if named differently.

# swappable textures
@export var ring_texture: Texture2D
@export var target_zone_texture: Texture2D
@export var needle_texture: Texture2D
@export var spacebar_texture: Texture2D

@onready var ring_rect: TextureRect = $Ring
@onready var target_zone_rect: TextureRect = $ZonePivot/TargetZone
@onready var needle_rect: TextureRect = $NeedlePivot/Needle

# difficulty / reversal tuning
@export var reverse_on_hit: bool = true
@export var speed_ramp_per_hit: float = 25.0     # How much speed increases on a hit
@export var speed_drop_per_miss: float = 20.0    # How much speed drops on a miss
@export var min_speed_deg_per_sec: float = 90.0  # minimum speed the needle can be
@export var max_speed_deg_per_sec: float = 420.0 # max speed the needle can be

# active informatio/status of minigame
var current_hits: int = 0   # Tracks progress toward required_hits.
var is_active: bool = false # Guards _process and _input while hidden/inactive.
var direction: int = 1      # 1 = clockwise, -1 = counter-clockwise.
var _base_speed_cache: float = 180.0 # Preserves starting speed across replays.

# spacebar tween state (similar to spam mg)
var press_tween: Tween
var base_scale: Vector2 = Vector2.ONE

func _ready() -> void:
	_apply_art_assets()
	if spacebar_icon != null:
		base_scale = spacebar_icon.scale
		spacebar_icon.pivot_offset = spacebar_icon.size * 0.5
	hide() # Keep hidden until active
	_update_hit_label() # Shows the 0/3

func _apply_art_assets() -> void: #doesnt kill the game if it cant find an asset
	if ring_texture != null and ring_rect != null:
		ring_rect.texture = ring_texture
	if target_zone_texture != null and target_zone_rect != null:
		target_zone_rect.texture = target_zone_texture
	if needle_texture != null and needle_rect != null:
		needle_rect.texture = needle_texture
	if spacebar_texture != null and spacebar_icon != null:
		spacebar_icon.texture = spacebar_texture

# Call this to begin a round args let later levels scale difficulty
# without breaking start_minigame().
func start_minigame(
	hits_needed: int = required_hits,
	base_speed: float = speed_deg_per_sec,
	tolerance_deg: float = hit_tolerance_deg
) -> void:
	_apply_art_assets()
	required_hits = hits_needed
	_base_speed_cache = clampf(base_speed, min_speed_deg_per_sec, max_speed_deg_per_sec)
	speed_deg_per_sec = _base_speed_cache
	hit_tolerance_deg = tolerance_deg

	current_hits = 0
	direction = 1
	needle_pivot.rotation_degrees = 0.0 # Start the needle at 0 deg.
	_pick_new_zone_angle() # Place the target arc in a new spot.
	_update_hit_label()

	if spacebar_icon != null:
		spacebar_icon.scale = base_scale

	is_active = true
	show()

# runs every frame
func _process(delta: float) -> void:
	if not is_active:
		return # Don't spin while hidden or finished.

	# Advance the needle pivot smoothly regardless of frame rate.
	needle_pivot.rotation_degrees = fposmod(
		needle_pivot.rotation_degrees + speed_deg_per_sec * direction * delta,
		360.0
	)

# Moves the target zone to a random spot around the circle.
func _pick_new_zone_angle() -> void:
	zone_pivot.rotation_degrees = randf_range(0.0, 360.0)

# Keeps the on-screen hit counter synced (e.g. "0/3").
func _update_hit_label() -> void:
	hit_label.text = str(current_hits) + "/" + str(required_hits)

# Listens for input even if child controls don't have keyboard focus.
func _input(event: InputEvent) -> void:
	if not is_active:
		return # Ignore presses while the minigame isn't running.

	# Only react to Spacebar press
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_play_press_anim()
		_check_hit()
		accept_event() # Prevents Space from accidentally triggering other UI/actions.

func _play_press_anim() -> void:
	if spacebar_icon == null:
		return
	if press_tween and press_tween.is_valid():
		press_tween.kill()
	press_tween = create_tween()
	press_tween.tween_property(spacebar_icon, "scale", base_scale * 0.85, 0.05)
	press_tween.tween_property(spacebar_icon, "scale", base_scale, 0.08)

# Measures shortest angular distance across the 360.
func _check_hit() -> void:
	var needle_angle := fposmod(needle_pivot.rotation_degrees, 360.0)
	var zone_angle := fposmod(zone_pivot.rotation_degrees, 360.0)

	# wrapf maps the difference into [-180, 180], so 359 deg vs 1 deg is 2 deg apart.
	var angle_diff := absf(wrapf(needle_angle - zone_angle, -180.0, 180.0))

	if angle_diff <= hit_tolerance_deg:
		_on_hit()
	else:
		_on_miss()

func _on_hit() -> void:
	current_hits += 1
	_update_hit_label()

	# Check win condition first so it doesnt spawn an unused next zone.
	if current_hits >= required_hits:
		is_active = false
		hide()
		minigame_finished.emit()
		return

	# Escalate tension and optionally flip orbit direction for the next target.
	speed_deg_per_sec = clampf(
		speed_deg_per_sec + speed_ramp_per_hit,
		min_speed_deg_per_sec,
		max_speed_deg_per_sec
	)
	if reverse_on_hit:
		direction *= -1
	_pick_new_zone_angle()

func _on_miss() -> void:
	# Forgiving default for demo: ease the speed back down to the floor.
	speed_deg_per_sec = clampf(
		speed_deg_per_sec - speed_drop_per_miss,
		min_speed_deg_per_sec,
		max_speed_deg_per_sec
	)
