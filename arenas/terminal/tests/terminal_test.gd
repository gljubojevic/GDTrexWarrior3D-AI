extends SceneTree

const Duel = preload("res://combat/duel.gd")
var duel: Duel
var failed := false


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition and not failed:
		push_error(message)
		failed = true


func reset() -> void:
	var event := InputEventAction.new()
	event.action = "reset_flight"
	event.pressed = true
	duel.craft._unhandled_input(event)


func run() -> void:
	duel = preload("res://arenas/terminal/terminal.tscn").instantiate()
	root.add_child(duel)
	await physics_frame
	await physics_frame
	var pilot := duel.craft
	check(pilot.position.z == 500 and duel.pad.radius == 7, "Terminal spawn and shield pad")
	check(duel.drone.cell(pilot.position) == Vector2i(0, 125), "Terminal grid scale")
	check(duel.drone.grid.is_point_solid(Vector2i(-21, 44)), "Landing pier in route grid")
	for mode in Duel.Flight.View.size():
		for lane in [-139, 0, 147]:
			reset()
			pilot.view = mode as Duel.Flight.View
			pilot.position.x = lane
			pilot.position.z = 480
			pilot.velocity = Vector3.FORWARD * pilot.top_speed
			Input.action_press("thrust")
			for i in 960:
				await physics_frame
				check(not pilot.is_on_wall() and pilot.is_on_floor(), "Blocked at %s" % pilot.position)
				if pilot.position.z < -475:
					break
			Input.action_release("thrust")
			check(pilot.position.z < -475, "Full-speed lane %d" % lane)
	reset()
	pilot.position = Vector3(-139, 2.4, 176)
	duel.drone.position = Vector3(0, 4.05, 176)
	duel.state = Duel.State.ACTIVE
	for i in 480:
		await physics_frame
		if duel.drone.sighted and duel.drone.position.distance_to(pilot.position) < 40:
			break
	check(duel.drone.sighted and duel.drone.position.distance_to(pilot.position) < 40, "Pursuit around pier")
	duel.damage_player(100)
	check(duel.state == Duel.State.LOST, "Defeat")
	reset()
	check(duel.shields == 100 and duel.bolts.is_empty() and duel.cooldown == 0, "Round reset")
	for enemy in duel.drones:
		check(duel.state != duel.State.WON, "Surviving drone keeps round open")
		duel.damage_drone(enemy, enemy.max_shield)
	check(duel.state == Duel.State.WON, "Victory")
	reset()
	check(duel.drone.shield == 100 and duel.effects.get_child_count() == 0, "Clean terminal restart")
	if not failed:
		print("Terminal checks passed")
	quit(1 if failed else 0)
