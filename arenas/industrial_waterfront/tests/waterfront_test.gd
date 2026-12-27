extends SceneTree

const FlightBlur = preload("res://arenas/industrial_waterfront/flight_blur.gd")
const Weather = preload("res://arenas/shared/weather.gd")
const Wetness = preload("res://arenas/industrial_waterfront/wetness.gd")
const Duel = preload("res://combat/duel.gd")
const FlightDisplay = preload("res://ui/flight_display.gd")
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


func check_maps(model: MeshInstance3D, slot: String, preset: ShaderMaterial, scale_m: float, overhead := false) -> void:
	check(not preset.get_shader_parameter("bay_details"), "Base preset must stay reusable")
	for i in model.mesh.get_surface_count():
		if model.mesh.surface_get_material(i).resource_name != slot:
			continue
		var finish := model.get_active_material(i) as ShaderMaterial
		if finish == null:
			check(false, "Missing mapped material " + slot)
			return
		check(finish != preset and finish.get_shader_parameter("bay_details"), "Local overrides " + slot)
		check(finish.get_shader_parameter("use_maps") and finish.get_shader_parameter("tile_metres") == scale_m,
			"Physical scale " + slot)
		var tint: Variant = finish.get_shader_parameter("tint")
		check(tint is Color and tint.v > 0.1, "Valid color tint " + slot)
		if slot == "Ochre":
			check(finish.get_shader_parameter("bridge") == overhead, "Correct corrosion pattern")
		for channel in ["base_map", "normal_map", "arm_map"]:
			var tex := finish.get_shader_parameter(channel) as Texture2D
			check(tex != null and tex == preset.get_shader_parameter(channel) and tex.get_size() == Vector2(2048, 2048),
				"Shared 2K map %s on %s" % [channel, slot])
		return
	check(false, "Missing map slot " + slot)


func check_finishes(model: MeshInstance3D, bridge: MeshInstance3D) -> void:
	var expected := {
		"WeldSteel": preload("res://arenas/industrial_waterfront/weld.gdshader"),
		"LampPolymer": preload("res://arenas/industrial_waterfront/bay_lamp.gdshader"),
		"Frost": preload("res://arenas/industrial_waterfront/materials/light_strip.gdshader"),
		"Stencil": preload("res://arenas/industrial_waterfront/materials/light_strip.gdshader"),
	}
	for i in model.mesh.get_surface_count():
		var slot := model.mesh.surface_get_material(i).resource_name
		if not expected.has(slot):
			continue
		var finish := model.get_active_material(i) as ShaderMaterial
		check(finish != null and finish.shader == expected[slot], "Bay finish " + slot)
		if slot in ["Frost", "Stencil"] and finish != null:
			var tint: Color = finish.get_shader_parameter("tint")
			check((tint.b > tint.r) == (slot == "Frost"), "Distinct lamp and sign colors")
			check(finish.get_shader_parameter("intensity") > 0.0, "Emission enabled " + slot)
			var coords: PackedVector2Array = model.mesh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV]
			if slot == "Stencil":
				var masks: PackedVector2Array = model.mesh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV2]
				var values := {}
				for mask in masks:
					values[roundi(mask.x)] = true
				# Leading zero plus the seven bars used by 1, 2, 3 and 4.
				for bits in [15, 6, 8, 2, 13, 14]:
					check(values.has(bits), "Missing sign segment mask %d" % bits)
			var bounds := Rect2()
			for uv in coords:
				bounds = bounds.expand(uv)
			check(bounds.size.distance_to(Vector2.ONE) < 0.005, "Normalized strip UVs " + slot)
		expected.erase(slot)
	check(expected.is_empty(), "Missing bay finish")
	for i in bridge.mesh.get_surface_count():
		var base := bridge.mesh.surface_get_material(i)
		if base.resource_name == "Frost":
			check(bridge.get_active_material(i) == base, "Overhead marker must keep its own emission")
			return
	check(false, "Missing crane marker")


