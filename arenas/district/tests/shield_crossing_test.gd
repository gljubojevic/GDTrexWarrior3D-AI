extends SceneTree

const Duel = preload("res://combat/duel.gd")
const HUD = preload("res://combat/duel_hud.gd")
var duel: Duel
var hud: HUD
var failed := false
var capture_dir := ""


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition and not failed:
		push_error(message)
		failed = true


func advance(frames: int) -> void:
	for i in frames:
		await physics_frame


func capture(label: String) -> void:
	if capture_dir.is_empty():
		return
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	check(frame.save_png(capture_dir.path_join(label + ".png")) == OK, "Save " + label)


func shoot(enemy: Duel.Sentinel) -> void:
	duel.trace_cannon(duel.craft.position + Vector3.UP * 0.65)
	check(duel.target == enemy, "Cannon locks " + enemy.name)
	duel.pulse()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		capture_dir = args[0]
		if DisplayServer.get_name() == "headless" or not capture_dir.is_absolute_path() or DirAccess.dir_exists_absolute(capture_dir) or DirAccess.make_dir_recursive_absolute(capture_dir) != OK:
			push_error("Use a graphical build and a new absolute capture folder")
			quit(1)
			return
	duel = preload("res://arenas/district/tests/shield_crossing.tscn").instantiate()
	root.add_child(duel)
	current_scene = duel
	# Drive the paths and fire the real pods manually so each view sees the same crossing.
	duel.set_physics_process(false)
	hud = duel.get_node("DuelHUD")
	var lead := duel.drone
	var wing: Duel.Sentinel = duel.get_node("Sentinel2")
	await advance(8)
	for view in Duel.Flight.View.size():
		var prefix: String = Duel.Flight.View.keys()[view].to_lower() + "_"
		duel.craft.view = view as Duel.Flight.View
		duel.restart()
		duel.state = Duel.State.ACTIVE
		await advance(4)
		check(lead.shield == 100 and wing.shield == 80, "Different maxima restored")
		check(hud.markers.size() == 2 and duel.effects.get_child_count() == 0, "Clean reset")
		await capture(prefix + "start")
		for tick in 61:
			lead.position.x = lerpf(-46, -30, tick / 60.0)
			wing.position.x = -76 - lead.position.x
			duel.trace_cannon(duel.craft.position + Vector3.UP * 0.65)
			await advance(1)
			var a := hud.markers[lead].bounds
			var b := hud.markers[wing].bounds
			check(a.has_area() and b.has_area() and not a.intersects(b), "Separate bars at tick %d in view %d" % [tick, view])
			if tick == 24:
				await capture(prefix + "cross")
			if tick == 30:
				shoot(lead)
				check(lead.shield == 80 and wing.shield == 80 and wing.hits == 0, "Nearest hull takes pulse")
		check(hud.markers[lead].point.x > hud.markers[wing].point.x, "Drones traded sides")
		wing.position.x = -38
		await advance(3)
		shoot(wing)
		check(wing.shield == 60 and lead.shield == 80 and lead.hits == 1, "Only wing loses shield")
		await advance(4)
		await capture(prefix + "hit")
		for i in 3:
			await advance(14)
			shoot(wing)
		await advance(6)
		check(duel.state == Duel.State.ACTIVE and not wing.visible and wing.collision_layer == 0, "Survivor continues")
		check(not hud.markers[wing].bounds.has_area() and hud.markers[lead].is_visible(), "No dead label")
		await capture(prefix + "down")
		duel.damage_drone(lead, lead.shield)
		check(duel.state == Duel.State.WON, "Last drone wins the round for the pilot")
		duel.restart()
		await advance(3)
		check(lead.hits == 0 and wing.hits == 0 and hud.markers[wing].is_visible(), "Restart restores wing")
	# Only one drone is within the cell's blast. Reset also clears surviving bolts.
	duel.state = Duel.State.ACTIVE
	wing.position = duel.cell.position + Vector3.RIGHT * 4
	duel.launch_bolt(wing)
	check(duel.bolts.back().position == wing.position, "Bolt originates at the firing drone")
	duel.detonate()
	check(wing.shield == 0 and lead.shield == 100 and duel.state == Duel.State.ACTIVE, "Local blast damage")
	duel.restart()
	check(duel.bolts.is_empty() and wing.shield == wing.max_shield, "Clear bolts and restore blast victim")
	if not failed:
		print("Two-Sentinel crossing passed in all three views")
	quit(int(failed))
