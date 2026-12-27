@tool
extends "res://arenas/shared/arena_base.gd"

# A separate full-speed scale test. Keep the fighter, cameras and weapon ranges 1:1.
const CELL_SIZE := 4
const EXTENT := HALF * CELL_SIZE
const ALLOY := Color("637184")
const STRIPE := Color("c07037")
const BEACON := Color(3.0, 0.35, 0.08)


func _init() -> void:
	super(CELL_SIZE)


func _ready() -> void:
	prepare_grain()
	var sky: WorldEnvironment = $"../Daylight"
	sky.environment = sky.environment.duplicate(true)
	var env := sky.environment
	var sunset := ShaderMaterial.new()
	sunset.shader = preload("res://arenas/terminal/sunset.gdshader")
	sunset.set_shader_parameter("clouds", preload("res://arenas/terminal/wasteland_clouds_puresky_2k.hdr"))
	env.sky.sky_material = sunset
	env.fog_sky_affect = 0.06
	env.fog_light_color = Color("a49b9c")
	env.ambient_light_energy = 0.85
	env.fog_density = 0.00053
	env.volumetric_fog_enabled = true
	env.volumetric_fog_length = 585
	drifting_fog(18, 18, 122, .0041, Vector2(2.7, .85), Color("ffe0c5"))
	drifting_fog(91, 45, 205, .0032, Vector2(4.6, -.4), Color("ffd8ce"))
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.78
	env.ssao_enabled = true
	env.ssao_radius = 2.4
	env.ssao_intensity = 2.3
	var sun: DirectionalLight3D = $"../Sun"
	sun.rotation_degrees = Vector3(-8, 173, 0)
	sun.light_color = Color("ffbe80")
	sun.light_energy = 2.45
	sunset.set_shader_parameter("sun_direction", sun.basis.z)
	sun.directional_shadow_max_distance = 390
	block(Vector3(0, -0.5, 0), Vector3(EXTENT.x * 2, 1, EXTENT.y * 2), ROAD)
	for side in [-1, 1]:
		block(Vector3((EXTENT.x + 1) * side, 4, 0), Vector3(2, 8, EXTENT.y * 2), CONCRETE)
		block(Vector3(0, 4, (EXTENT.y + 1) * side), Vector3(EXTENT.x * 2, 8, 2), CONCRETE)
	for x in [-195, -83]:
		for z in [-176, 0, 176]:
			support(x, z, 22, 36, 36)
	for x in [85, 209]:
		for z in range(-144, 145, 48):
			support(x, z, 8, 12, 45)
	for x in [-285, 290]:
		for z in [-345, -120, 120, 345]:
			support(x, z, 44, 45, 15)
	# Keep the approach clear on the centerline and under the moored freighter.
	freighter()
	dry_dock()
	apron()
	assembly_hall()
	port_edge()
	build_batches()


func apron() -> void:
	# Lamps below the keels cut through a shallow volume of suspended dust.
	var haze := FogVolume.new()
	haze.size = Vector3(172, 43, 456)
	haze.position = Vector3(-139, 18, 0)
	var mist := FogMaterial.new()
	mist.density = 0.009
	mist.edge_fade = 0.36
	haze.material = mist
	add_child(haze)
	for z in [-153, -16, 144, 191]:
		var spot := SpotLight3D.new()
		spot.light_color = Color("ffbe70")
		spot.light_energy = 140
		spot.light_volumetric_fog_energy = 5
		spot.spot_range = 82
		spot.spot_angle = 19
		add_child(spot)
		spot.look_at_from_position(Vector3(-112, 33, z), Vector3(-86, 0, z + 15))
	# Keep the apron flush and the three high-speed lanes clear.
	for side in [-1, 1]:
		for z in range(-544, 545, 16):
			var x: float = 43.1 * side
			box(Vector3(x, .024, z), Vector3(1.7,.04,4.7), IRON)
			for i in 12:
				box(Vector3(x,.054,z - 2.1 + i * .38),Vector3(1.6,.035,.095),STEEL)
			box(Vector3(x,.08,z+2.42),Vector3(1.4,.05,.22),WORKLIGHT)
	for i in range(-11, 12):
		var z := i * 16
		box(Vector3(-73, 37, z), Vector3(6, 2, 1.1), IRON)
		box(Vector3(-71, 41, z), Vector3(0.7, 0.72, 15.9), WORKLIGHT)
		for y in [46, 49, 53]:
			box(Vector3(-70, y, z), Vector3(1.2, 0.7, 15.9), ALLOY)


