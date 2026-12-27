extends SceneTree

const Duel = preload("res://combat/duel.gd")
const Cell = Duel.Cell
var duel: Duel
var failed := false


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		failed = true


func advance(frames: int) -> void:
	for i in frames:
		await physics_frame


func reset_round() -> void:
	var event := InputEventAction.new()
	event.action = "reset_flight"
	event.pressed = true
	duel.craft._unhandled_input(event)
	check(duel.pad.remaining == 0 and not duel.pad.occupied, "Pad reset")
	check(duel.cell.phase == Cell.Phase.LIVE and duel.cell.collision_layer == 8, "Cell reset")
	check(not duel.cell.shock.visible and duel.cell.remaining == 0, "Blast cleared")


func run() -> void:
	duel = preload("res://arenas/district/duel.tscn").instantiate()
	root.add_child(duel)
	await advance(3)
	# Fire-height sight lines through the ruins and behind both rows of pillars.
	var space := duel.get_world_3d().direct_space_state
	for x: int in [23, 38, 53]:
		var sight := PhysicsRayQueryParameters3D.create(Vector3(x, 3, 7), Vector3(x, 3, -7), 1)
		check(space.intersect_ray(sight).is_empty() == (x == 38), "Ruins cover at X %d" % x)
	var display = duel.get_node("Instruments").display
	var pad := duel.pad
	check(pad.radius == 6.0, "District shield pad radius")
	var road := pad.position + Vector3.UP * 2.4
	check(pad.collect(road, 0, 0) == 0 and pad.remaining == 0, "Preserve charge at full shield")
	check(pad.collect(road + Vector3.UP * 4, 80, 0) == 0, "Jump over pickup")
	check(pad.collect(road, 80, 0) == 50, "Recharge limit")
	pad.collect(duel.craft.position, 80, 1)
	check(pad.collect(road, 80, 1) == 0, "Cooldown")
	check(pad.collect(road, 80, 12) == 0, "No repeat while parked")
	pad.collect(duel.craft.position, 80, 0)
	check(pad.collect(road, 12, 0) == 12, "Clamp to missing shield")

	# Take a real bolt on the boulevard, then fly over the pad.
	reset_round()
	duel.craft.position.x = pad.position.x
	duel.state = Duel.State.ACTIVE
	await advance(153)
	check(duel.shields == 95, "Incoming bolt")
	check(is_equal_approx(display.shield_fraction, 0.95), "Shield dial after incoming bolt")
	Input.action_press("thrust")
	# A beam pushes us back before thrust can carry us across the pad.
	for tick in 95:
		await physics_frame
		if pad.remaining > 0:
			break
	Input.action_release("thrust")
	check(duel.shields == 100 and pad.remaining > 11, "Drive-through recharge")
	check(is_equal_approx(display.shield_fraction, 1.0), "Shield dial after drive-through recharge")

	# A drone positioned inside the radius takes damage, but a distant pilot does not.
	reset_round()
	duel.craft.position = Vector3(-38, 2.4, 14)
	duel.craft.look_at(Vector3(-45, 2.4, -12))
	await advance(3)
	check(duel.cell_targeted, "Warehouse shot")
	Input.action_press("fire")
	await advance(2)
	Input.action_release("fire")
	check(duel.cell.phase == Cell.Phase.ARMED, "Pulse arms the cell")
	await advance(30)
	check(duel.drone.shield == 100, "Blast warning")
	await advance(32)
	check(duel.drone.shield == 20 and duel.shields == 100, "Blast hurts drone only")
	check(duel.cell.phase == Cell.Phase.SPENT, "Cell spent")
	duel.cell.arm()
	check(duel.cell.phase == Cell.Phase.SPENT, "Single use")
	reset_round()
	duel.cell.arm()
	duel.state = Duel.State.ACTIVE
	await advance(10)
	reset_round()
	await advance(62)
	check(duel.drone.shield == 100 and duel.shields == 100, "Cancelled fuse")

	check(not duel.cell.reaches(Vector3(-57, 3.05, -12)), "Column stops blast")
	check(not duel.cell.reaches(Vector3(-28, 3.05, -12)), "Outside radius")
	duel.craft.position = Vector3(-38, 2.4, -12)
	duel.state = Duel.State.ACTIVE
	duel.cell.arm()
	await advance(62)
	check(duel.shields == 20 and duel.drone.shield == 20, "Blast hits both")
	check(is_equal_approx(display.shield_fraction, 0.2), "Shield dial after blast hits both")
	reset_round()
	duel.damage_drone(duel.drones[1], 100)
	duel.damage_drone(duel.drone, 20)
	duel.detonate()
	check(duel.state == Duel.State.WON, "Blast victory")
	check(duel.effects.has_node("SentinelBurst"), "Power cell breaks the Sentinel")
	await advance(60)
	check(duel.effects.get_child_count() == 0 and duel.state == Duel.State.WON, "Burst expires before restart")
	reset_round()
	duel.craft.position = Vector3(-38, 2.4, -12)
	duel.damage_player(25)
	duel.detonate()
	check(duel.state == Duel.State.LOST, "Self damage defeat")
	check(not duel.effects.has_node("SentinelBurst"), "No burst for surviving Sentinel")
	reset_round()
	duel.craft.position = Vector3(-38, 2.4, -12)
	duel.damage_player(25)
	duel.damage_drone(duel.drone, 20)
	duel.state = Duel.State.ACTIVE
	duel.cell.arm()
	await advance(62)
	check(duel.shields == 0 and duel.drone.shield == 0 and duel.state == Duel.State.LOST,
		"Simultaneous lethal blast counts as defeat")
	check(duel.get_node("DuelHUD").outcome == "GAME OVER" and not duel.drone.visible,
		"Mutual destruction shows defeat")
	check(duel.cell.shock.visible and duel.effects.has_node("SentinelBurst"), "Both bursts play")
	reset_round()
	await advance(65)
	check(duel.effects.get_child_count() == 0 and duel.state == Duel.State.READY,
		"Restart cancels both bursts without delayed effects")
	if not failed:
		print("Tactics checks passed")
	quit(1 if failed else 0)
