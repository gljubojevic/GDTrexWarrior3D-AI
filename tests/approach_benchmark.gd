extends SceneTree

# Run with --fixed-fps 60 --disable-vsync. Sample real elapsed time, not
# simulation delta. Each pass applies identical input to the practice scene.
func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var scene := preload("res://arenas/flight_loop.tscn").instantiate()
	root.add_child(scene)
	var craft: CharacterBody3D = scene.get_node("Craft")
	await physics_frame
	var samples: Array[float] = []
	for lap in 4:
		Input.action_release("thrust")
		var reset := InputEventAction.new()
		reset.action = "reset_flight"
		reset.pressed = true
		craft._unhandled_input(reset)
		await RenderingServer.frame_post_draw
		Input.action_press("thrust")
		var last := Time.get_ticks_usec()
		for i in 156:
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
