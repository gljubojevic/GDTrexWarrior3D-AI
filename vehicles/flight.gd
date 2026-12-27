extends CharacterBody3D

signal flight_reset
signal obstacle_hit(closing_speed: float)

enum View { CHASE, FIRST_PERSON, COCKPIT }

@export var top_speed := 220.0 / 3.6
@export var acceleration := 30.0
@export var coast_drag := 9.0
@export_range(0, 1) var turn_grip := 0.55
@export_range(0, 1) var restitution := 0.52
@export var jump_speed := 17.0
@export var fall_acceleration := 36.0
@export var braking := 85.0
@export var turn_rate := 145.0
@export_range(1, 2, 0.05) var high_speed_turn_multiplier := 1.4
@export var mouse_sensitivity := 0.0029
@export var chase_offset := Vector3(0, 2.65, 5.85)

@export_group("Camera bank")
@export_range(0, 25, 0.5, "suffix:°") var first_person_bank := 8.0
@export_range(0, 25, 0.5, "suffix:°") var cockpit_bank := 13.0
@export_range(1, 20, 0.5) var bank_response := 7.0
@export_range(1, 25, 0.5) var level_response := 14.0

@onready var hull: Node3D = $Hull
@onready var camera: Camera3D = $Camera
@onready var spawn := transform
var view := View.CHASE
var mouse_turn := 0.0
var turn_bank := 0.0
var thrust_load := 0.0
var chase_fraction := 1.0
var clearance := PhysicsShapeQueryParameters3D.new()


func _ready() -> void:
	var probe := SphereShape3D.new()
	probe.radius = 1.05
	clearance.shape = probe
	# Only solid obstacles should retract the camera during a close drone pass.
	clearance.collision_mask = collision_mask
	camera.position = chase_offset


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_view"):
		view = (view + 1) % View.size() as View
	if event.is_action_pressed("reset_flight"):
		transform = spawn
		velocity = Vector3.ZERO
		hull.rotation = Vector3.ZERO
		mouse_turn = 0
		turn_bank = 0.0
		thrust_load = 0.0
		chase_fraction = 1.0
		flight_reset.emit()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_turn += event.screen_relative.x * mouse_sensitivity


func steering_scale(speed: float) -> float:
	var blend := smoothstep(0.3, 1.0, speed / maxf(top_speed, 0.01))
	return lerpf(1.0, high_speed_turn_multiplier, blend)


func _physics_process(delta: float) -> void:
	var planar := Vector3(velocity.x, 0, velocity.z)
	var boost := steering_scale(planar.length())
	var steering := Input.get_axis("yaw_left", "yaw_right")
	var yaw := (steering * deg_to_rad(turn_rate) * delta + mouse_turn) * boost
	mouse_turn = 0.0
	rotate_y(-yaw)
	var stick := Input.get_vector("strafe_left", "strafe_right", "thrust", "reverse")
	var braking_now := Input.is_action_pressed("brake")
	thrust_load = 0.0 if braking_now else stick.length()
	if braking_now:
		planar = planar.move_toward(Vector3.ZERO, braking * delta)
	elif stick.is_zero_approx():
		planar = planar.move_toward(Vector3.ZERO, coast_drag * delta)
	else:
		if stick.y < 0:
			# Redirect more thrust at speed so the path follows the faster yaw.
			planar = planar.rotated(Vector3.UP, -yaw * minf(turn_grip * boost, 1.0))
		var target := basis * Vector3(stick.x * 0.8, 0, stick.y) * top_speed
		planar = planar.move_toward(target, acceleration * delta)

	# The collider extends below the hull to maintain hover clearance on any deck.
	var climb := velocity.y - fall_acceleration * delta
	if is_on_floor() and Input.is_action_just_pressed("hop"):
		climb = jump_speed
	var incoming := planar + Vector3.UP * climb
	velocity = incoming
	move_and_slide()
	if is_on_wall() or is_on_ceiling():
		var closing := 0.0
		for i in get_slide_collision_count():
			var normal := get_slide_collision(i).get_normal()
			if normal.dot(up_direction) < cos(floor_max_angle):
				closing = maxf(closing, -incoming.dot(normal))
		if closing > 0.0:
			obstacle_hit.emit(closing)
	if is_on_wall():
		rebound(planar)
	var lean := clampf(stick.x * 0.22 + yaw / delta * 0.13, -0.4, 0.4)
	# Follow the grade visually while leaving yaw, aim and collision level.
	var pitch := 0.0
	if is_on_floor():
		pitch = asin(clampf(get_floor_normal().dot(-basis.z), -0.25, 0.25))
	hull.rotation.x = lerpf(hull.rotation.x, -pitch * 0.65, 1.0 - exp(-10.0 * delta))
	var hull_response := level_response if is_zero_approx(lean) else 6.0
	hull.rotation.z = lerpf(hull.rotation.z, -lean, 1.0 - exp(-hull_response * delta))
	# Keep a shared turn signal so changing views mid-turn retains the bank.
	var full_turn := deg_to_rad(maxf(turn_rate, 1.0)) * delta * boost
	var target_bank := clampf(-yaw / full_turn, -1.0, 1.0)
	var response := level_response if is_zero_approx(target_bank) else bank_response
	turn_bank = lerpf(turn_bank, target_bank, 1.0 - exp(-response * delta))
	update_camera(delta)


func rebound(incoming: Vector3) -> void:
	# Reflect the closing speed only. Keep tangential momentum on glancing hits.
	for i in get_slide_collision_count():
		var normal := get_slide_collision(i).get_normal()
		if absf(normal.y) > 0.5:
			continue
		normal.y = 0
		normal = normal.normalized()
		var closing := -incoming.dot(normal)
		if closing > 0:
			var kick := closing * restitution if closing > 2.0 else 0.0
			incoming += normal * (closing + kick)
	velocity.x = incoming.x
	velocity.z = incoming.z


func update_camera(delta: float) -> void:
	hull.visible = view == View.CHASE
	if view != View.CHASE:
		camera.position = Vector3(0, 0.65, -0.55)
		var degrees := cockpit_bank if view == View.COCKPIT else first_person_bank
		camera.rotation = Vector3(0, 0, deg_to_rad(degrees) * turn_bank)
		camera.fov = 70.0
		return

	# Check overhead clearance first so a hop under a lintel cannot put the
	# start of the rearward sweep inside the ceiling.
	var space := get_world_3d().direct_space_state
	clearance.transform = Transform3D(Basis.IDENTITY, global_position)
	clearance.motion = Vector3.UP * chase_offset.y
	var pivot := clearance.motion * space.cast_motion(clearance)[0]
	var boom := Vector3.BACK * chase_offset.z
	clearance.transform = Transform3D(Basis.IDENTITY, to_global(pivot))
	clearance.motion = global_basis * boom
	var safe := space.cast_motion(clearance)[0]
	chase_fraction = minf(safe, chase_fraction + delta * 3.0)
	camera.position = pivot + boom * chase_fraction
	var close := 1.0 - smoothstep(0.45, 0.97, chase_fraction)
	camera.fov = 70.0 + 26.0 * close
	var pitch := -atan2(pivot.y, camera.position.z) + 0.165 * (1.0 - close)
	camera.rotation = Vector3(pitch, 0, 0)
