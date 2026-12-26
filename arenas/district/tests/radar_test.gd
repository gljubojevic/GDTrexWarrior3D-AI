extends SceneTree

const Duel = preload("res://combat/duel.gd")
const Radar = preload("res://ui/forward_radar.gd")
var duel: Duel
var radar: Radar
var failed := false


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, label: String) -> void:
	if not condition:
		push_error("%s / %s" % [Duel.Flight.View.keys()[duel.craft.view], label])
		failed = true


func move(action: StringName, frames: int) -> void:
	Input.action_press(action)
	for i in frames:
		await physics_frame
	Input.action_release(action)


func restart() -> void:
	var event := InputEventAction.new()
	event.action = "reset_flight"
	event.pressed = true
	duel.craft._unhandled_input(event)


func run() -> void:
	duel = preload("res://arenas/district/duel.tscn").instantiate()
	root.add_child(duel)
	radar = duel.get_node("Instruments").radar
	await physics_frame
	await physics_frame
	var pilot := duel.craft
	for view in Duel.Flight.View.size():
		pilot.view = view as Duel.Flight.View
		restart()
		var start := pilot.position
		var ahead := start + Vector3.FORWARD * 50
		check(radar.project(ahead).is_equal_approx(Vector2.UP * Radar.RADIUS / 2), "Half range")
		check(not radar.covers(radar.project(start + Vector3.BACK)), "Rear hidden")
		for side in [-1, 1]:
			restart()
			await move("yaw_right" if side == 1 else "yaw_left", 24)
			var point := radar.project(ahead)
			check(radar.covers(point) and point.x * side < 0, "Inside opposite edge")
			await move("yaw_right" if side == 1 else "yaw_left", 2)
			check(not radar.covers(radar.project(ahead)), "Beyond 60 degrees")
			await move("yaw_left" if side == 1 else "yaw_right", 3)
			check(radar.covers(radar.project(ahead)), "Turn back into range")
			restart()
			var near := start + Vector3.FORWARD * 3
			await move("strafe_right" if side == 1 else "strafe_left", 30)
			check(radar.covers(radar.project(near)), "Strafe inside")
			await move("strafe_right" if side == 1 else "strafe_left", 10)
			point = radar.project(near)
			check(not radar.covers(point) and point.x * side < 0, "Strafe outside")
		restart()
		var far := start + Vector3.FORWARD * 96
		check(radar.covers(radar.project(far)), "Inside 100 m")
		await move("reverse", 34)
		check(not radar.covers(radar.project(far)), "Reverse beyond 100 m")
		check(not radar.covers(radar.project(start + Vector3.BACK * 20)), "Reverse stays nose-up")
	if not failed:
		print("Radar checks passed in all three views")
	quit(int(failed))