func support(x: int, z: int, width: int, depth: int, height: int) -> void:
	block(Vector3(x, height / 2.0, z), Vector3(width, height, depth), CONCRETE)
	map_blocks.append(Rect2(x - width / 2.0, z - depth / 2.0, width, depth))
	for face in [-1, 1]:
		var front: float = z + face * (depth * 0.5 + 0.1)
		box(Vector3(x, 3, front), Vector3(width, 5, 0.2), IRON)
		for i in range(-width / 2 + 2, width / 2, 4):
			box(Vector3(x + i, 3, front + face * 0.13), Vector3(1.7, 5, 0.1), STRIPE, -0.5)
		box(Vector3(x, 6, front), Vector3(width, 0.34, 0.3), GOLD)


func finish(color: Color) -> Material:
	if color == ROAD:
		return surface_material(preload("res://arenas/terminal/pavement.gdshader"))
	if color == ALLOY:
		var plates := ShaderMaterial.new()
		plates.shader = preload("res://arenas/terminal/shipyard.gdshader")
		plates.set_shader_parameter("grain", grain)
		bind_mineral(plates)
		return plates
	return super.finish(color)


func barrel(at: Vector3, radius: float, length: float, metal: Color, vertical := false) -> void:
	var barrel_mesh := CylinderMesh.new()
	barrel_mesh.height = length
	barrel_mesh.top_radius = radius
	barrel_mesh.bottom_radius = radius
	barrel_mesh.radial_segments = 24
	var part := MeshInstance3D.new()
	part.mesh = barrel_mesh
	part.material_override = finish(metal)
	part.position = at
	if not vertical:
		part.rotation.x = PI / 2
	add_child(part)


