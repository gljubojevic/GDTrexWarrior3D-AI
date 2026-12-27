extends SceneTree

const Duel = preload("res://combat/duel.gd")
const Mixer = preload("res://combat/audio/combat_audio.gd")
var duel: Duel
var mixer: Mixer
var failed := false
var folder := ""
var frames: Dictionary[String, Image] = {}


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


func advance(ticks: int) -> void:
	for i in ticks:
		await physics_frame
		duel.step_bolts(1.0 / 60)


func capture(label: String) -> void:
	if folder.is_empty():
		return
	await RenderingServer.frame_post_draw
	frames[label] = root.get_texture().get_image()


func shoot() -> void:
	duel.trace_cannon(duel.craft.position + Vector3.UP * .65)
	duel.pulse()


func run() -> void:
	if DisplayServer.get_name() == "headless" and AudioServer.get_driver_name() == "Dummy":
		push_error("Run the audio test with an active sound driver")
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
	duel = preload("res://arenas/terminal/terminal.tscn").instantiate()
	duel.get_node("ArenaMusic").stream = null
	root.add_child(duel)
	duel.set_physics_process(false)
	duel.craft.set_physics_process(false)
	duel.state = Duel.State.ACTIVE
	duel.craft.position = Vector3(0, 2.4, 420)
	duel.drone.position = Vector3(-18, 4.05, 386)
	duel.drone.look_at(duel.craft.position)
	mixer = duel.get_node("CombatAudio")
	await advance(30)
	var recorder := AudioEffectRecord.new()
	var slot := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0, recorder)
	recorder.set_recording_active(true)
	await advance(9)
	shoot()
	await advance(2)
	check(mixer.cannons.playing and mixer.next_voice == 0, "Cannon miss has no impact")
	await advance(24)
	duel.launch_bolt()
	check(mixer.voices[0].stream == Mixer.BEAM and mixer.voices[0].global_position == duel.drone.position,
		"Beam originates at the Sentinel")
	await advance(31)
	await capture("incoming")
	await advance(18)
	check(mixer.shields.playing and duel.shields == 95, "Shield hit at contact")
	await capture("shield")
	await advance(33)
	duel.drone.position = Vector3(0, 4.05, 380)
	await advance(2)
	for i in 5:
		shoot()
		if i == 0:
			check(mixer.voices[1].stream == Mixer.DRONE, "Drone shield hit")
			await capture("pulse")
		await advance(13)
	check(not duel.drone.visible and mixer.voices[6].stream == Mixer.BLAST, "Destroyed drone")
	await advance(54)
	duel.craft.position = Vector3(0, 2.4, -553)
	await advance(3)
	shoot()
	check(mixer.voices[7].stream == Mixer.SPARKS, "Scenery hit")
	await advance(27)
	# Stress the voice pool with seven simultaneous launches and a cell blast.
	duel.restart()
	duel.craft.set_physics_process(false)
	duel.craft.position = Vector3(0, 2.4, 420)
	for i in duel.drones.size():
		var enemy := duel.drones[i]
		enemy.position = duel.craft.position + Vector3((i - 3) * 4.5, 1.65, -20)
		enemy.shield = 20
		duel.launch_bolt(enemy)
	check(mixer.voices[0].volume_db < -16, "Shared volley gain")
	await advance(58)
	check(duel.shields == 65, "All seven shots reached the pilot")
	duel.cell.position = duel.craft.position + Vector3.FORWARD * 20
	duel.detonate()
	await advance(68)
	recorder.set_recording_active(false)
	var mix := recorder.get_recording()
	check(mix != null and mix.get_length() > 0, "Game audio captured")
	if mix:
		var peak := 0
		var pcm := mix.data
		for i in range(0, pcm.size(), 2):
			peak = maxi(peak, absi(pcm.decode_s16(i)))
		print("Peak level ", linear_to_db(peak / 32768.0), " dBFS")
		check(peak > 1000 and peak < 32767, "Audible mix with no clipped samples")
		if not folder.is_empty():
			check(mix.save_to_wav(folder.path_join("combat.wav")) == OK, "Save game mix")
	AudioServer.remove_bus_effect(0, slot)
	for label in frames:
		check(frames[label].save_png(folder.path_join(label + ".png")) == OK, label)
	duel.launch_bolt()
	duel.restart()
	check(not mixer.cannons.playing and not mixer.shields.playing, "Local sounds stop on reset")
	for voice in mixer.voices:
		check(not voice.playing, "Spatial sounds stop on reset")
	await advance(10)
	if not failed:
		print("Combat audio checks passed")
	quit(int(failed))
