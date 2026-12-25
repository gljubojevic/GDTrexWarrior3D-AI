extends SceneTree

const Flight = preload("res://vehicles/flight.gd")
const FlightDisplay = preload("res://ui/flight_display.gd")
const Weather = preload("res://arenas/shared/weather.gd")
var display: FlightDisplay
var craft: Flight
var failed := false


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition and not failed:
		push_error(message)
		failed = true


func run() -> void:
	var scene := preload("res://arenas/district/flight_loop.tscn").instantiate()
	root.add_child(scene)
	craft = scene.get_node("Craft")
	display = scene.get_node("Instruments").display
	await physics_frame
	await physics_frame
	check(InputMap.action_has_event("yaw_left", key_event(KEY_LEFT)), "Left arrow")
	check(InputMap.action_has_event("yaw_right", key_event(KEY_RIGHT)), "Right arrow")
	var weather: Weather = scene.get_node("Weather")
	craft.view = Flight.View.COCKPIT
	await physics_frame
	await physics_frame
	check(not weather.raining and not display.cabin.windshield.visible, "Dry glass at spawn")
	weather._unhandled_input(key_event(KEY_T))
	for i in 9:
		await physics_frame
	check(weather.shower.emitting and display.cabin.windshield.is_visible_in_tree(), "Rain reaches cockpit")
	craft.position = Vector3(-38, 2.4, -12)
	for i in 3:
		await physics_frame
	check(weather.raining and not weather.shower.emitting and not display.cabin.windshield.visible,
		"Warehouse roof shelters the display")
	craft._unhandled_input(key_event(KEY_R))
	for i in 9:
		await physics_frame
	check(display.cabin.windshield.is_visible_in_tree(), "Rain resumes outside")
	weather._unhandled_input(key_event(KEY_T))
	for i in 3:
		await physics_frame
	check(not display.cabin.windshield.visible and not weather.shower.emitting, "Rain toggle clears glass")
	craft.view = Flight.View.CHASE
	Input.action_press("thrust")
	var ticks := Engine.physics_ticks_per_second
	for i in ceili(craft.top_speed / craft.acceleration * ticks) + 3:
		await physics_frame
	check(is_equal_approx(-craft.velocity.z, craft.top_speed), "Maximum forward speed")
	for i in 3:
		var before := craft.velocity
		var heading := craft.basis
		craft._unhandled_input(key_event(KEY_V))
		await physics_frame
		check(craft.view == (i+1)%3, "View order")
		check(display.cabin.visible == (craft.view == Flight.View.COCKPIT), "Cockpit visibility")
		check(display.get_parent() == craft.camera, "HUD follows the active camera")
		check(absf(display.altitude - 2.4) < 0.02, "Altitude at hover")
		check(absf(display.speed - 220) < 0.1 and display.surface == "ROAD", "Cruise instruments")
		check(display.miniature.visible == (craft.view != Flight.View.CHASE), "Projection visibility")
		var pane := display.pane
		if display.cabin.visible:
			check(pane.get_aabb().size.z > 0.2 and pane.get_aabb().end.z < -craft.camera.near,
				"Curved HUD stays beyond the near plane")
			check(display.miniature.scale.is_equal_approx(Vector3.ONE), "Cockpit projection size")
		else:
			check(pane.mesh is QuadMesh and pane.position.z < -craft.camera.near, "Flat HUD plane")
			var radius: float = display.hologram.get_shader_parameter("lens_radius")
			check(is_equal_approx(radius * 2, 1.5 * 270), "Flat gauge diameter")
			if craft.view == Flight.View.FIRST_PERSON:
				# The headless viewport can be square. Compare scale in 1080p design units.
				var canvas_height := root.get_visible_rect().size.y
				check(is_equal_approx(display.miniature.scale.x * canvas_height / 1080.0, 1.4),
					"First-person projection size")
				check(display.compass.y < display.projector.size.y * 0.5, "First-person compass above ship")
			else:
				check(display.compass.y > display.projector.size.y * 0.75, "Chase compass below ship")
		check(craft.hull.visible == (i == 2), "Hull visibility")
		check(before.distance_to(craft.velocity) < 0.01 and heading == craft.basis, "View changed flight")
	Input.action_release("thrust")
	for i in 30:
		await physics_frame
	var expected := craft.top_speed - craft.coast_drag * 30.0 / ticks
	check(absf(-craft.velocity.z - expected) < 0.1, "Coast after releasing thrust")
	Input.action_press("brake")
	for i in ceili(expected / craft.braking * ticks) + 2:
		await physics_frame
	check(craft.velocity.length() < 0.01, "Brake")
	Input.action_release("brake")
	await check_steering()
	await check_bank()
	await check_impacts()
	await check_jump()
	for mode in Flight.View.size():
		for direction in [-1, 1]:
			for lane in [-38, -24]:
				await fly_grade(mode, direction, lane, craft.top_speed)
				if mode == Flight.View.CHASE:
					await fly_grade(mode, direction, lane, 15.0)
			await fly_loop(mode, direction, 38, 65)
			await fly_loop(mode, direction, 78, 120)
			if failed:
				quit(1)
				return
	print("Flight checks passed")
	quit()


