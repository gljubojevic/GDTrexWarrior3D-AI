extends SceneTree

const Flight = preload("res://vehicles/flight.gd")
const Arena = preload("res://arenas/clear_skies/clear_skies.gd")
var pilot: Flight
var failed := false
var highest := 0.0
var closest := INF


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, why: String) -> void:
	if not condition and not failed:
		push_error(why)
		failed = true


func run() -> void:
	var scene := preload("res://arenas/clear_skies/flight_loop.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	pilot = scene.get_node("Craft")
	await physics_frame
	for view in Flight.View.size():
		pilot.view = view as Flight.View
		for side in [-1, 1]:
			for start in [66, 78, 90, 102, 114, 28, -24]:
				await jump(side, start)
	print("Peak camera Y under trusses ", highest, " minimum chase fraction ", closest)
	check(closest > 0.99, "Chase boom retracted")
	if not failed:
		print("42 full-speed jumps passed")
	quit(int(failed))


func jump(side: int, start: int) -> void:
	# Positive starts approach the near portal. Negative starts approach the far exit.
	pilot.position = Vector3(-64, Arena.height_at(-64, start) + 2.4, side * start)
	pilot.rotation.y = PI if side < 0 else 0.0
	pilot.velocity = Vector3.ZERO
	for i in 4:
		await physics_frame
	pilot.velocity = -pilot.basis.z * pilot.top_speed
	Input.action_press("thrust")
	Input.action_press("hop")
	var airborne := false
	for i in 95:
		await physics_frame
		Input.action_release("hop")
		airborne = airborne or not pilot.is_on_floor()
		var camera := pilot.camera.global_position
		if absf(camera.z) <= Arena.HALL:
			highest = maxf(highest, camera.y)
			check(camera.y < Arena.TRUSS_Y - 1.25, "Camera reaches trusses at %s from %d" % [camera, start])
		closest = minf(closest, pilot.chase_fraction)
		check(not pilot.is_on_wall() and not pilot.is_on_ceiling(), "Clipped portal at %s" % pilot.position)
	Input.action_release("thrust")
	check(airborne and pilot.is_on_floor(), "Jump or landing failed at %d" % start)