func check_weather() -> void:
	var wetness: Wetness = duel.get_node("District").wetness
	var weather: Weather = duel.get_node("Weather")
	var pilot := duel.craft
	var dip := Vector3(0, -0.6, 364)
	var quay := Vector3(144, -1.6, 332)
	var opening := Vector3(0, 2.4, 16)
	var curb := Vector3(-50, 0, 237)
	check(wetness.water == Vector2.ZERO and wetness.sample(dip) == 0, "Dry start")
	var toggle := InputEventAction.new()
	toggle.action = "toggle_rain"
	toggle.pressed = true
	weather._unhandled_input(toggle)
	for i in 10:
		await physics_frame
	check(weather.exposed and wetness.water.x > 0 and wetness.water.x < 0.1, "Rain starts gradually")
	wetness.advance(true, 8)
	check(wetness.sample(dip) == 1 and wetness.sample(quay) == 1, "Exposed basins")
	check(wetness.sample(curb) > 0.6 and wetness.sample(Vector3(-45, 0, 237)) == 0, "Narrow runoff")
	check(wetness.sample(Vector3(-144, 24, 0)) == 0, "Viaduct shelter")
	for surface in wetness.surfaces:
		check(surface.get_shader_parameter("water") == Vector2.ONE, "Water reaches all materials")
	check(wetness.pavement.size() == 2, "Ground and high flank receive rain")
	for road in wetness.pavement:
		check(road.get_shader_parameter("raining"), "Enable impacts during rain")
	var display: FlightDisplay = duel.get_node("Instruments").display
	pilot.view = Duel.Flight.View.COCKPIT
	pilot.position = Vector3(0, 2.4, 54)
	pilot.velocity = Vector3.FORWARD * pilot.top_speed
	Input.action_press("thrust")
	for i in 65:
		await physics_frame
		if i in [19, 63]:
			check(not weather.exposed and not display.cabin.windshield.visible
				and weather.spray.amount_ratio == 0, "Dry on either side of the opening")
		if i == 37:
			check(weather.exposed and wetness.sample(opening) == 1 and weather.spray.amount_ratio > 0.9
				and display.cabin.windshield.is_visible_in_tree(), "Rain through the roof opening")
	pilot.position = Vector3(-32, 2.4, 268)
	for i in 118:
		await physics_frame
	check(not weather.exposed and wetness.sample(duel.pad.position) == 0
		and weather.spray.amount_ratio == 0 and not display.cabin.windshield.visible, "Shield pad stays dry")
	reset()
	pilot.view = Duel.Flight.View.CHASE
	pilot.position.x = -32
	pilot.velocity = Vector3.FORWARD * pilot.top_speed
	for i in 144:
		if i == 69:
			Input.action_press("hop")
		if i == 70:
			Input.action_release("hop")
		await physics_frame
		var amount := weather.spray.amount_ratio
		if i in [63, 135]:
			check(pilot.is_on_floor() and amount > 0.9, "Full spray before and after the jump")
		if i == 73:
			check(not pilot.is_on_floor() and amount > 0 and amount < 0.9, "Spray fades with clearance")
		if i == 97:
			check(not pilot.is_on_floor() and amount == 0, "No spray at the apex")
	Input.action_release("thrust")
	weather._unhandled_input(toggle)
	await physics_frame
	check(not weather.raining and wetness.sample(dip) > 0.9, "Water persists after rain")
	wetness.advance(false, 17)
	check(wetness.sample(pilot.spawn.origin) == 0 and wetness.sample(dip) > 0.5
		and wetness.sample(quay) > 0.5 and wetness.sample(curb) > 0, "Low spots dry last")
	for road in wetness.pavement:
		check(not road.get_shader_parameter("raining"), "No fresh impacts after the shower")
	reset()
	pilot.velocity = Vector3.FORWARD * pilot.top_speed
	Input.action_press("thrust")
	for i in 94:
		await physics_frame
		if i == 10:
			check(weather.spray.amount_ratio == 0, "No spray on dry apron")
	check(weather.spray.amount_ratio > 0.3 and weather.spray.amount_ratio < 0.7,
		"Retained water produces partial spray in the dip")
	Input.action_release("thrust")
	wetness.advance(false, 24)
	check(wetness.water == Vector2.ZERO, "Fully dry")
	reset()
	await physics_frame