func check_steering() -> void:
	for mouse in [false, true]:
		var previous := 0.0
		for fraction in [0.2, 0.65, 1.0]:
			craft._unhandled_input(key_event(KEY_R))
			craft.velocity = Vector3.FORWARD * craft.top_speed * fraction
			if mouse:
				craft.mouse_turn = deg_to_rad(craft.turn_rate) / Engine.physics_ticks_per_second
			else:
				Input.action_press("yaw_right")
			await physics_frame
			Input.action_release("yaw_right")
			var rate := -rad_to_deg(craft.rotation.y) * Engine.physics_ticks_per_second
			check(rate > previous, "Steering did not increase with speed")
			if fraction == 0.2:
				check(is_equal_approx(rate, craft.turn_rate), "Low-speed steering changed")
			if fraction == 1.0:
				check(is_equal_approx(rate, craft.turn_rate * craft.high_speed_turn_multiplier), "Maximum yaw")
			previous = rate
	craft._unhandled_input(key_event(KEY_R))


func check_bank() -> void:
	for mode in [Flight.View.FIRST_PERSON, Flight.View.COCKPIT]:
		craft.view = mode
		var limit := craft.first_person_bank if mode == Flight.View.FIRST_PERSON else craft.cockpit_bank
		for action in ["yaw_right", "yaw_left"]:
			Input.action_press(action)
			for i in 25:
				await physics_frame
			Input.action_release(action)
			var direction := -1 if action == "yaw_right" else 1
			var roll := rad_to_deg(craft.camera.rotation.z) * direction
			check(roll > limit * 0.9 and roll <= limit, "Bank direction or limit")
			check(absf(display.bank + direction * roll) < 0.1, "Bank instrument")
			check(absf(display.heading - fposmod(-craft.rotation_degrees.y, 360)) < 0.1, "Heading")
			check(display.pane.basis.is_equal_approx(Basis.IDENTITY), "Instruments stay level on screen")
			check(craft.camera.global_basis.z.is_equal_approx(craft.global_basis.z), "Bank changed aim")
			# After a quarter second, both should be within one degree of level.
			for i in 15:
				await physics_frame
			check(absf(craft.camera.rotation.z) < deg_to_rad(1), "Camera did not level")
			check(absf(craft.hull.rotation.z) < deg_to_rad(1), "Hull did not level")
	craft.mouse_turn = 0.4
	await physics_frame
	check(craft.camera.rotation.z < 0, "Mouse bank")
	craft._unhandled_input(key_event(KEY_V))
	await physics_frame
	check(is_zero_approx(craft.camera.rotation.z), "Chase inherited roll")
	craft._unhandled_input(key_event(KEY_R))
	check(is_zero_approx(craft.turn_bank), "Reset retained bank")


