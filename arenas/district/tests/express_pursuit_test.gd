extends SceneTree

# Replay the same full-speed turn at all four outer depots at 60 physics Hz.
const Duel = preload("res://combat/duel.gd")
const TURN_START := 44
const TURN_TICKS := 27
var duel: Duel
var failed := false


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		failed = true


func run() -> void:
	duel = preload("res://arenas/district/duel.tscn").instantiate()
	root.add_child(duel)
	current_scene = duel
	await physics_frame
	await physics_frame
	for side: int in [-1, 1]:
		for end: int in [-1, 1]:
			await fly_turn(side, end)
	await check_drone_clearance()
	quit(1 if failed else 0)


func fly_turn(side: int, end: int) -> void:
	var pilot := duel.craft
	var drone := duel.drone
	var reset := InputEventAction.new()
	reset.action = "reset_flight"
	reset.pressed = true
	pilot._unhandled_input(reset)
	pilot.position = Vector3(side * 78, 2.4, end * 55)
	pilot.rotation.y = PI if end > 0 else 0
	pilot.velocity = -pilot.basis.z * pilot.top_speed
	drone.position = Vector3(side * 78, 4.05, end * 15)
	var lost := -1
	var regained := -1
	var blocked_again := -1
	var max_range := 0.0
	var min_gap := INF
	var peak := 0.0
	var cross_slope := 0.0
	var min_camera := 1.0
	var depot := Rect2(50, 80, 14, 22)
	var space := duel.get_world_3d().direct_space_state
	for tick in 150:
		Input.action_press("thrust")
		if tick >= TURN_START and tick < TURN_START + TURN_TICKS:
			var boost := pilot.steering_scale(pilot.top_speed)
			pilot.mouse_turn = side * end * PI / (2 * TURN_TICKS * boost)
		# The craft moves before the duel runs pursue, then the drone moves.
		var eye := drone.position
		await physics_frame
		var ray := PhysicsRayQueryParameters3D.create(eye, pilot.position, 1)
		max_range = maxf(max_range, eye.distance_to(pilot.position))
		check(not pilot.is_on_wall() and pilot.is_on_floor(), "Lost road at %s" % pilot.position)
		peak = maxf(peak, pilot.position.y)
		cross_slope = maxf(cross_slope, absf(pilot.get_floor_normal().dot(pilot.basis.x)))
		min_camera = minf(min_camera, pilot.chase_fraction)
		var point := Vector2(absf(pilot.position.x), absf(pilot.position.z))
		min_gap = minf(min_gap, point.distance_to(point.clamp(depot.position, depot.end)))
		if not drone.sighted and lost < 0:
			lost = tick
			check(hits_depot(space.intersect_ray(ray), depot), "First obstruction should be the corner depot")
		elif drone.sighted and lost >= 0 and regained < 0:
			regained = tick
		elif not drone.sighted and regained >= 0 and blocked_again < 0:
			blocked_again = tick
			check(hits_depot(space.intersect_ray(ray), Rect2(0, 80, 18, 22)), "Expected cover from the center depot")
		check(duel.bolts.is_empty(), "Unexpected bolt at tick %d" % tick)
	Input.action_release("thrust")
	if side < 0 and end < 0:
		check(peak > 3.5 and cross_slope > 0.1, "Missed northwest bank")
	else:
		check(peak < 2.42 and cross_slope < 0.01, "Unexpected slope on a flat corner")
	check(min_camera > 0.99, "Chase camera retracted during turn")
	check(absf(pilot.position.y - 2.4) < 0.02, "Did not return to street level")
	check(lost >= TURN_START and regained > lost and blocked_again > regained,
		"Expected cover, a sight gap and renewed cover")
	check(max_range < 80, "Left firing range during cover check")
	check(drone.position.z * end > 70 and drone.position.x * side < 50, "Drone stalled before the depot")
	check(pilot.position.x * side < -15, "Craft did not complete the turn")
	print("Corner ", side, "/", end, " sight changes ", [lost, regained, blocked_again],
		" max range ", max_range, " min center-to-depot gap ", min_gap,
		" peak ", peak, " cross slope (deg) ", rad_to_deg(asin(cross_slope)),
		" min camera fraction ", min_camera, " finish ", pilot.position, " drone ", drone.position)


func hits_depot(hit: Dictionary, bounds: Rect2) -> bool:
	if hit.is_empty():
		return false
	var point: Vector3 = hit.position
	return bounds.grow(0.01).has_point(Vector2(absf(point.x), absf(point.z)))


func check_drone_clearance() -> void:
	# The normal pursuit cuts inside the depot. Start over the high outside
	# edge as well so a road strike cannot hide behind that shortcut.
	duel.restart()
	duel.craft.position = Vector3(-16, 2.4, -132)
	duel.craft.velocity = Vector3.ZERO
	var drone := duel.drone
	drone.position = Vector3(-89, 4.05, -99)
	duel.state = Duel.State.ACTIVE
	for tick in 90:
		await physics_frame
		check(drone.sighted and drone.get_slide_collision_count() == 0,
			"Drone lost clearance on bank at tick %d" % tick)
	check(drone.position.x > -51 and drone.position.z < -116, "Drone stalled on bank")