func check_motion_blur() -> void:
	var blur: FlightBlur = duel.get_node("FlightBlur")
	var pilot := duel.craft
	var key := InputEventKey.new()
	key.physical_keycode = KEY_M
	key.pressed = true
	check(InputMap.action_has_event("cycle_motion_blur", key), "M cycles motion blur")
	check(blur.level == 0 and not blur.screen.visible, "Blur off by default")
	blur._unhandled_input(key)
	pilot.velocity = Vector3.FORWARD * 12
	for i in 2:
		await physics_frame
	check(blur.level == 1 and not blur.screen.visible, "No low-speed blur")
	pilot.velocity = Vector3.FORWARD * pilot.top_speed
	Input.action_press("thrust")
	for i in 3:
		await physics_frame
	var low: Vector3 = blur.effect.get_shader_parameter("travel")
	check(blur.screen.visible and low.length() > 0, "Low blur at speed")
	blur._unhandled_input(key)
	for mode in Duel.Flight.View.size():
		pilot.view = mode as Duel.Flight.View
		for i in 3:
			await physics_frame
		var high: Vector3 = blur.effect.get_shader_parameter("travel")
		var sector: Vector4 = blur.effect.get_shader_parameter("radar_sector")
		var viewport := blur.radar.get_viewport_rect().size
		var apex := Vector2(sector.x, sector.y) * viewport
		check(apex.is_equal_approx(blur.radar.global_position), "Blur exclusion follows radar apex")
		var radii := viewport / Vector2(sector.z, sector.w)
		check(radii.is_equal_approx(Vector2.ONE * blur.radar.RADIUS), "Radar radius survives HUD scaling")
		check(is_equal_approx(blur.effect.get_shader_parameter("radar_cos"), 0.5), "Protect 120 degree sector")
		check(high.length() > low.length(), "High blur increases sampling distance")
		check(blur.effect.get_shader_parameter("chase") == (mode == Duel.Flight.View.CHASE),
			"Chase hull protection follows camera selection")
		check(pilot.camera.attributes == null, "Focus study must not change flight camera")
	Input.action_release("thrust")
	reset()
	for i in 2:
		await physics_frame
	check(blur.level == 2 and not blur.screen.visible, "Reset stops blur and preserves preference")
	blur._unhandled_input(key)
	check(blur.level == 0, "Cycle back to off")
	pilot.view = Duel.Flight.View.CHASE


