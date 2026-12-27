extends SceneTree

# Use 1920x1080, --fixed-fps 60 and --disable-vsync. Never time a PNG write.
const Duel = preload("res://combat/duel.gd")
const Weather = preload("res://arenas/shared/weather.gd")
const Wetness = preload("res://arenas/industrial_waterfront/wetness.gd")
const STATIONS: Dictionary[int, String] = {94: "dip", 145: "crest", 186: "gate", 285: "pad"}
const FRAMES := 320
var duel: Duel
var weather: Weather
var wetness: Wetness
var reference: Dictionary[int, Vector3] = {}


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if DisplayServer.get_name() == "headless" or args.size() != 2 or root.size != Vector2i(1920, 1080):
		push_error("Use a graphical 1080p build with -- capture /new/folder or -- benchmark off|dry|rain|drying")
		quit(1)
		return
	var capture := args[0] == "capture"
	if capture:
		if not args[1].is_absolute_path() or DirAccess.dir_exists_absolute(args[1]) or DirAccess.make_dir_recursive_absolute(args[1]) != OK:
			push_error("Choose a new absolute output folder")
			quit(1)
			return
	elif args[0] != "benchmark" or args[1] not in ["off", "dry", "rain", "drying"]:
		push_error("Unknown benchmark condition")
		quit(1)
		return

	duel = preload("res://arenas/industrial_waterfront/waterfront.tscn").instantiate()
	root.add_child(duel)
	current_scene = duel
	weather = duel.get_node("Weather")
	wetness = duel.get_node("District").wetness
	if not capture and args[1] == "off":
		# Keep the layout, base lighting, materials, duel and HUD identical.
		duel.get_node("District/HallAir").free()
		weather.hide()
		weather.set_physics_process(false)
		var environment: Environment = duel.get_node("Daylight").environment
		environment.ssr_enabled = false
		environment.glow_enabled = false
		environment.fog_enabled = false
		environment.volumetric_fog_enabled = false
		environment.adjustment_enabled = false
	for i in 45:
		await physics_frame
	if capture:
		for condition: String in ["dry", "rain", "drying"]:
			if not await fly(condition, args[1], false):
				quit(1)
				return
	else:
		for lap in 3:
			if not await fly(args[1], "", lap > 0):
				quit(1)
				return
	quit()


func fly(condition: String, folder: String, measure: bool) -> bool:
	var pilot := duel.craft
	var reset := InputEventAction.new()
	reset.action = "reset_flight"
	reset.pressed = true
	pilot._unhandled_input(reset)
	pilot.position.x = -32
	weather.raining = condition == "rain"
	wetness.advance(condition in ["rain", "drying"], 45)
	if condition == "drying":
		wetness.advance(false, 17)
	# Let the camera and local shower settle at spawn before each pass.
	for i in 12:
		await RenderingServer.frame_post_draw
	pilot.velocity = Vector3.FORWARD * pilot.top_speed
	Input.action_press("thrust")
	var samples: Array[float] = []
	var entrance := 0
	var last := Time.get_ticks_usec()
	for frame in range(1, FRAMES + 1):
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if measure:
			samples.append((now - last) * .001)
			if pilot.position.z >= 256:
				entrance = frame
		last = now
		if not STATIONS.has(frame):
			continue
		if not reference.has(frame):
			reference[frame] = pilot.position
		var speed := Vector2(pilot.velocity.x, pilot.velocity.z).length() * 3.6
		var sheltered: bool = STATIONS[frame] == "pad"
		if pilot.position.distance_to(reference[frame]) > 0.05 or absf(speed - 220) > 1.0 \
				or weather.exposed != (weather.raining and not sheltered):
			push_error("Unmatched pass %s at frame %d, position %s, speed %.2f" % [condition, frame, pilot.position, speed])
			return false
		if not folder.is_empty():
			var file := "%s_%s.png" % [STATIONS[frame], condition]
			print(file, " ", pilot.position, " exposed ", weather.exposed, " water ", wetness.sample(pilot.position))
			if root.get_texture().get_image().save_png(folder.path_join(file)) != OK:
				push_error("Failed to save " + file)
				return false
	Input.action_release("thrust")
	if measure:
		if entrance == 0 or entrance == FRAMES:
			push_error("Missing hall crossing")
			return false
		print(condition, " finish ", pilot.position)
		report("apron", samples.slice(0, entrance))
		report("hall", samples.slice(entrance))
		report("full", samples)
	return true


func report(section: String, samples: Array[float]) -> void:
	samples.sort()
	var count := samples.size()
	print("%s %d frames, median %.3f ms, p95 %.3f ms" % [
		section, count, samples[count / 2], samples[int(count * .95)]])
