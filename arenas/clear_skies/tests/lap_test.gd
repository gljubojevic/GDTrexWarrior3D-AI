extends SceneTree

const Flight = preload("res://vehicles/flight.gd")
const Arena = preload("res://arenas/clear_skies/clear_skies.gd")
const STATIONS := {12: "deck", 74: "approach", 173: "hall", 235: "exit", 442: "bend", 704: "return"}
var pilot: Flight
var failed := false
var folder := ""


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition and not failed:
		push_error(message)
		failed = true


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		folder = args[0]
		if DisplayServer.get_name() == "headless" or not folder.is_absolute_path() or DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder) != OK:
			push_error("Use a graphical build and a new absolute capture folder")
			quit(1)
			return
	var scene := preload("res://arenas/clear_skies/flight_loop.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	pilot = scene.get_node("Craft")
	for i in 30:
		await physics_frame
	for view in Flight.View.size():
		await lap(view)
		if failed:
			break
	quit(int(failed))


func capture(path: String) -> void:
	check(root.get_texture().get_image().save_png(path) == OK, "Save " + path)


func lap(view: Flight.View) -> void:
	var reset := InputEventAction.new()
	reset.action = "reset_flight"
	reset.pressed = true
	pilot._unhandled_input(reset)
	pilot.view = view
	pilot.velocity = Vector3.FORWARD * pilot.top_speed
	var hull: CylinderShape3D = pilot.get_node("Collision").shape
	var turn_frames := roundi(PI * 64 * 60 / pilot.top_speed)
	var turn_left := 0
	var bends := 0
	var low_speed := INF
	var clearance := INF
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	for tick in 1150:
		if turn_left == 0:
			if bends == 2 and pilot.position.z <= pilot.spawn.origin.z:
				break
			if bends < 2 and pilot.position.dot(-pilot.basis.z) >= Arena.BEND:
				turn_left = turn_frames
				bends += 1
		var speed := Vector2(pilot.velocity.x, pilot.velocity.z).length()
		if turn_left > 0:
			pilot.mouse_turn = PI / (turn_frames * pilot.steering_scale(speed))
			turn_left -= 1
		Input.action_press("thrust")
		await physics_frame
		var motion := pilot.get_real_velocity()
		speed = Vector2(motion.x, motion.z).length()
		low_speed = minf(low_speed, speed)
		clearance = minf(clearance, pilot.chase_fraction)
		check(not pilot.is_on_wall() and speed > 58, "Obstruction at %s" % pilot.position)
		# The upright cylinder rides on the uphill edge of its footprint.
		var deck := Arena.height_at(pilot.position.x, absf(pilot.position.z) + hull.radius)
		check(pilot.is_on_floor() and absf(pilot.position.y - deck - 2.4) < 0.1, "Lost road at %s" % pilot.position)
		if not folder.is_empty() and tick in STATIONS:
			var path := folder.path_join("%s_%s.png" % [Flight.View.keys()[view].to_lower(), STATIONS[tick]])
			# Keep steering on physics ticks while the renderer takes the snapshot.
			RenderingServer.frame_post_draw.connect(capture.bind(path), CONNECT_ONE_SHOT)
		var now := Time.get_ticks_usec()
		if tick > 5 and not tick in STATIONS and not (tick - 1) in STATIONS:
			times.append((now - last) * 0.001)
		last = now
	Input.action_release("thrust")
	print(Flight.View.keys()[view], " finish ", pilot.position, " minimum km/h ", low_speed * 3.6, " boom ", clearance)
	check(bends == 2 and pilot.position.distance_to(pilot.spawn.origin) < 4, "Missed finish")
	check(clearance > 0.99, "Chase camera retracted")
	if DisplayServer.get_name() != "headless":
		times.sort()
		print("Median / p95 ms ", times[times.size() / 2], " / ", times[int(times.size() * 0.95)])