func freighter() -> void:
	# Loft a chamfered hull between stations along the keel. Each station
	# describes its longitudinal position, half beam and half height.
	var stations := [Vector3(-270, 22, 16), Vector3(-192, 68, 42),
		Vector3(125, 68, 42), Vector3(184, 80, 48), Vector3(211, 76, 43)]
	var section := [Vector2(-0.74, -1), Vector2(-1, -0.47), Vector2(-1, 0.65),
		Vector2(-0.65, 1), Vector2(0.65, 1), Vector2(1, 0.65), Vector2(1, -0.47), Vector2(0.74, -1)]
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	shell.set_smooth_group(-1)
	var hull := PackedVector3Array()
	for station: Vector3 in stations:
		for p: Vector2 in section:
			hull.append(Vector3(-139 + station.y * p.x, 79 + station.z * p.y, station.x))
	var n := section.size()
	for i in stations.size() - 1:
		for j in n:
			var a := i * n + j
			var b := i * n + (j + 1) % n
			for index: int in [a, b, a + n, a + n, b, b + n]:
				shell.add_vertex(hull[index])
	var rear := hull.size() - n
	for i in range(1, n - 1):
		for index: int in [0, i + 1, i, rear, rear + i, rear + i + 1]:
			shell.add_vertex(hull[index])
	shell.generate_normals()
	var vessel := MeshInstance3D.new()
	vessel.mesh = shell.commit()
	vessel.material_override = finish(ALLOY)
	add_child(vessel)
	# Out of reach of the fighter, but still casts shadows and shelters the lane.
	var roof := CollisionShape3D.new()
	roof.shape = vessel.mesh.create_trimesh_shape()
	add_child(roof)
	for engine_x in [-181, -139, -97]:
		for y in [61, 97]:
			var at := Vector3(engine_x, y, 211)
			barrel(at, 17.4, 17, IRON)
			barrel(at + Vector3.BACK * 10, 15.9, 6, ALLOY)
			barrel(at + Vector3.BACK * 13, 14.3, 1, IRON)
			barrel(at + Vector3.BACK * 13.6, 9.8, 0.5, Color("bb6f39"))
			barrel(at + Vector3.BACK * 14, 9.1, 0.7, IRON)
			# Nested exhaust baffles give the idle nozzles depth at a distance.
			barrel(at + Vector3.BACK * 14.5, 6.7, 0.65, ALLOY)
			barrel(at + Vector3.BACK * 14.9, 6.0, 0.5, DARK)
			for i in 36:
				var phase := i * TAU / 36
				box(at + Vector3(cos(phase)*11.5, sin(phase)*11.5, 14),
					Vector3(4.3,.46,1.3), ALLOY, phase + .13)
				if i % 6 == 0:
					box(at + Vector3(cos(phase)*16.2,sin(phase)*16.2,14),Vector3(1,.54,1),WORKLIGHT,phase)
			for i in 24:
				var a := i * TAU / 24
				box(at + Vector3(cos(a) * 15, sin(a) * 15, 13),
					Vector3(1.4, 2.5, 1.4), STEEL if i % 4 else STRIPE, a)
	for side in [-1, 1]:
		var x: float = -139 + side * 68
		for z in range(-178, 126, 16):
			box(Vector3(x, 83, z), Vector3(2, 45, 1.2), IRON)
			box(Vector3(x, 89, z), Vector3(2, 4, 15), STRIPE)
			box(Vector3(x, 61, z), Vector3(3.5, 3, 15), DARK)
			for k in 5:
				box(Vector3(x + side * 1.8, 61, z + k * 2.6 - 5), Vector3(0.35, 0.65, 2), WORKLIGHT)
		for z in [-176, 0, 176]:
			var foot: float = -139 + side * 56
			box(Vector3(foot, 29, z), Vector3(23, 16, 40), ALLOY)
			for j in [-1, 1]:
				box(Vector3(foot + j * 7, 18, z), Vector3(3, 26, 37), IRON)
				box(Vector3(foot + j * 7, 18, z), Vector3(3.3, 3, 38), STRIPE)
			pool(Vector3(foot - side * 13, 12, z), Color("ffac60"), 34, 17)
	for z in range(-180, 191, 16):
		box(Vector3(-139, 36, z), Vector3(90, 2, 0.9), IRON)
		for side in [-1, 1]:
			box(Vector3(-139 + side * 25, 34, z), Vector3(14, 0.3, 1.3), WORKLIGHT)
	box(Vector3(-139, 125, 75), Vector3(83, 24, 55), ALLOY)
	box(Vector3(-139, 138, 75), Vector3(91, 4, 56), IRON)
	for i in 21:
		box(Vector3(-179 + 4 * i, 133, 103), Vector3(3.1, 2, 2), LIGHT)