func run() -> void:
	duel = preload("res://arenas/industrial_waterfront/waterfront.tscn").instantiate()
	root.add_child(duel)
	await physics_frame
	await physics_frame
	var pilot := duel.craft
	var display: FlightDisplay = duel.get_node("Instruments").display
	await check_motion_blur()
	var air := duel.get_node("District/HallAir")
	for source in ["Steam230", "Steam186", "Dust192", "Dust160", "Dust128"]:
		var particles: GPUParticles3D = air.get_node(source)
		check(particles.emitting and particles.draw_pass_1 != null, "Active particles " + source)
		check(absf(particles.position.x) >= 36, "Keep center lane clear " + source)
	# Both endpoints are more than 200 m from the world origin.
	pilot.position = Vector3(-32, 2.4, 250)
	duel.drone.position = Vector3(-32, 4.05, 214)
	await physics_frame
	duel.launch_bolt()
	for i in 12:
		await physics_frame
	check(duel.bolts.size() == 1, "Incoming bolt survives outside the central district")
	for i in 40:
		await physics_frame
	check(duel.shields == 95 and duel.bolts.is_empty(), "Bolt hits at the hall entrance")
	reset()
	duel.drone.position = Vector3(0, 4.05, 100)
	duel.launch_bolt()
	duel.step_bolts(4.0)
	check(duel.bolts.size() == 1, "Bolt still in flight after 192 m")
	duel.step_bolts(0.25)
	check(duel.bolts.is_empty() and duel.shields == 100, "Miss expires at 200 m")
	reset()
	await check_weather()
	var pad_light: OmniLight3D = duel.pad.get_node("PadLight")
	check(pad_light.is_visible_in_tree(), "Ready pad lights the pavement")
	check(pilot.position.z == 460 and duel.pad.radius == 7, "Spawn and pad")
	check(duel.drone.cell(pilot.position) == Vector2i(0, 115), "Grid scale")
	check(duel.drone.grid.is_point_solid(Vector2i(-36, 0)), "Ridge blocks low flight")
	var bay: CollisionShape3D = duel.get_node("District/CraneBay")
	var model: MeshInstance3D = bay.get_node("Structure/Backing")
	var bounds := model.global_transform * model.get_aabb()
	check(bounds.position.distance_to(Vector3(-52, 0, 208)) < 0.1, "Bay floor pivot")
	check(bounds.size.distance_to(Vector3(2.46, 28, 32)) < 0.15, "Bay scale")
	check(model.mesh.get_surface_count() == 11, "Bay material slots")
	var curb_surfaces := 0
	for i in model.mesh.get_surface_count():
		var slot := model.mesh.surface_get_material(i).resource_name
		if slot not in ["Aggregate", "DrainSteel"]:
			continue
		curb_surfaces += 1
		var finish := model.get_active_material(i) as ShaderMaterial
		check(finish != null and finish.shader == preload("res://arenas/industrial_waterfront/curb.gdshader")
			and finish.get_shader_parameter("drain") == (slot == "DrainSteel"), "Curb finish " + slot)
		if slot == "DrainSteel":
			var bars: PackedVector3Array = model.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
			var grate := AABB(bars[0], Vector3.ZERO)
			for point in bars:
				grate = grate.expand(point)
			check(absf(grate.end.y - 0.062) < 0.003 and grate.size.z > 31.9, "Grate profile")
			check(grate.end.x < bay.shape.size.x, "Grate inside bay collision")
	check(curb_surfaces == 2, "Concrete and drain surfaces")
	for i in 4:
		var name := "CraneBay" if i == 0 else "CraneBay%02d" % (i + 1)
		var module: CollisionShape3D = duel.get_node("District/" + name)
		var panel: MeshInstance3D = module.get_node("Structure/Backing")
		var z := 224 - 32 * i
		check(panel.mesh == model.mesh and module.position.z == z, "Shared mesh and alignment " + name)
		check(panel.get_instance_shader_parameter("bay_bit") == 1 << i, "Sign selection " + name)
		for offset in [-15.9, 0.0, 15.9]:
			var start := Vector3(-45, 3, z + offset)
			var ray := PhysicsRayQueryParameters3D.create(start, start + Vector3.LEFT * 9, 1)
			var hit := pilot.get_world_3d().direct_space_state.intersect_ray(ray)
			check(not hit.is_empty() and is_equal_approx(hit.position.x, -49.9), "Collision " + name)
	var bridge: MeshInstance3D = duel.get_node("District/OverheadCrane/Structure/RoofChord")
	check_finishes(model, bridge)
	var steel := preload("res://arenas/industrial_waterfront/materials/painted_steel.tres")
	check_maps(model, "Aggregate", preload("res://arenas/industrial_waterfront/materials/concrete.tres"), 2.0)
	check_maps(model, "Ochre", steel, 1.0)
	check_maps(bridge, "Ochre", steel, 1.0, true)
	var span := bridge.global_transform * bridge.get_aabb()
	check(absf(span.get_center().z - bounds.get_center().z) < 0.01, "Bearing alignment")
	check(absf(span.position.y - 17.8) < 0.01 and absf(span.end.y - 36) < 0.01, "Hook and roof height")
	var overhead := PhysicsRayQueryParameters3D.create(Vector3(-16, 2, 224), Vector3(-16, 36, 224), 1)
	var hook := pilot.get_world_3d().direct_space_state.intersect_ray(overhead)
	check(not hook.is_empty() and absf(hook.position.y - span.position.y) < 0.01, "Hook collision")
	for mode in Duel.Flight.View.size():
		reset()
		pilot.view = mode as Duel.Flight.View
		pilot.position = Vector3(-16, 2.4, 264)
		pilot.velocity = Vector3.FORWARD * pilot.top_speed
		Input.action_press("thrust")
		for i in 80:
			if i == 11:
				Input.action_press("hop")
			if i == 12:
				Input.action_release("hop")
			await physics_frame
			if absf(pilot.position.z - 224) < 1:
				check(pilot.position.y > 6, "Jump apex beneath hook")
			check(not pilot.is_on_ceiling() and pilot.chase_fraction > 0.99, "Hook clearance")
		Input.action_release("thrust")
		check(pilot.position.z < 190 and pilot.is_on_floor(), "Landing beyond crane")
		# The hull radius is 3.9 m. Leave one metre between it and the bay.
		reset()
		pilot.view = mode as Duel.Flight.View
		pilot.position = Vector3(-45, 2.4, 268)
		pilot.velocity = Vector3.FORWARD * pilot.top_speed
		Input.action_press("thrust")
		for i in 170:
			await physics_frame
			check(not pilot.is_on_wall() and pilot.chase_fraction > 0.99, "Bay clearance")
		Input.action_release("thrust")
		check(pilot.position.z < 112, "Full-speed bay pass")
		reset()
		pilot.view = mode as Duel.Flight.View
		pilot.position = Vector3(-32, 2.4, 268)
		pilot.velocity = Vector3.FORWARD * pilot.top_speed
		duel.damage_player(50)
		Input.action_press("thrust")
		for i in 148:
			await physics_frame
			check(not pilot.is_on_wall() and pilot.chase_fraction > 0.99, "Pad approach")
		Input.action_release("thrust")
		check(duel.shields == 100 and duel.pad.remaining > 0, "Recharge at Bay 04")
		check(not pad_light.visible, "No pad spill during cooldown")
		duel.pad.collect(pilot.position, 0, duel.pad.cooldown_seconds)
		await physics_frame
		check(pad_light.visible, "Pad spill returns with charge")
		# Hop off the south crest and land inside the hall before the hook.
		reset()
		pilot.view = mode as Duel.Flight.View
		pilot.velocity = Vector3.FORWARD * pilot.top_speed
		Input.action_press("thrust")
		var landing_z := INF
		for i in 235:
			if i == 145:
				Input.action_press("hop")
			if i == 146:
				Input.action_release("hop")
			await physics_frame
			check(not pilot.is_on_ceiling() and pilot.chase_fraction > 0.99, "Entrance clearance")
			if i == 172:
				check(pilot.position.y > 7, "Jump off south crest")
			if i > 172 and pilot.is_on_floor() and is_inf(landing_z):
				landing_z = pilot.position.z
		Input.action_release("thrust")
		check(landing_z < 256 and landing_z > 232 and pilot.is_on_floor(), "Landing inside hall")
		# Follow the 72 m radius stripe from the quay back into the hall.
		reset()
		pilot.view = mode as Duel.Flight.View
		pilot.position = Vector3(144, 2.4, 256)
		pilot.rotation.y = PI
		pilot.velocity = Vector3.BACK * pilot.top_speed
		Input.action_press("thrust")
		Input.action_press("yaw_right", 0.24)
		for i in 270:
			await physics_frame
			if pilot.basis.z.z > 0.9999:
				Input.action_release("yaw_right")
			check(pilot.is_on_floor() and not pilot.is_on_wall() and pilot.chase_fraction > 0.99,
				"South turn at %s" % pilot.position)
		Input.action_release("yaw_right")
		Input.action_release("thrust")
		check(absf(pilot.position.x) < 10 and pilot.position.z < 220, "South turn exit %s" % pilot.position)
		for lane in [-144, 0, 144]:
			reset()
			pilot.view = mode as Duel.Flight.View
			# Isolate pursuit while the stationary pilot waits for the trailing drone.
			for enemy in duel.drones:
				if enemy != duel.drone:
					enemy.cooldown = 45.0
			pilot.position = Vector3(lane, 2.4, 460)
			duel.drone.position = Vector3(lane, 4.05, 540)
			pilot.velocity = Vector3.FORWARD * pilot.top_speed
			Input.action_press("thrust")
			var low := INF
			var peak := 0.0
			var airborne := false
			var jumped := false
			var turning := false
			for i in 1000:
				await physics_frame
				check(not pilot.is_on_wall() and pilot.chase_fraction > 0.99, "Obstruction at %s" % pilot.position)
				if pilot.position.z > 256:
					check(pilot.is_on_floor(), "Lost contact at %s" % pilot.position)
					low = minf(low, pilot.position.y)
					if pilot.position.y < -0.3:
						check(display.altitude < 0, "Signed altitude below street level")
				peak = maxf(peak, pilot.position.y)
				if lane == -144 and pilot.position.z < 5 and not jumped:
					Input.action_press("hop")
					jumped = true
				else:
					Input.action_release("hop")
				if pilot.position.y > 25 and not pilot.is_on_floor():
					airborne = true
				if lane == 144 and pilot.position.z < -280 and not turning:
					turning = true
					Input.action_press("yaw_left", 0.25)
				if turning and pilot.rotation.y >= PI / 2:
					Input.action_release("yaw_left")
				if (turning and pilot.position.x < 0) or (not turning and pilot.position.z < -320):
					break
			Input.action_release("thrust")
			Input.action_release("yaw_left")
			if lane == 0:
				check(low < -0.4 and peak > 4, "Hall trough and crest")
			if lane == 144:
				check(low < -1.4, "Quay basin")
			check(pilot.position.z < -310 and pilot.is_on_floor(), "Landing on lane %d" % lane)
			check(lane != 144 or pilot.position.x < 0, "Quay turn")
			check(lane != -144 or (peak > 26 and airborne), "Crest jump")
			check(duel.drone.position.z < 210, "Pursuit on lane %d" % lane)
			Input.action_press("brake")
			for i in 1500:
				await physics_frame
				if duel.drone.sighted and duel.drone.position.distance_to(pilot.position) < 40:
					break
			Input.action_release("brake")
			check(duel.drone.sighted and duel.drone.position.distance_to(pilot.position) < 40,
				"Failed to reacquire %s from %s" % [pilot.position, duel.drone.position])
	duel.damage_player(100)
	check(duel.state == Duel.State.LOST, "Defeat")
	reset()
	check(duel.shields == 100 and duel.bolts.is_empty() and duel.cooldown == 0, "Reset")
	for enemy in duel.drones:
		check(duel.state != duel.State.WON, "Surviving drone keeps round open")
		duel.damage_drone(enemy, enemy.max_shield)
	check(duel.state == Duel.State.WON, "Victory")
	reset()
	check(duel.drone.shield == 100 and duel.effects.get_child_count() == 0, "Clean restart")
	if not failed:
		print("Waterfront checks passed")
	quit(1 if failed else 0)