func check_impacts() -> void:
	craft._unhandled_input(key_event(KEY_R))
	check(craft.transform == craft.spawn and craft.velocity.is_zero_approx(), "Reset")
	craft.position.x = -76
	craft.velocity = Vector3(-30, 0, -8)
	for i in 45:
		await physics_frame
		check(craft.position.x >= -92.2, "Passed through outer wall")
		if craft.velocity.x > 0:
			break
	check(craft.velocity.x > 10 and craft.velocity.z < -5, "Glancing rebound")
	craft._unhandled_input(key_event(KEY_R))
	var normal_width := display.flat.size.x
	craft.position.z = 111
	Input.action_press("reverse")
	for i in 110:
		await physics_frame
		if craft.velocity.z < 0:
			break
	check(craft.velocity.z < -15, "Rear impact rebound")
	check(craft.camera.global_position.z < 143 and craft.camera.position.z < 5, "Camera clearance")
	var zoom_ratio := tan(deg_to_rad(craft.camera.fov) * 0.5) / tan(deg_to_rad(35))
	check(is_equal_approx(display.flat.size.x / normal_width, zoom_ratio), "Stable gauges at wall")
	check(craft.camera.is_position_in_frustum(craft.to_global(Vector3(0, 0, 2.4))), "Engine framing")
	Input.action_release("reverse")
	craft._unhandled_input(key_event(KEY_R))
	craft.position.x = -50
	Input.action_press("thrust")
	for i in 80:
		await physics_frame
		if craft.velocity.z > 0:
			break
	check(craft.velocity.z > 10 and craft.position.z > 38, "Platform face rebound")
	Input.action_release("thrust")


func check_jump() -> void:
	craft.view = Flight.View.COCKPIT
	check(InputMap.action_has_event("hop", key_event(KEY_SHIFT)), "Jump binding")
	craft._unhandled_input(key_event(KEY_R))
	craft.position.x = -50
	Input.action_press("thrust")
	for i in 50:
		await physics_frame
	Input.action_press("hop")
	await physics_frame
	await physics_frame
	Input.action_release("hop")
	check(craft.velocity.y > 15, "Jump launch")
	check(display.surface == "AIR" and display.climb > 15, "Climb instrument")
	for i in 17:
		await physics_frame
	Input.action_press("hop")
	await physics_frame
	await physics_frame
	Input.action_release("hop")
	check(craft.velocity.y < 9, "Midair jump")
	Input.action_release("thrust")
	Input.action_press("brake")
	for i in 40:
		await physics_frame
	Input.action_release("brake")
	check(craft.is_on_floor() and absf(craft.position.y - 4.9) < 0.02, "Deck landing at %s" % craft.position)
	check(display.surface == "DECK" and absf(display.elevation - 2.5) < 0.02, "Deck instrument")
	check(absf(display.altitude - 4.9) < 0.02, "Deck altitude above road")
	Input.action_press("strafe_right")
	for i in 80:
		await physics_frame
	Input.action_release("strafe_right")
	check(craft.is_on_floor() and absf(craft.position.y - 0.9) < 0.03, "Drop from deck into loading lane")
	craft.view = Flight.View.CHASE
	craft._unhandled_input(key_event(KEY_R))
	# Hop off the crest and land inside the warehouse without snagging the lintel.
	craft.position = Vector3(-38, 4.05, 30)
	await physics_frame
	await physics_frame
	craft.velocity = Vector3.FORWARD * craft.top_speed
	Input.action_press("thrust")
	Input.action_press("hop")
	await physics_frame
	await physics_frame
	check(craft.velocity.y > 15, "Jump off boulevard crest")
	Input.action_release("hop")
	for i in 65:
		await physics_frame
		check(not craft.is_on_ceiling() and not craft.is_on_wall(), "Crest jump clearance")
	Input.action_release("thrust")
	check(craft.is_on_floor() and craft.position.z < -30, "Land beyond the breach")
	craft._unhandled_input(key_event(KEY_R))
	craft.position.z = 3
	await physics_frame
	Input.action_press("hop")
	for i in 70:
		await physics_frame
		check(craft.camera.global_position.y < 10, "Lintel clipping")
	await physics_frame
	Input.action_release("hop")
	check(craft.is_on_floor(), "Held jump repeated")
	craft._unhandled_input(key_event(KEY_R))
	craft.position = Vector3(38, 2.4, 34)
	await physics_frame
	craft.velocity = Vector3.FORWARD * craft.top_speed
	Input.action_press("thrust")
	Input.action_press("hop")
	var peak := 0.0
	for i in 70:
		await physics_frame
		peak = maxf(peak, craft.position.y)
		check(not craft.is_on_wall() and not craft.is_on_ceiling(), "Ruins jump clearance")
	Input.action_release("hop")
	Input.action_release("thrust")
	check(peak > 6 and craft.position.z < -26 and craft.is_on_floor(), "Jump through ruins")


