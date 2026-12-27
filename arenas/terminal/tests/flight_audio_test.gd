extends SceneTree

const Duel = preload("res://combat/duel.gd")
const FlightAudio = preload("res://vehicles/audio/flight_audio.gd")
var failed := false
var folder := ""
var frames: Dictionary[String, Image] = {}
var strikes: Array[float] = []


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


func advance(ticks: int) -> void:
	for i in ticks:
		await physics_frame


# Losing window focus clears simulated input during a rendered replay.
func hold(action: StringName, ticks: int) -> void:
	for i in ticks:
		Input.action_press(action)
		await physics_frame
	Input.action_release(action)


func capture(label: String) -> void:
	if not folder.is_empty():
		await RenderingServer.frame_post_draw
		frames[label] = root.get_texture().get_image()


func run() -> void:
	if AudioServer.get_driver_name() == "Dummy":
		push_error("Run the flight audio test with an active sound driver")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		folder = args[0]
		if not folder.is_absolute_path() or DirAccess.dir_exists_absolute(folder) \
				or DirAccess.make_dir_recursive_absolute(folder) != OK:
			push_error("Choose a new absolute folder for captures")
			quit(1)
			return
	var duel := preload("res://arenas/terminal/terminal.tscn").instantiate() as Duel
	duel.get_node("ArenaMusic").stream = null
	root.add_child(duel)
	duel.set_physics_process(false)
	duel.state = Duel.State.ACTIVE
	var craft := duel.craft
	var sound: FlightAudio = craft.get_node("FlightAudio")
	craft.position.z = -380
	craft.obstacle_hit.connect(func(speed: float): strikes.append(speed))
	await advance(40)
	check(sound.turbine.playing and sound.exhaust.playing, "Idle layers")
	check(sound.turbine.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Turbine loop")
	check(sound.exhaust.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Exhaust loop")
	var idle := sound.turbine.pitch_scale
	var recorder := AudioEffectRecord.new()
	var slot := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0, recorder)
	recorder.set_recording_active(true)
	await advance(45)
	await hold("thrust", 129)
	check(strikes.is_empty() and not sound.impact.playing, "No floor impacts")
	check(sound.turbine.pitch_scale > idle * 1.6 and sound.thrust > .95, "Engine spools up")
	Input.action_press("thrust")
	duel.trace_cannon(craft.position + Vector3.UP * .65)
	duel.pulse()
	await capture("thrust")
	for i in 155:
		Input.action_press("thrust")
		await physics_frame
		if not strikes.is_empty():
			break
	Input.action_release("thrust")
	check(strikes.size() == 1 and strikes[0] > 60, "Full-speed contact")
	check(sound.impact.playing and sound.impact.stream == FlightAudio.SLAM, "Heavy hull sound")
	var heavy_db := sound.impact.volume_db
	await capture("rebound")
	await advance(13)
	await hold("brake", 43)
	check(sound.thrust < .01 and sound.spool < .15, "Brake and release")
	# A slower direct contact with the same wall.
	craft.position.z = -567
	craft.velocity = Vector3.FORWARD * 11
	for i in 60:
		await physics_frame
		if strikes.size() >= 2:
			break
	check(strikes.size() == 2 and strikes[1] < 11, "Low-speed contact")
	check(sound.impact.playing and sound.impact.stream == FlightAudio.CLANG, "Light contact")
	check(sound.impact.volume_db < heavy_db, "Impact gain follows closing speed")
	await capture("tap")
	await advance(32)
	duel.damage_player(100)
	await advance(28)
	check(not sound.turbine.playing and not sound.exhaust.playing, "Fade at game over")
	recorder.set_recording_active(false)
	var recording := recorder.get_recording()
	AudioServer.remove_bus_effect(0, slot)
	var pcm := recording.data
	var peak := 0
	for i in range(0, pcm.size(), 2):
		peak = maxi(peak, absi(pcm.decode_s16(i)))
	print("Peak ", linear_to_db(peak / 32768.0), " dBFS, closing speeds ", strikes)
	check(peak > 1000 and peak < 32767, "Audible mix with headroom")
	if not folder.is_empty():
		check(recording.save_to_wav(folder.path_join("flight.wav")) == OK, "Save game mix")
		for label in frames:
			check(frames[label].save_png(folder.path_join(label + ".png")) == OK, label)
	var reset := InputEventAction.new()
	reset.action = "reset_flight"
	reset.pressed = true
	craft._unhandled_input(reset)
	await advance(24)
	check(sound.turbine.playing and is_equal_approx(sound.turbine.pitch_scale, idle), "Reset to idle")
	craft.position.z = -572.08
	await hold("thrust", 35)
	check(not sound.impact.playing, "No repeated bangs while pushing against a wall")
	duel.queue_free()
	await create_timer(.25).timeout
	if not failed:
		print("Flight audio checks passed")
	quit(int(failed))
