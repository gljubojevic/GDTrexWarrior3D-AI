@tool
extends "res://arenas/arena_base.gd"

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
	var dusk := sky.environment.sky.sky_material as ProceduralSkyMaterial
	dusk.sky_top_color = Color("1b3866")
	dusk.sky_horizon_color = Color("ffc19c")
	dusk.sky_curve = 0.065
	sky.environment.fog_sky_affect = 0.1
	sky.environment.fog_light_color = Color("3c547b")
	sky.environment.ambient_light_energy = 0.85
	sky.environment.fog_density = 0.00087
	sky.environment.volumetric_fog_enabled = false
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
	assembly_hall()
	port_edge()
	build_batches()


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
		var asphalt := super.finish(color) as ShaderMaterial
		asphalt.set_shader_parameter("terminal", true)
		return asphalt
	if color == ALLOY:
		var plates := ShaderMaterial.new()
		plates.shader = preload("res://arenas/shipyard.gdshader")
		plates.set_shader_parameter("grain", grain)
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
			barrel(at + Vector3.BACK * 13.6, 9.8, 0.5, Color(0.18, 0.94, 1.32))
			barrel(at + Vector3.BACK * 14, 9.1, 0.7, IRON)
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
		box(Vector3(x, h / 2, z), Vector3(w, h, w), WALL)
		box(Vector3(x, h, z), Vector3(w * 0.6, 20, w * 0.66), IRON)
		box(Vector3(x, h + 18, z), Vector3(1.2, 32, 1.2), STEEL)
		box(Vector3(x, h + 35, z), Vector3(2.4, 2.4, 2.4), BEACON)
		box(Vector3(x, h * 0.85, z), Vector3(w + 1, 1.8, w + 1), PINK if i % 3 else LIGHT)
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
