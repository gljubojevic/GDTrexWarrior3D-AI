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


func check_projection() -> void:
	var display = duel.get_node("Instruments").display
	check(not display.miniature.materials.is_empty(), "Projected Manta surfaces")
	for film: ShaderMaterial in display.miniature.materials:
		check(display.shield_tint.is_equal_approx(film.get_shader_parameter("tint")),
			"Projected Manta matches the shield dial")


func reset_round() -> void:
	var event := InputEventAction.new()
	event.action = "reset_flight"
	event.pressed = true
	duel.craft._unhandled_input(event)
	check(duel.state == Duel.State.READY and duel.drone.visible, "Round reset")
	check(duel.drone.shield == 100 and duel.shields == 100, "Shield reset")
	check(duel.drone.shield == duel.drone.max_shield, "Sentinel readout reset")
	check(duel.get_node("Instruments").display.shield_fraction == 1.0, "Shield dial reset")
	check(duel.cooldown == 0 and duel.drone.cooldown == duel.drone.fire_interval, "Cooldown reset")
	check(duel.effects.get_child_count() == 0 and duel.bolts.is_empty(), "Effects reset")
	check(duel.craft.transform == duel.craft.spawn and duel.drone.transform.origin == duel.drone.spawn.origin, "Spawn")
	check(duel.craft.is_physics_processing(), "Pilot reactivated")
	check(duel.next_muzzle == 0, "Restart on left pod")
	check(duel.get_node("DuelHUD").outcome.is_empty() and duel.get_node("Instruments").show_reticle,
		"Restart clears result and restores aim")
	check(duel.drone.collision_layer == 2, "Restart restores drone collision")


func check_close_pass() -> void:
	var pilot := duel.craft
	var drone := duel.drone
	var shell: MeshInstance3D = drone.get_node("Shell/Reactor")
	var eye: MeshInstance3D = drone.get_node("Eye")
	# Replay the B / 01 overlap, then change views without moving either body.
	drone.position = pilot.position + Vector3(0.56, 1.65, 4.42)
	for view in [Duel.Flight.View.CHASE, Duel.Flight.View.FIRST_PERSON,
			Duel.Flight.View.COCKPIT, Duel.Flight.View.CHASE]:
		pilot.view = view
		await process_frame
		await process_frame
		var expected := 1.0 if view == Duel.Flight.View.CHASE else 0.0
		check(shell.transparency == expected and eye.transparency == expected,
			"Close pass visibility in view %d" % view)
	check(pilot.camera.position.is_equal_approx(pilot.chase_offset), "Full chase boom")
	var ray := PhysicsRayQueryParameters3D.create(pilot.position, drone.position, 2)
	check(duel.get_world_3d().direct_space_state.intersect_ray(ray).get("collider") == drone,
		"Faded Sentinel remains hittable")
	drone.position.x += 5.0
	await process_frame
	await process_frame
	check(shell.transparency == 0.0 and eye.transparency == 0.0, "Clear of chase boom")
	drone.position = pilot.position + Vector3(0, 0.65, -8)
	await physics_frame
	await physics_frame
	await physics_frame
	check(duel.targeted and shell.transparency == 0.0, "Forward target stays visible")
	drone.position = pilot.position + Vector3(0, 0.65, 4.0)
	await physics_frame
	await physics_frame
	await process_frame
	await process_frame
	check(eye.transparency == 1.0, "Repeat close pass")
	reset_round()
	check(shell.transparency == 0.0 and eye.transparency == 0.0, "Reset clears fade")


