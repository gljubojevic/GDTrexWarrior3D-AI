extends SceneTree

const Duel = preload("res://combat/duel.gd")
const STATIONS := {35: "approach", 65: "pass", 100: "entry", 167: "hall", 234: "exit"}
const SHOTS := {90: "warning", 114: "bolt", 123: "pulse", 143: "hit"}
var duel: Duel
var folder := ""
var failed := false


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		folder = args[0]
		if DisplayServer.get_name() == "headless" or not folder.is_absolute_path() or DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder) != OK:
			push_error("Use a graphical build and a new absolute capture folder")
			quit(1)
			return
	duel = preload("res://arenas/clear_skies/duel.tscn").instantiate()
	root.add_child(duel)
	current_scene = duel
	for i in 30:
		await physics_frame
	for view in Duel.Flight.View.size():
		await fly(view)
		await exchange(view, false)
		await exchange(view, true)
	quit(int(failed))


func capture(path: String) -> void:
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Save " + path)
		quit(1)


func fly(view: Duel.Flight.View) -> void:
	var reset := InputEventAction.new()
	reset.action = "reset_flight"
	reset.pressed = true
	var pilot := duel.craft
	pilot._unhandled_input(reset)
	pilot.view = view
	pilot.velocity = Vector3.FORWARD * pilot.top_speed
	var samples: Array[float] = []
	var last := Time.get_ticks_usec()
	for tick in 250:
		Input.action_press("thrust")
		await physics_frame
		if tick in STATIONS and not folder.is_empty():
			var name := "%s_%s.png" % [Duel.Flight.View.keys()[view].to_lower(), STATIONS[tick]]
			RenderingServer.frame_post_draw.connect(capture.bind(folder.path_join(name)), CONNECT_ONE_SHOT)
		var now := Time.get_ticks_usec()
		if tick > 5 and not tick in STATIONS and not (tick - 1) in STATIONS:
			samples.append((now - last) * 0.001)
		last = now
	Input.action_release("thrust")
	if pilot.position.z > -85 or duel.state != Duel.State.ACTIVE:
		push_error("Missed hall exit in view %d" % view)
		failed = true
	samples.sort()
	print(Duel.Flight.View.keys()[view], " finish ", pilot.position, " Sentinel ", duel.drone.position,
		" median / p95 ms ", samples[samples.size() / 2], " / ", samples[int(samples.size() * 0.95)])


# Repeat the same exchange at road level inside the hall and on the high street.
func exchange(view: Duel.Flight.View, elevated: bool) -> void:
	var pilot := duel.craft
	duel.restart()
	var lane := 64 if elevated else -64
	var deck := 12 if elevated else 0
	pilot.position = Vector3(lane, deck + 2.4, 34)
	pilot.velocity = Vector3.ZERO
	duel.drone.position = Vector3(lane, deck + 4.05, -28)
	duel.state = Duel.State.ACTIVE
	var place := "street" if elevated else "shade"
	for tick in 152:
		var aim := duel.drone.position
		aim.y = pilot.position.y
		pilot.look_at(aim)
		if tick == 120:
			Input.action_press("fire")
		await physics_frame
		if tick in SHOTS and not folder.is_empty():
			var name := "%s_%s_%s.png" % [Duel.Flight.View.keys()[view].to_lower(), place, SHOTS[tick]]
			RenderingServer.frame_post_draw.connect(capture.bind(folder.path_join(name)), CONNECT_ONE_SHOT)
	Input.action_release("fire")
	if duel.shields != 75 or duel.drone.shield != 40:
		push_error("Unexpected exchange in %s, view %d" % [place, view])
		failed = true
	print(place, " shields ", duel.shields, " / ", duel.drone.shield)
