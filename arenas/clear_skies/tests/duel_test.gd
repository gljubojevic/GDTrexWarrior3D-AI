extends SceneTree

const Duel = preload("res://combat/duel.gd")
const Arena = preload("res://arenas/clear_skies/clear_skies.gd")
var duel: Duel
var failed := false


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition and not failed:
		push_error(message)
		failed = true


func advance(frames: int) -> void:
	for i in frames:
		await physics_frame


func restart() -> void:
	var event := InputEventAction.new()
	event.action = "reset_flight"
	event.pressed = true
	duel.craft._unhandled_input(event)
	check(duel.state == Duel.State.READY and duel.drone.transform.origin == duel.drone.spawn.origin, "Spawn")
	check(duel.shields == 100 and duel.drone.shield == 100 and duel.bolts.is_empty(), "Clean restart")
	check(duel.cooldown == 0 and duel.drone.cooldown == duel.drone.fire_interval, "Weapon cooldowns")
	check(duel.pad.remaining == 0 and duel.cell.phase == Duel.Cell.Phase.LIVE, "Pickup and cell reset")


func follow(target: Vector3) -> void:
	var enemy := duel.drone
	for tick in 1300:
		enemy.pursue(target, 1.0 / 60)
		await physics_frame
		var point := enemy.position
		var clearance := point.y - Arena.height_at(point.x, point.z)
		check(absf(clearance - 4.05) < 0.05, "Drone ground clearance at %s" % point)
		if enemy.sighted and point.distance_to(target) < enemy.attack_distance + 1:
			print("Reached ", target, " from ", point, " in ", tick + 1, " ticks")
			return
	check(false, "Pursuit stalled at %s en route to %s" % [enemy.position, target])


func run() -> void:
	duel = preload("res://arenas/clear_skies/duel.tscn").instantiate()
	root.add_child(duel)
	current_scene = duel
	await advance(3)
	restart()
	# Exercise routing without killing a stationary pilot between checkpoints.
	duel.set_physics_process(false)
	for target: Vector3 in [Vector3(-64, 14.4, 212), Vector3(-64, 14.4, -212),
			Vector3(64, 14.4, 15), Vector3(-64, 2.4, 28)]:
		await follow(target)
		if failed:
			quit(1)
			return
	duel.set_physics_process(true)
	restart()
	duel.craft.position = duel.pad.position + Vector3.UP * 2.4
	duel.state = Duel.State.ACTIVE
	duel.damage_player(60)
	await advance(3)
	check(duel.shields == 90 and duel.pad.remaining > 0, "High deck recharge")
	restart()
	duel.craft.position = Vector3(-74, 2.4, 22)
	duel.drone.position = Vector3(-64, 4.05, -18)
	Input.action_press("fire")
	await advance(3)
	Input.action_release("fire")
	check(duel.cell.phase == Duel.Cell.Phase.ARMED, "Pulse arms the hall cell")
	await advance(64)
	check(duel.cell.phase == Duel.Cell.Phase.SPENT and duel.drone.shield == 20 and duel.shields == 100,
		"Hall blast reaches the Sentinel alone")
	restart()
	duel.state = Duel.State.ACTIVE
	for i in 2700:
		await physics_frame
		if duel.state == Duel.State.LOST:
			break
	check(duel.state == Duel.State.LOST, "Uphill bolts reach spawn")
	restart()
	for enemy in duel.drones:
		if enemy != duel.drone:
			duel.damage_drone(enemy, enemy.max_shield)
	Input.action_press("fire")
	for i in 360:
		var aim := duel.drone.position
		aim.y = duel.craft.position.y
		duel.craft.look_at(aim)
		await physics_frame
		if duel.state == Duel.State.WON:
			break
	Input.action_release("fire")
	check(duel.state == Duel.State.WON, "Downhill pulses defeat Sentinel")
	restart()
	if not failed:
		print("Clear skies duel checks passed")
	quit(int(failed))