func run() -> void:
	duel = preload("res://arenas/district/duel.tscn").instantiate()
	root.add_child(duel)
	await physics_frame
	await physics_frame
	check(duel.state == Duel.State.READY, "Wait for input")
	check(duel.drone.position.distance_to(duel.craft.position) > 60, "Spawn separation")
	await check_close_pass()
	# Exercise the presentation independently of the AI's shot interval.
	var projection = duel.get_node("Instruments").display.miniature
	var hud = duel.get_node("DuelHUD")
	check(not hud.hull_parts.is_empty(), "Chase model available for shield feedback")
	duel.damage_drone(duel.drone, 10)
	check(not projection.is_processing(), "Drone damage leaves the Manta clear")
	duel.damage_player(25)
	check_projection()
	check(hud.hull_parts[0].material_overlay == hud.hull_glow, "Chase shield sweep")
	duel.craft.view = Duel.Flight.View.FIRST_PERSON
	for film: ShaderMaterial in projection.materials:
		check(film.get_shader_parameter("hit") == 1.0, "Immediate red flash")
	for i in 18:
		await physics_frame
	check(projection.is_visible_in_tree() and not duel.craft.hull.visible, "Hit survives view switch")
	var strength: float = projection.materials[0].get_shader_parameter("hit")
	check(strength > 0 and strength < 1, "Flash fades gradually")
	duel.damage_player(25)
	check(projection.materials[0].get_shader_parameter("hit") == 1.0, "Second hit restarts flash")
	duel.shields = 75
	duel.player_shield_changed.emit(duel.shields)
	for i in 45:
		await physics_frame
	check_projection()
	check(projection.materials[0].get_shader_parameter("hit") == 0.0, "Fade ends at live tint")
	duel.damage_player(25)
	reset_round()
	check(hud.hull_parts[0].material_overlay == null, "Restart clears chase sweep")
	check(not projection.is_processing() and projection.materials[0].get_shader_parameter("hit") == 0.0,
		"Restart clears a pending flash")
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
			check(duel.drone.shield == 80 - shot * 20, "Pod %d in view %d" % [shot, mode])
			check(hud.markers[duel.drone].clear_view and hud.markers[duel.drone].enemy.shield == duel.drone.shield, "Visible shield after hit in view %d" % mode)
			var point := duel.craft.camera.unproject_position(duel.drone.global_position)
			var panel: Rect2 = hud.shield_rect(point, 96.0)
			check(panel.has_area() and panel.end.y < point.y - 96, "Shield clears warning")
			var impact := duel.effects.get_child(-2) as Duel.Impact
			check(impact != null and impact.target == duel.drone, "Shield ripple in view %d" % mode)
			var beam := duel.effects.get_child(-1) as MeshInstance3D
			var start: Vector3 = beam.position + beam.basis.z * beam.mesh.size.z * 0.5
			var expected := duel.muzzles[shot].global_position
			check(start.distance_to(expected) < 0.001, "Beam origin in view %d" % mode)
		Input.action_release("fire")
		duel.craft.rotate_y(PI)
		for frame in 3:
			await physics_frame
		check(not hud.markers[duel.drone].clear_view, "Rear shield hidden in view %d" % mode)
	check(not hud.shield_rect(Vector2(-1, 200), 18).has_area(), "Offscreen shield hidden")
	check(not hud.shield_rect(Vector2(400, 40), 50).has_area(), "No space above warning")
	# A ray ending in open air must not generate a wall impact.
	reset_round()
	duel.craft.position = Vector3(-78, 2.4, 110)
	await physics_frame
	duel.pulse()
	check(duel.effects.get_child_count() == 1, "Only the beam should spawn on a clear miss")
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
	var sparks := duel.effects.get_child(-2) as Duel.Impact
	check(sparks != null and not sparks.trails.is_empty(), "Cover impact sparks")
	for i in 45:
		await physics_frame
	Input.action_release("fire")
	check(duel.drone.shield == 100 and duel.shields == 100 and duel.bolts.is_empty(), "Cover blocks both weapons")
	check(not hud.markers[duel.drone].clear_view, "Central block hides Sentinel shield")
	check(not is_instance_valid(sparks), "Sparks expire")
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
	check(duel.drone.shield > 0, "Opening volley should not win without aiming")
	reset_round()
	duel.state = Duel.State.ACTIVE
	for i in 120:
		await physics_frame
	check(not duel.bolts.is_empty(), "Live enemy projectile")
	reset_round()
	duel.state = Duel.State.ACTIVE
	var display = duel.get_node("Instruments").display
	var previous_color: Color = display.shield_tint
	var previous_charge: int = duel.shields
	for i in 2700:
		await physics_frame
		if duel.shields != previous_charge:
			check_projection()
			check(display.shield_tint != previous_color, "Each hit changes the projection")
			previous_charge = duel.shields
			previous_color = display.shield_tint
		if duel.state == Duel.State.LOST:
			break
	check(duel.state == Duel.State.LOST and duel.shields == 0, "Defeat")
	check(duel.drone.visible and duel.effects.get_child_count() == 0, "Surviving drone stays intact")
	check(duel.get_node("DuelHUD").outcome == "GAME OVER", "Defeat banner")
	check(duel.get_node("Instruments").display.shield_fraction == 0.0, "Empty shield dial")
	reset_round()
	check_projection()
	check(display.shield_tint == display.LIGHT, "Reset restores cyan")
	duel.damage_drone(duel.drones[1], 100)
	check(duel.state != Duel.State.WON, "First kill keeps the duel open")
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
	check(not hud.markers[duel.drone].is_visible(), "Destroyed Sentinel loses shield readout")
	check(duel.get_node("DuelHUD").outcome == "ARENA CLEAR" and not duel.get_node("Instruments").show_reticle,
		"Victory clears the sight line")
	check(duel.drone.collision_layer == 0 and duel.bolts.is_empty(), "Victory stops combat")
	var burst := duel.effects.get_node("SentinelBurst") as Node3D
	check(burst.global_transform.is_equal_approx(duel.drone.global_transform), "Burst follows final pose")
	var plume := burst.get_node("Plume") as MeshInstance3D
	var fire := plume.get_active_material(0) as ShaderMaterial
	check(fire.get_shader_parameter("frames") is Texture2D and fire.get_shader_parameter("flow_map") is Texture2D,
		"Fire and motion textures are bound")
	var piece := burst.get_node("Armor").get_child(0) as MeshInstance3D
	var start_pose := piece.transform
	for i in 8:
		await physics_frame
	check(not piece.transform.is_equal_approx(start_pose), "Armor moves during victory")
	reset_round()
	await physics_frame
	check(not is_instance_valid(burst) and not is_instance_valid(piece) and not is_instance_valid(plume),
		"Restart frees fire, smoke and debris")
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