func key_event(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	return event


func fly_grade(mode: int, direction: int, lane: int, speed: float) -> void:
	craft._unhandled_input(key_event(KEY_R))
	craft.view = mode as Flight.View
	craft.position = Vector3(lane, 2.4, 56 if direction > 0 else -46)
	craft.rotation.y = 0 if direction > 0 else PI
	var top := craft.top_speed
	craft.top_speed = speed
	craft.velocity = -craft.basis.z * speed
	var finish := -45 if direction > 0 else -55
	var lowest := 2.4
	var highest := 2.4
	var pitch_min := 0.0
	var pitch_max := 0.0
	Input.action_press("thrust")
	for i in ceili(110.0 / speed * Engine.physics_ticks_per_second):
		await physics_frame
		if i < 2:
			continue
		check(not craft.is_on_wall() and craft.is_on_floor(), "Lost road at %s" % craft.position)
		check(display.surface == "ROAD", "Grade incorrectly marked as deck or jump")
		lowest = minf(lowest, craft.position.y)
		highest = maxf(highest, craft.position.y)
		pitch_min = minf(pitch_min, craft.hull.rotation.x)
		pitch_max = maxf(pitch_max, craft.hull.rotation.x)
		if craft.position.z * direction < finish:
			break
	Input.action_release("thrust")
	craft.top_speed = top
	check(craft.position.z * direction < finish, "Incomplete warehouse pass")
	check(highest > 4.0 if lane == -38 else lowest < 1.0, "Missed crest or loading bay")
	check(pitch_min < -0.02 and pitch_max > 0.02, "Ship did not follow grade")
	check(absf(craft.position.y - 2.4) < 0.02, "Return to street level")


func fly_loop(mode: int, direction: int, lane: float, turn: float) -> void:
	craft.view = mode as Flight.View
	craft.position = Vector3(-lane, 2.4, 0)
	craft.rotation.y = 0 if direction == 1 else PI
	craft.velocity = -craft.basis.z * craft.top_speed
	Input.action_press("thrust")
	# Enter at full speed. Allow for drift beyond the geometric turning radius.
	var max_rate := craft.turn_rate * craft.high_speed_turn_multiplier
	var turn_lead := craft.top_speed / deg_to_rad(max_rate) + 3.0
	for leg in 5:
		var axis := -craft.basis.z
		var limit := (turn if leg % 2 == 0 else lane) - turn_lead
		if leg == 4:
			limit = 0
		for i in 320:
			if craft.position.dot(axis) >= limit:
				break
			await physics_frame
			check(not craft.is_on_wall(), "Hit on leg %d at %s" % [leg, craft.position])
			check(craft.hull.visible == (mode == Flight.View.CHASE), "Visibility during flight")
		check(craft.position.dot(axis) >= limit, "Stalled on leg %d" % leg)
		if leg < 4:
			var frames := ceili(90.0 * Engine.physics_ticks_per_second / max_rate)
			for i in frames:
				var speed := Vector2(craft.velocity.x, craft.velocity.z).length()
				craft.mouse_turn = direction * PI / (2 * frames * craft.steering_scale(speed))
				await physics_frame
				check(not craft.is_on_wall(), "Turn collision at %s" % craft.position)
	Input.action_release("thrust")
	print("View %d, direction %d, finish %s" % [mode, direction, craft.position])
