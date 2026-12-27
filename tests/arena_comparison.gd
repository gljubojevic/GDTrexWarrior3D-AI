extends SceneTree

# Usage: godot --path . --resolution 1920x1080 --disable-vsync --script
# tests/arena_comparison.gd -- district /absolute/path/to/new-folder [rain] [structures] [fog]
const Duel = preload("res://combat/duel.gd")
const ROUTES := {
	"district": ["duel", 55, 23, -7, 34],
	"terminal": ["terminal", 500, 409, 330, 430],
	"industrial_waterfront": ["waterfront", 460, 355, 238, 394],
	"clear_skies": ["duel", 166, 80, 5, 106],
}
# Inspection cameras sit above the route and look up at large structures.
# Each pair contains the camera and its target in world space.
const STRUCTURES := {
	"district": [[Vector3(-38, 6, 90), Vector3(-23, 24, 10)],
		[Vector3(-38, 7, -67), Vector3(-12, 38, -180)]],
	"terminal": [[Vector3(0, 9, 372), Vector3(-127, 66, 207)],
		[Vector3(9, 9, 149), Vector3(-92, 63, 54)]],
	"industrial_waterfront": [[Vector3(24, 9, 385), Vector3(-12, 29, 256)],
		[Vector3(166, 11, 316), Vector3(339, 50, 95)]],
	"clear_skies": [[Vector3(-64, 18, 165), Vector3(-50, 42, 62)],
		[Vector3(-62, 7, 113), Vector3(-66, 24, 48)]],
}
const VIEWS := [0, 0, 1, 2]


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2 or not ROUTES.has(args[0]) or not args[1].is_absolute_path():
		push_error("Expected arena folder and an absolute output directory")
		quit(1)
		return
	var arena := args[0]
	var folder := args[1]
	if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder) != OK:
		push_error("Choose a new writable directory for the four captures")
		quit(1)
		return
	var route: Array = ROUTES[arena]
	if change_scene_to_file("res://arenas/%s/%s.tscn" % [arena, route[0]]) != OK:
		quit(1)
		return
	await scene_changed
	var duel := current_scene as Duel
	var ship := duel.craft
	await physics_frame
	if args.has("rain"):
		duel.get_node("Weather").raining = true
		if arena == "industrial_waterfront":
			duel.get_node("District").wetness.advance(true, 10.0)
	# Lock the scenario so AI and controller changes cannot shift the framing.
	duel.set_physics_process(false)
	ship.set_physics_process(false)
	for i in VIEWS.size():
		var z: float = route[i + 1]
		ship.position = station(arena, ship.position.x, z)
		ship.view = VIEWS[i] as Duel.Flight.View
		for frame in (36 if i == 0 else 8):
			ship.update_camera(0.016)
			await RenderingServer.frame_post_draw
		var path := folder.path_join("%d.png" % i)
		if root.get_texture().get_image().save_png(path) != OK:
			quit(1)
			return
	ship.view = Duel.Flight.View.CHASE
	var samples: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in range(-24, 120):
		var z := lerpf(route[1], route[3], maxf(i, 0) / 120.0)
		ship.position = station(arena, ship.position.x, z)
		ship.update_camera(0.016)
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if i >= 0:
			samples.append((now - last) / 1000.0)
		last = now
	samples.sort()
	print(arena, " median ms ", samples[60], " p95 ms ", samples[114])
	if args.has("structures") or args.has("fog"):
		duel.get_node("DuelHUD").hide()
		duel.get_node("Instruments").hide()
		duel.get_node("Instruments").display.hide()
		ship.view = Duel.Flight.View.FIRST_PERSON
		ship.update_camera(0.016)
		for index in STRUCTURES[arena].size():
			var shot: Array = STRUCTURES[arena][index]
			ship.camera.look_at_from_position(shot[0], shot[1])
			if args.has("fog") and index == (1 if arena == "industrial_waterfront" else 0):
				if not await record_drift(folder):
					quit(1)
					return
			for frame in 16:
				await RenderingServer.frame_post_draw
			var file := folder.path_join("structure%d.png" % index)
			if root.get_texture().get_image().save_png(file) != OK:
				quit(1)
				return
	# Leave the render callback before releasing the running scene.
	await process_frame
	unload_current_scene()
	for frame in 5:
		await process_frame
	quit()


func station(arena: String, x: float, z: float) -> Vector3:
	# Waterfront uses a level inspection pass over the depression.
	var deck := 12.0 * smoothstep(52, 166, z) if arena == "clear_skies" else 0.0
	return Vector3(x, deck + 2.4, z)


# Run with --fixed-fps 10. Sample a stationary view twice a second for 24 seconds.
func record_drift(folder: String) -> bool:
	var sheet := Image.create_empty(3840, 2880, false, Image.FORMAT_RGB8)
	for frame in 24:
		await RenderingServer.frame_post_draw
	for i in 48:
		for frame in 5:
			await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		if i == 0 or i == 24:
			if shot.save_png(folder.path_join("fog%d.png" % i)) != OK:
				return false
		shot.resize(640, 360, Image.INTERPOLATE_LANCZOS)
		shot.convert(Image.FORMAT_RGB8)
		var origin := Vector2i(i % 6, floori(i / 6.0)) * Vector2i(640, 360)
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, shot.get_size()), origin)
	return sheet.save_webp(folder.path_join("drift.webp"), true, .86) == OK
