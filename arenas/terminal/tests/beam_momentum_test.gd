extends SceneTree

const Duel = preload("res://combat/duel.gd")
var duel: Duel
var failed := false
var folder := ""


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


func reset() -> void:
	var event := InputEventAction.new()
	event.action = "reset_flight"
	event.pressed = true
	duel.craft._unhandled_input(event)
	check(duel.craft.velocity.is_zero_approx() and duel.bolts.is_empty(), "Clear momentum on restart")


func shoot(offset: Vector3) -> Vector3:
	var previous := duel.craft.velocity
	duel.drone.position = duel.craft.position + offset
	duel.drone.look_at(duel.craft.position)
	duel.launch_bolt()
	# Moving the shooter after launch must not redirect the impact.
	duel.drone.position.z -= 10
	duel.step_bolts(.5)
	check(duel.bolts.is_empty(), "Shot resolved")
	return duel.craft.velocity - previous


func capture(label: String) -> void:
	if folder.is_empty():
		return
	await RenderingServer.frame_post_draw
	var file := folder.path_join(label + ".png")
	check(root.get_texture().get_image().save_png(file) == OK, "Save " + label)


func slide(charge: int) -> float:
	reset()
	var pilot := duel.craft
	duel.shields = charge
	duel.player_shield_changed.emit(charge)
	duel.drone.position = pilot.position + Vector3(-11, 1.65, 0)
	duel.drone.look_at(pilot.position)
	await physics_frame
	duel.launch_bolt()
	var start := pilot.position
	for tick in 16:
		duel.step_bolts(1.0 / 60)
		if tick == 4:
			await capture("incoming%d" % charge)
		if duel.bolts.is_empty():
			break
		await physics_frame
	check(duel.shields == charge - 5, "Five-point beam")
	var kick := pilot.velocity.x
	await capture("impact%d" % charge)
	for tick in 42:
		await physics_frame
	await capture("shield%d" % charge)
	var travel := pilot.position.x - start.x
	print("Shield ", charge, " kick ", kick, " m/s, lateral travel ", travel, " m")
	check(absf(pilot.position.z - start.z) < .02 and travel > 0, "Lateral slide")
	return travel


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		folder = args[0]
		if not folder.is_absolute_path() or DirAccess.dir_exists_absolute(folder) \
				or DirAccess.make_dir_recursive_absolute(folder) != OK:
			push_error("Choose a new absolute folder for captures")
			quit(1)
			return
	duel = preload("res://arenas/terminal/terminal.tscn").instantiate()
	root.add_child(duel)
	duel.set_physics_process(false)
	var pilot := duel.craft
	await physics_frame
	await physics_frame
	pilot.velocity = Vector3.FORWARD * 20
	var lateral := shoot(Vector3.LEFT * 12)
	check(lateral.is_equal_approx(Vector3.RIGHT * 4), "Preserve forward speed on a side hit")
	reset()
	duel.bolt_damage = 10
	check(shoot(Vector3.RIGHT * 12).is_equal_approx(-2 * lateral), "Opposite direction and double damage")
	duel.bolt_damage = 5
	reset()
	duel.damage_player(20)
	check(pilot.velocity.is_zero_approx(), "No momentum from undirected damage")
	var diagonal := Vector3(6, 2, -12)
	var impulse := shoot(diagonal)
	check(impulse.normalized().is_equal_approx(-diagonal.normalized()), "Incoming flight direction")
	if not folder.is_empty():
		# Use a fixed inspection camera to compare displacement against runway markings.
		var camera := Camera3D.new()
		duel.add_child(camera)
		camera.look_at_from_position(Vector3(0, 9, 510), Vector3(0, 2, 500))
		camera.make_current()
		duel.get_node("DuelHUD").hide()
		duel.get_node("Instruments").hide()
		for tick in 24:
			await physics_frame
	var full := await slide(100)
	var weak := await slide(20)
	check(weak > full, "A weaker shield allows more travel")
	reset()
	pilot.position.x = 378
	duel.shields = 20
	await physics_frame
	await physics_frame
	shoot(Vector3.LEFT * 12)
	var bounced := false
	for tick in 36:
		await physics_frame
		check(pilot.position.x < 381, "Contain the craft at the eastern wall")
		bounced = bounced or pilot.velocity.x < 0
	check(bounced, "Wall absorbs and reflects beam momentum")
	reset()
	duel.shields = 5
	await physics_frame
	await physics_frame
	shoot(Vector3.LEFT * 12)
	check(duel.state == Duel.State.LOST and pilot.velocity.is_zero_approx(), "Game over stops flight")
	reset()
	if not failed:
		print("Beam momentum checks passed")
	quit(int(failed))