func assembly_hall() -> void:
	# Open both ends. Aircraft can also break sideways through the frame.
	for z in range(-144, 145, 24):
		truss(147, 42, z, 32)
		for side in [-1, 1]:
			var x: float = 147 + side * 62
			box(Vector3(x - side * 7, 37, z), Vector3(2, 24, 1), IRON, side * 0.84)
			box(Vector3(x - side * 5, 40, z), Vector3(8, 0.3, 1), WORKLIGHT)
		if z < 144:
			block(Vector3(147, 46, z + 12), Vector3(134, 2, 21), ALLOY)
	for x in [88, 206]:
		for y in [24, 32, 44]:
			box(Vector3(x, y, 0), Vector3(3, 2, 300), IRON)
		box(Vector3(x, 23, 0), Vector3(1.5, 0.25, 298), GOLD)
		for z in range(-144, 145, 48):
			box(Vector3(x, 31, z), Vector3(9, 17, 12), ALLOY)
			box(Vector3(x, 11, z), Vector3(9, 0.4, 13), WORKLIGHT)
			pool(Vector3(x + (8 if x < 147 else -8), 11, z), Color("ff995f"), 38, 13)
	for z in [-100, 92]:
		box(Vector3(147, 30, z), Vector3(122, 5, 8), STRIPE)
		box(Vector3(167, 27, z), Vector3(14, 4, 10), IRON)
		for x in [165, 169]:
			box(Vector3(x, 21, z), Vector3(0.32, 10, 0.32), IRON)
		box(Vector3(167, 15, z), Vector3(7, 3, 4), STRIPE)


func port_edge() -> void:
	for side in [-1, 1]:
		for z in range(-560, 561, 16):
			box(Vector3(383 * side, 7, z), Vector3(1, 0.45, 10), GOLD)
			box(Vector3(44 * side, 0.04, z), Vector3(0.35, 0.08, 3), LIGHT)
		for x in range(-376, 377, 16):
			box(Vector3(x, 7, 575 * side), Vector3(10, 0.45, 1), GOLD)
		for x in [-285, 290]:
			for z in [120, 345]:
				var at := Vector3(x, 15, side * z)
				barrel(at, 20, 33, ALLOY, true)
				barrel(at + Vector3.UP * 13, 20.25, 2, STRIPE, true)
				barrel(at + Vector3.UP * 17, 20.4, 1, IRON, true)
				box(at + Vector3.UP * 18, Vector3(1.5, 1.5, 1.5), BEACON)
	# Piping and work platforms beneath the six exhausts.
	for i in 31:
		var x := -199 + i * 4
		box(Vector3(x,39.7,212),Vector3(3.9,3,7),ALLOY)
		box(Vector3(x,38.2,215.6),Vector3(3.1,.38,.45),WORKLIGHT)
		box(Vector3(x,42.1,215.4),Vector3(.14,1.8,.14),STRIPE)
	for y in [37.1, 41.4, 42.8]:
		box(Vector3(-139,y,215.7),Vector3(124,.22,.24),STEEL)
	# Service cranes on the far apron break the straight horizon.
	for end in [-1, 1]:
		for i in 4:
			var x := -240 + i * 95
			var z: float = end * (626 + 51 * (i % 3))
			var high := 44 + 12 * (i % 3)
			for offset in [-5, 5]:
				box(Vector3(x + offset, high * .5, z), Vector3(3.2, high, 5), IRON)
			truss(x + 13, high, z, 22)
			beam_stay(Vector3(x,high+16,z),Vector3(x+51,high,z))
			beam_stay(Vector3(x,high+16,z),Vector3(x-28,high,z))
			box(Vector3(x, high+7, z), Vector3(2, 18, 3), IRON)
			box(Vector3(x+39,high-10,z),Vector3(.58,21,.58),IRON)
			box(Vector3(x+39,high-21,z),Vector3(10,4,5),OXIDE)
			box(Vector3(x,high+16,z),Vector3(1.8,1.8,1.8),BEACON)
	# A distant skyline gives a heading without closing the horizon.
	var rng := RandomNumberGenerator.new()
	rng.seed = 2307
	for i in 60:
		var angle := rng.randf_range(-PI, PI)
		var x := sin(angle) * rng.randf_range(540, 860)
		var z := cos(angle) * rng.randf_range(810, 1050)
		if absf(x) < 225 or (x > 230 and z < -385):
			continue
		var h := rng.randf_range(50, 315)
		var w := rng.randf_range(32, 73)
		city_block(Vector3(x, 0, z), Vector2(w, w), h, WALL, BEACON)
	# A navigation tower lines up with the long axis of the apron.
	for side in [-1, 1]:
		var base := Vector3(-122 * side, 0, -690 * side)
		barrel(base + Vector3.UP * 92, 23, 184, ALLOY, true)
		barrel(base + Vector3.UP * 228, 10, 112, IRON, true)
		barrel(base + Vector3.UP * 302, 1.5, 65, STEEL, true)
		for y in [117, 184, 201]:
			var r := 62 if y == 184 else 41
			barrel(base + Vector3.UP * y, r, 9, IRON, true)
			barrel(base + Vector3.UP * (y - 4), r + 0.5, 1.5, LIGHT, true)
		for y in range(120, 171, 10):
			barrel(base + Vector3.UP * y, 25, 2, STEEL, true)
		for y in [262, 278, 334]:
			barrel(base + Vector3.UP * y, 11 if y < 300 else 3, 3, BEACON, true)


