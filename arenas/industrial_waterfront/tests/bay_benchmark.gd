extends SceneTree

# Use --fixed-fps 60 --disable-vsync. Exclude the shader warmup lap.
const Road = preload("res://arenas/industrial_waterfront/approach_road.gd")
const Duel = preload("res://combat/duel.gd")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var duel: Duel = preload("res://arenas/industrial_waterfront/waterfront.tscn").instantiate()
	root.add_child(duel)
	await physics_frame
	if "--blur" in OS.get_cmdline_user_args():
		duel.get_node("FlightBlur").level = 2
		print("Motion blur: high")
	var rainy := "--rain" in OS.get_cmdline_user_args()
	if rainy:
		duel.get_node("Weather").raining = true
		duel.get_node("District").wetness.advance(true, 8.0)
	print("Weather: ", "rain" if rainy else "dry")
	var samples: Array[float] = []
	for lap in 4:
		duel.restart()
		duel.craft.position = Vector3(-39, 2.4 + Road.height_at(-39, 296), 296)
		duel.craft.velocity = Vector3.FORWARD * duel.craft.top_speed
		Input.action_press("thrust")
		await RenderingServer.frame_post_draw
		var last := Time.get_ticks_usec()
		for i in 112:
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			if lap > 0:
				samples.append((now - last) * 0.001)
			last = now
		print("End of pass ", lap, " at ", duel.craft.position)
	samples.sort()
	print(root.size, " samples ", samples.size(), " median ms ", samples[samples.size() / 2],
		" p95 ms ", samples[int(samples.size() * 0.95)])
	quit()
