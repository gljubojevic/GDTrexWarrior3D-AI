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


func run() -> void:
	duel = preload("res://arenas/district/duel.tscn").instantiate()
	root.add_child(duel)
	await physics_frame
	await physics_frame
	for direction: int in [1, -1]:
		await fly_dip(direction)
	quit(1 if failed else 0)


func fly_dip(direction: int) -> void:
	var pilot := duel.craft
	var drone := duel.drone
	var reset := InputEventAction.new()
	reset.action = "reset_flight"
	reset.pressed = true
	pilot._unhandled_input(reset)
	pilot.position = Vector3(38, 2.4, 55 * direction)
	pilot.rotation.y = PI if direction < 0 else 0
	pilot.velocity = -pilot.basis.z * pilot.top_speed
	drone.position = Vector3(38, 4.05, 98 * direction)
	var lost := -1
	var regained := -1
	var low := pilot.position.y
	var space := duel.get_world_3d().direct_space_state
	Input.action_press("thrust")
	for tick in 103:
		# The duel samples the moving craft before advancing the Sentinel.
		var eye := drone.position
		await physics_frame
		check(pilot.is_on_floor() and not pilot.is_on_wall(), "Lost road at %s" % pilot.position)
		check(pilot.chase_fraction > 0.99, "Chase camera obstructed on grade")
		low = minf(low, pilot.position.y)
		if not drone.sighted:
			check(eye.distance_to(pilot.position) < 80, "Left firing range")
			if lost < 0:
				lost = tick
				var ray := PhysicsRayQueryParameters3D.create(eye, pilot.position, 1)
				var hit := space.intersect_ray(ray)
				var point: Vector3 = hit.get("position", Vector3.ZERO)
				check(point.z * direction > 15 and point.y <= 0.01, "Expected cover from road lip")
		elif lost >= 0 and regained < 0:
			regained = tick
	Input.action_release("thrust")
	check(low < -2 and absf(pilot.position.y - 2.4) < 0.02, "Incomplete descent or climb")
	check(lost > 0 and regained > lost, "Expected temporary cover in the dip")
	# Brake beyond the ruins and let the drone fly through both openings.
	Input.action_press("brake")
	for tick in 180:
		await physics_frame
		check(drone.get_slide_collision_count() == 0, "Sentinel struck the ruins")
	Input.action_release("brake")
	check(drone.position.z * direction < -26 and drone.sighted, "Sentinel failed to follow")
	print("Direction ", direction, " low ", low, " sight changes ", [lost, regained],
		" drone finish ", drone.position)
