extends SceneTree

const Duel = preload("res://combat/duel.gd")
var duel: Duel
var failed := false


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		failed = true


func reset_round() -> void:
	var event := InputEventAction.new()
	event.action = "reset_flight"
	event.pressed = true
	duel.craft._unhandled_input(event)
	check(duel.state == Duel.State.READY and duel.drone.visible, "Round reset")
	check(duel.armor == 100 and duel.shields == 100, "Shield reset")
	check(duel.cooldown == 0 and duel.drone.cooldown == duel.drone.fire_interval, "Cooldown reset")
	check(duel.effects.get_child_count() == 0 and duel.bolts.is_empty(), "Effects reset")
	check(duel.craft.transform == duel.craft.spawn and duel.drone.transform.origin == duel.drone.spawn.origin, "Spawn")
	check(duel.craft.is_physics_processing(), "Pilot reactivated")
	check(duel.next_muzzle == 0, "Restart on left pod")


func run() -> void:
	duel = preload("res://combat/duel.tscn").instantiate()
	root.add_child(duel)
	await physics_frame
	await physics_frame
	check(duel.state == Duel.State.READY, "Wait for input")
	check(duel.drone.position.distance_to(duel.craft.position) > 60, "Spawn separation")
	# Show the same stationary target to all views, including from the deck.
	for mode in 3:
		reset_round()
		duel.craft.view = mode as Duel.Flight.View
		duel.craft.position = Vector3(-50, 4.9, 20)
		duel.drone.position = Vector3(-50, 3.05, 8)
		await physics_frame
		Input.action_press("fire")
		for shot in 2:
			for frame in 20:
				await physics_frame
				if duel.next_muzzle != shot:
					break
			check(duel.armor == 80 - shot * 20, "Pod %d in view %d" % [shot, mode])
			var beam := duel.effects.get_child(-1) as MeshInstance3D
			var start: Vector3 = beam.position + beam.basis.z * beam.mesh.size.z * 0.5
			var expected := duel.muzzles[shot].global_position
			check(start.distance_to(expected) < 0.001, "Beam origin in view %d" % mode)
		Input.action_release("fire")
	# Opposite sides of the central block. Shots must strike the building.
	reset_round()
	duel.craft.position = Vector3(-38, 2.4, 0)
	duel.craft.rotation.y = -PI / 2
	duel.drone.position = Vector3(38, 3.05, 0)
	await physics_frame
	duel.launch_bolt()
	Input.action_press("fire")
	await physics_frame
	check(duel.next_muzzle == 1, "Miss should also alternate")
	for i in 45:
		await physics_frame
	Input.action_release("fire")
	check(duel.armor == 100 and duel.shields == 100 and duel.bolts.is_empty(), "Cover blocks both weapons")
	for i in 480:
		await physics_frame
		if duel.drone.sighted and duel.drone.position.distance_to(duel.craft.position) < duel.drone.attack_distance + 2:
			break
	check(duel.drone.position.distance_to(duel.craft.position) < duel.drone.attack_distance + 2, "Route around block at %s" % duel.drone.position)
	reset_round()
	# Firing straight from spawn should require a course correction to win.
	Input.action_press("fire")
	for i in 190:
		await physics_frame
	Input.action_release("fire")
	check(duel.armor > 0, "Opening volley should not win without aiming")
	reset_round()
	duel.state = Duel.State.ACTIVE
	for i in 120:
		await physics_frame
	check(not duel.bolts.is_empty(), "Live enemy projectile")
	reset_round()
	duel.state = Duel.State.ACTIVE
	for i in 600:
		await physics_frame
		if duel.state == Duel.State.LOST:
			break
	check(duel.state == Duel.State.LOST and duel.shields == 0, "Defeat")
	reset_round()
	Input.action_press("fire")
	for i in 240:
		var target := duel.drone.position
		target.y = duel.craft.position.y
		duel.craft.look_at(target)
		await physics_frame
		if duel.state == Duel.State.WON:
			break
	Input.action_release("fire")
	check(duel.state == Duel.State.WON and not duel.drone.visible, "Victory")
	reset_round()
	for x in [-78, -38, 38, 78]:
		duel.drone.position = Vector3(x, 3.05, -108 if abs(x) == 78 else -62)
		duel.craft.position = Vector3(x, 2.4, 120 if abs(x) == 78 else 77)
		duel.state = Duel.State.ACTIVE
		var goal := 80 if abs(x) == 78 else 37
		for i in 480:
			await physics_frame
			if duel.drone.position.z >= goal:
				break
		check(duel.drone.position.z >= goal, "Pursuit on lane %d" % x)
		reset_round()
	# A drone starting inside the warehouse must go around the long divider.
	duel.craft.position = Vector3(-78, 2.4, 0)
	duel.state = Duel.State.ACTIVE
	for i in 480:
		await physics_frame
		if duel.drone.sighted and duel.drone.position.x < -65:
			break
	check(duel.drone.sighted and duel.drone.position.x < -65, "Pursuit through cross street")
	reset_round()
	if not failed:
		print("Duel checks passed")
	quit(1 if failed else 0)
