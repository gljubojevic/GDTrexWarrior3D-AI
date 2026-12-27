extends SceneTree

# Usage: godot --path . --resolution 1920x1080 --disable-vsync --script
# tests/arena_comparison.gd -- district /absolute/path/to/new-folder [rain]
const Duel = preload("res://combat/duel.gd")
const ROUTES := {
	"district": ["duel", 55, 23, -7, 34],
	"terminal": ["terminal", 500, 409, 330, 430],
	"industrial_waterfront": ["waterfront", 460, 355, 238, 394],
	"clear_skies": ["duel", 166, 80, 5, 106],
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
