extends SceneTree

# Use --fixed-fps 60 --disable-vsync. Add -- --warmup for a full untimed set.
const Duel = preload("res://combat/duel.gd")
var duel: Duel
var failed := false


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	duel = preload("res://arenas/district/duel.tscn").instantiate()
	root.add_child(duel)
	current_scene = duel
	await physics_frame
	await physics_frame
	var warmup := "--warmup" in OS.get_cmdline_user_args()
	for repetition in (2 if warmup else 1):
		for lane: int in [38, 78]:
			for view in Duel.Flight.View.size():
				await fly(lane, view, warmup and repetition == 0)
				if failed:
					quit(1)
					return
	quit()


func fly(lane: int, view: int, warming: bool) -> void:
	var pilot := duel.craft
	var drone := duel.drone
	var reset := InputEventAction.new()
	reset.action = "reset_flight"
	reset.pressed = true
	pilot._unhandled_input(reset)
	pilot.view = view as Duel.Flight.View
	pilot.position = Vector3(-lane, 2.4, 0)
	pilot.velocity = Vector3.FORWARD * pilot.top_speed
	drone.position = Vector3(-lane, 4.05, -36)
	drone.look_at(pilot.position + Vector3.UP * 0.65)
	var turn := 65 if lane == 38 else 120
	var rate := pilot.turn_rate * pilot.high_speed_turn_multiplier
	var lead := pilot.top_speed / deg_to_rad(rate) + 3.0
	var ticks := ceili(90.0 * Engine.physics_ticks_per_second / rate)
	var leg := 0
	var steering := 0
	var jumped := false
	var peak := 0.0
	var sight := 0
	var locks := 0
	var travel := 0.0
	var samples: Array[float] = []
	var last := Time.get_ticks_usec()
	for tick in 900:
		var limit := (turn if leg % 2 == 0 else lane) - lead
		if steering == 0 and pilot.position.dot(-pilot.basis.z) >= (0.0 if leg == 4 else limit):
			if leg == 4:
				break
			steering = ticks
		if steering > 0:
			var speed := Vector2(pilot.velocity.x, pilot.velocity.z).length()
			pilot.mouse_turn = PI / (2 * ticks * pilot.steering_scale(speed))
			steering -= 1
			if steering == 0:
				leg += 1
		Input.action_press("thrust")
		if leg == 2 and not jumped and pilot.position.z >= -40:
			Input.action_press("hop")
			jumped = true
		var previous := drone.position
		await physics_frame
		Input.action_release("hop")
		var now := Time.get_ticks_usec()
		samples.append((now - last) * 0.001)
		last = now
		travel += drone.position.distance_to(previous)
		if jumped:
			peak = maxf(peak, pilot.position.y)
		if drone.sighted:
			sight += 1
		if duel.targeted:
			locks += 1
		if pilot.is_on_wall() or pilot.is_on_ceiling() or duel.state != Duel.State.ACTIVE:
			push_error("Interrupted lap at %s on leg %d" % [pilot.position, leg])
			failed = true
			break
	Input.action_release("thrust")
	var finish_error := pilot.position.distance_to(Vector3(-lane, 2.4, 0))
	if leg != 4 or finish_error > 2.0 or peak < 6.0 or locks == 0 or travel < 50:
		push_error("Incomplete circuit, jump, targeting or pursuit")
		failed = true
	var timing := ""
	if not warming and DisplayServer.get_name() != "headless":
		samples.sort()
		timing = " median_ms=%.3f p95_ms=%.3f" % [
			samples[samples.size() / 2], samples[int(samples.size() * 0.95)]]
	print("Warmup" if warming else "Lap", " lane=", lane, " view=", view, " ticks=", samples.size(),
		" peak=", snappedf(peak, 0.01), " sight=", sight, " locks=", locks,
		" drone_m=", snappedf(travel, 0.1), " shields=", duel.shields, " finish=", pilot.position,
		timing)