func beam_stay(a: Vector3, b: Vector3) -> void:
	box((a+b)*.5, Vector3(a.distance_to(b),.7,.7), IRON, atan2(b.y-a.y,b.x-a.x))


func dry_dock() -> void:
	# Projection beyond the stern gives the six exhausts a scalloped silhouette.
	for x in [-181, -139, -97]:
		for y in [61, 97]:
			var center := Vector3(x, y, 211)
			for k in 32:
				var a := k * TAU / 32
				var radial := Vector3(cos(a), sin(a), 0)
				box(center + radial * 16.8 + Vector3.BACK * 10, Vector3(1.5, 3.19, 17), ALLOY, a)
				box(center + radial * 16.7 + Vector3.BACK * 18.6,
					Vector3(1.7, 3.15, .65), STRIPE if k % 8 == 0 else STEEL, a)
				if k % 4 == 0:
					box(center + radial * 17.8 + Vector3.BACK * 7, Vector3(1, 1.3, 10), IRON, a)
	for side: int in [-1, 1]:
		var x := -139 + side * 68
		for z in range(-176, 120, 32):
			# Projecting armour panels above a recessed pair of maintenance decks.
			var bay := Vector3(x, 0, z)
			box(bay + Vector3(side * 1.8, 77, 0), Vector3(4, 14, 29), ALLOY)
			for h in [58, 65, 85]:
				box(bay + Vector3(side * 2.4, h, 0), Vector3(6, .76, 31.7), STEEL)
			for i in range(-14, 16, 4):
				box(bay + Vector3(side * 4, 76, i), Vector3(.9, 12, .68), IRON)
				box(bay + Vector3(side * 5, 59.4, i), Vector3(.3, 2.2, .28), STRIPE)
			for h in [59, 60.5]:
				box(bay + Vector3(side * 5, h, 0), Vector3(.22, .21, 32), STRIPE)
			brace(bay + Vector3(side * 4, 58, 0), bay + Vector3(-side * 18, 35, 0), 2.2, ALLOY)
	# Rail crane on the starboard shoulder. Hoist terminates above flight clearance.
	for z in [-93, 82]:
		var pivot := Vector3(-83, 129, z)
		box(pivot + Vector3.DOWN * 9, Vector3(11, 34, 13), ALLOY)
		box(pivot + Vector3.RIGHT * 18, Vector3(90, 2, 6), STRIPE)
		box(pivot + Vector3.LEFT * 22, Vector3(11, 10, 10), IRON)
		for face: int in [-1, 1]:
			var edge := pivot + Vector3.BACK * face * 3
			truss(-65, 131, edge.z, 22)
			brace(edge + Vector3.UP * 21, edge + Vector3.RIGHT * 58, .54, STEEL)
			brace(edge + Vector3.UP * 21, edge + Vector3.LEFT * 22, .54, STEEL)
			box(edge + Vector3.UP * 10, Vector3(1.4, 22, 1.4), STRIPE)
			box(edge + Vector3(46, -16, 0), Vector3(.35, 32, .35), IRON)
		box(pivot + Vector3(46, -35, 0), Vector3(13, 7, 9), OXIDE)
