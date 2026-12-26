extends SceneTree

# Run with --fixed-fps 60 --disable-vsync. Sample real elapsed time, not
# simulation delta. Use -- --express for the west straight or -- --ruins
# for the eastern duel lane.
const Flight = preload("res://vehicles/flight.gd")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var ruins := "--ruins" in OS.get_cmdline_user_args()
	var express := not ruins and "--express" in OS.get_cmdline_user_args()
	var route := preload("res://arenas/district/duel.tscn") if ruins else preload("res://arenas/district/flight_loop.tscn")
	var scene := route.instantiate()
	root.add_child(scene)
	var craft: Flight = scene.get_node("Craft")
	if "--cockpit" in OS.get_cmdline_user_args():
		craft.view = Flight.View.COCKPIT
	await physics_frame
	var samples: Array[float] = []
	for lap in 4:
		Input.action_release("thrust")
		var reset := InputEventAction.new()
		reset.action = "reset_flight"
		reset.pressed = true
		craft._unhandled_input(reset)
		if express:
			craft.position = Vector3(-78, 2.4, 112)
			craft.velocity = Vector3.FORWARD * craft.top_speed
		if ruins:
			craft.position.x = 38
			var drone: Node3D = scene.get_node("Sentinel")
			drone.position = Vector3(44, 3.05, -18)
			drone.look_at(craft.position + Vector3.UP * 0.65)
		await RenderingServer.frame_post_draw
		Input.action_press("thrust")
		var last := Time.get_ticks_usec()
		for i in (230 if express else 156):
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			if lap > 0:
				samples.append((now - last) * 0.001)
			last = now
		print("End of pass ", lap, " at ", craft.position)
	samples.sort()
	print("Viewport ", root.size, " samples ", samples.size(),
		" median ms ", samples[samples.size() / 2], " p95 ms ", samples[int(samples.size() * 0.95)])
	quit()
