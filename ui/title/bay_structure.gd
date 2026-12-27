extends Node3D

# Group structural parts by mesh. Per-instance colours keep the number of draws
# independent of the number of bolts, cables, window panes and guard rails.
enum Part { PANEL, PIPE, LIGHT }
const IRON := Color("39414b")
const DARK := Color("191e25")
const STEEL := Color("77818b")
const OCHRE := Color("da6717")
const GUARD := Color("de942e")
const WARM := Color("ff9840")
const ICE := Color("91cdff")
const WHITE := Color("fff3db")
const Z := Vector3.BACK

var transforms := [[], [], []]
var colors := [[], [], []]


func build() -> void:
	var steel := ShaderMaterial.new()
	steel.shader = preload("res://ui/title/materials/steel.gdshader")
	steel.set_shader_parameter("plates", preload("res://ui/title/materials/metal_plate_02_diff_2k.jpg"))
	steel.set_shader_parameter("packed_map", preload("res://ui/title/materials/metal_plate_02_arm_2k.jpg"))
	steel.set_shader_parameter("relief", preload("res://ui/title/materials/metal_plate_02_nor_gl_2k.jpg"))
	var deck := steel.duplicate() as ShaderMaterial
	deck.set_shader_parameter("deck", true)
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(48, 50)
	floor_mesh.material = deck
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	add_child(floor_node)
	pad()
	hall()
	bridge()
	gantry_details()
	city()
	arm(-1, Vector3(-4.85, 6.5, -2.0))
	arm(1, Vector3(5.85, 6.15, -3.4))
	var tube := CylinderMesh.new()
	tube.radial_segments = 12
	tube.height = 1
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.vertex_color_use_as_albedo = true
	batch(Part.PANEL, BoxMesh.new(), steel)
	batch(Part.PIPE, tube, steel)
	batch(Part.LIGHT, BoxMesh.new(), glow)
	transforms.clear()
	colors.clear()


func batch(kind: Part, mesh: PrimitiveMesh, material: Material) -> void:
	var group := MultiMesh.new()
	mesh.material = material
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.use_colors = true
	group.mesh = mesh
	group.instance_count = transforms[kind].size()
	for i in group.instance_count:
		group.set_instance_transform(i, transforms[kind][i])
		group.set_instance_color(i, colors[kind][i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = group
	if kind == Part.LIGHT:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func box(at: Vector3, size: Vector3, tint: Color, basis_ := Basis.IDENTITY, kind := Part.PANEL) -> void:
	transforms[kind].append(Transform3D(basis_ * Basis.from_scale(size), at))
	colors[kind].append(tint.srgb_to_linear())


func light(at: Vector3, size: Vector3, tint: Color, power := 5.0, basis_ := Basis.IDENTITY) -> void:
	box(at, size, tint * pow(power, 1.0 / 2.4), basis_, Part.LIGHT)


func beam(a: Vector3, b: Vector3, radius: float, tint: Color, pipe := true) -> void:
	var axis := b - a
	var rotation := Basis(Quaternion(Vector3.UP, axis.normalized()))
	box((a + b) / 2, Vector3(radius, axis.length(), radius), tint, rotation, Part.PIPE if pipe else Part.PANEL)


func cable(a: Vector3, b: Vector3, drop: float, radius := 0.037) -> void:
	var previous := a
	for i in range(1, 21):
		var t := i / 20.0
		var point := a.lerp(b, t) + Vector3.DOWN * (4 * drop * t * (1 - t))
		beam(previous, point, radius, DARK)
		previous = point


func pad() -> void:
	for i in 96:
		var rot := Basis(Vector3.UP, TAU * i / 96.0)
		var out := rot.z
		for r in [4.43, 4.86]:
			box(out * r + Vector3.UP * 0.009, Vector3(r * 0.065, 0.018, 0.046), IRON, rot)
		beam(out * 4.36, out * 4.36 + Vector3.UP * 0.014, 0.026, STEEL)
		if i % 8 == 3:
			box(out * 4.66 + Vector3.UP * 0.02, Vector3(0.64, 0.05, 0.32), DARK, rot)
			light(out * 4.66 + Vector3.UP * 0.049, Vector3(0.39, 0.016, 0.095), WARM, 7.0, rot)
	for side in [-1, 1]:
		for i in 72:
			box(Vector3(5.4 * side, 0.003, i * 0.13 - 3), Vector3(0.36, 0.007, 0.065), DARK)


func city() -> void:
	var rain := MeshInstance3D.new()
	var sheet := QuadMesh.new()
	sheet.size = Vector2(8, 8)
	var rain_material := ShaderMaterial.new()
	rain_material.shader = preload("res://ui/title/materials/rain.gdshader")
	sheet.material = rain_material
	rain.mesh = sheet
	rain.position = Vector3(-2.6, 4, -11.9)
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)
	var rng := RandomNumberGenerator.new()
	rng.seed = 340
	for i in 10:
		var p := Vector3(-12 + i * 2.35, 0, -27 + rng.randf_range(-4, 4))
		box(p, Vector3(2.3, 32, 3), IRON)
		for j in 17:
			for k in 5:
				if rng.randf() < 0.68:
					var window := p + Vector3(-0.88 + k * 0.42, j * 0.71, 1.53)
					light(window, Vector3(0.12, 0.38, 0.03), ICE, rng.randf_range(0.06, 1.25))
		for x in [-0.74, 0.95]:
			var neon := Color("44d6ff") if i % 2 == 0 else Color("476abf")
			light(p + Vector3(x, 3.2, 1.63), Vector3(0.045, 4.7, 0.08), neon, 0.85)
		if i % 3 == 1:
			light(p + Vector3(-0.15, 4, 1.61), Vector3(0.5, 4, 0.1), Color("ce39ff"), 0.84)
			for row in 21:
				box(p + Vector3(-0.15, 2 + row * 0.2, 1.69), Vector3(0.52, 0.035, 0.05), DARK)
		for j in 3:
			box(p + Vector3(j * 0.65 - 0.9, 5, 1.57), Vector3(0.05, 15, 0.05), STEEL)
	for y in [2.4, 2.65, 5.8]:
		beam(Vector3(-12, y, -16), Vector3(8, y + 0.5, -16), 0.08, DARK)


func hall() -> void:
	# Rear blast door and chamfered reveal.
	for side in [-1, 1]:
		var x: float = -2.6 + side * 2.7
		box(Vector3(x + side * 8, 6, -10.5), Vector3(16, 12, 0.6), IRON)
		box(Vector3(x, 3.2, -10), Vector3(0.45, 6.4, 1.6), STEEL)
		beam(Vector3(x, 4.9, -9.75), Vector3(x - side, 6, -9.75), 0.5, IRON, false)
		for j in 4:
			box(Vector3(x, 0.8 + j * 1.5, -9.17), Vector3(0.51, 0.17, 0.1), DARK)
			light(Vector3(x, 0.85 + j * 1.5, -9.1), Vector3(0.14, 0.04, 0.04), WARM)
	box(Vector3(-2.6, 9.2, -10), Vector3(6, 6.5, 1.6), DARK)
	for i in range(-5, 5):
		if i not in [-2, -1, 0]:
			bay_panel(Vector3(i * 3, 0, -10), Basis.IDENTITY)
	for side in [-1, 1]:
		var rot := Basis(Vector3.UP, -side * PI / 2)
		for i in range(8):
			bay_panel(Vector3(side * 8.6, 0, -8.5 + 3 * i), rot)
	for i in range(-4, 6):
		var z := i * 2.3
		box(Vector3(0, 9.5, z), Vector3(18, 0.26, 0.22), IRON)
		box(Vector3(0, 9.32, z), Vector3(18, 0.1, 0.42), STEEL)
		for j in range(-4, 5):
			box(Vector3(j * 2, 9.7, z), Vector3(0.13, 0.33, 2.3), IRON)
			if abs(j) <= 2:
				light(Vector3(j * 2 + 0.95, 9.93, z), Vector3(1.86, 0.08, 2.14), ICE, 1.1)
			else:
				box(Vector3(j * 2, 9.87, z), Vector3(2, 0.26, 2.3), DARK)


func bay_panel(at: Vector3, rot: Basis) -> void:
	box(at + Vector3.UP * 5, Vector3(3.0, 10, 0.27), IRON, rot)
	for j in 8:
		box(at + rot * Vector3(-1.3 + j * 0.37, 5, 0.18), Vector3(0.045, 10, 0.1), DARK, rot)
	for h in [0.4, 3.45, 7.25]:
		var p: Vector3 = at + Vector3.UP * h
		box(p + rot.z * 0.55, Vector3(3, 0.22, 1.1), DARK, rot)
		box(p + rot.z * 1.08, Vector3(3, 0.13, 0.12), STEEL, rot)
		var rail := p + rot.z
		for i in 3:
			box(rail + rot.x * (i - 1) + Vector3.UP * 0.54, Vector3(0.045, 1.0, 0.045), GUARD, rot)
		for height in [0.52, 1.0]:
			box(rail + Vector3.UP * height, Vector3(3, 0.04, 0.04), GUARD, rot)
		box(rail - Vector3.UP * 0.21, Vector3(1.3, 0.2, 0.34), DARK, rot)
		light(rail - Vector3.UP * 0.26 + rot.z * 0.17, Vector3(0.91, 0.045, 0.06), WARM, 6, rot)
	var post := at + rot.x * 1.35 + Vector3.UP * 5
	box(post + rot.z * 0.45, Vector3(0.34, 10, 0.73), DARK, rot)
	box(post + rot.z * 0.85, Vector3(0.51, 10, 0.08), STEEL, rot)
	for i in 3:
		var p := post - rot.x * (0.34 + i * 0.11) + rot.z * 0.52
		beam(p - Vector3.UP * 5, p + Vector3.UP * 5, 0.046, STEEL)


func gantry_details() -> void:
	# Baffles break the high key light into separate shafts over the pad.
	for i in 9:
		box(Vector3(1 + i * 0.56, 7.3, -2.7), Vector3(0.13, 0.18, 3.8), DARK)
	for i in range(-4, 6):
		var x := i * 1.08
		light(Vector3(x, 7.43, -9.5), Vector3(1.01, 1.34, 0.09), ICE, 0.66)
		for j in 4:
			box(Vector3(x, 6.89 + j * 0.32, -9.37), Vector3(1.08, 0.024, 0.15), IRON)
		beam(Vector3(x - 0.52, 6.7, -9.32), Vector3(x + 0.52, 8.13, -9.32), 0.038, DARK)
	for i in 3:
		var x := -2.0 + i * 0.92
		box(Vector3(x, 5.94, -4.7), Vector3(0.44, 0.57, 0.5), IRON)
		box(Vector3(x, 5.88, -4.41), Vector3(0.3, 0.34, 0.13), OCHRE)
		cable(Vector3(x - 0.81, 6.32, -4.42), Vector3(x, 5.78, -4.36), 1.51 + 0.25 * i)
		cable(Vector3(x - 0.72, 6.32, -4.39), Vector3(x, 5.78, -4.42), 1.4 + 0.25 * i, 0.016)
	for side in [-1, 1]:
		var origin := Vector3(side * 6.4, 0, -5.6)
		for i in 3:
			var p := origin + Vector3(i % 2 * 1.5, i / 2 * 0.9, 0)
			box(p + Vector3.UP * 0.43, Vector3(1.36, 0.79, 1.12), IRON)
			for offset in [-0.55, 0.55]:
				box(p + Vector3(offset, 0.45, 0), Vector3(0.12, 0.9, 1.2), DARK)
			box(p + Vector3(0, 0.71, 0.56), Vector3(1.2, 0.055, 0.034), OCHRE)
			light(p + Vector3(-0.3, 0.61, 0.58), Vector3(0.09, 0.03, 0.02), WARM)
		for i in 4:
			var p := Vector3(side * 6.2, 0, -2 + i * 2.4)
			box(p + Vector3.UP * 0.12, Vector3(0.7, 0.24, 0.39), DARK)
			light(p + Vector3(0, 0.15, 0.2), Vector3(0.42, 0.06, 0.03), WARM, 8.0)


func bridge() -> void:
	box(Vector3(0, 6.25, -6.4), Vector3(17, 0.65, 1.15), IRON)
	for h in [5.86, 6.62, 7.11, 7.57]:
		box(Vector3(0, h, -5.8), Vector3(17, 0.085, 0.16), GUARD if h > 7.5 else STEEL)
	for i in range(-8, 9):
		box(Vector3(i, 6.72, -5.77), Vector3(0.075, 1.78, 0.14), IRON)
		box(Vector3(i + 0.48, 6.22, -5.79), Vector3(0.76, 0.38, 0.12), IRON)
		for pos in [0.16, 0.8]:
			beam(Vector3(i + pos, 6.24, -5.74), Vector3(i + pos, 6.24, -5.68), 0.043, DARK)
		if i % 4 == 0:
			light(Vector3(i, 5.75, -5.79), Vector3(1.15, 0.052, 0.12), WARM, 9)
	for i in 5:
		var x := -4.8 + i * 0.89
		cable(Vector3(x, 6.82, -5.3), Vector3(x + 1.6, 5.92, -5.6), 1.14 + sin(i * 3.7) * 0.63)


func arm(side: int, anchor: Vector3) -> void:
	var joint := anchor - Vector3.UP * 0.92
	var elbow := joint + Vector3(-side * 1.47, -0.83, 0)
	var wrist := elbow + Vector3(-side * 0.52, -0.75, 0)
	box(anchor, Vector3(1.08, 0.46, 0.94), DARK)
	box(anchor + Vector3.UP * 1.5, Vector3(0.44, 3, 0.55), IRON)
	for end: Vector3 in [joint, elbow, wrist]:
		beam(anchor, end, 0.37, OCHRE, false)
		for t in [0.23, 0.77]:
			var bolt := anchor.lerp(end, t) + Z * 0.22
			beam(bolt, bolt + Z * 0.05, 0.043, DARK)
		beam(anchor + Vector3.DOWN * 0.145 + Z * 0.18, end + Vector3.DOWN * 0.145 + Z * 0.18, 0.04, IRON)
		beam(anchor + Z * 0.19, end + Z * 0.19, 0.085, GUARD, false)
		beam(anchor + Vector3.UP * 0.25, end + Vector3.UP * 0.25, 0.074, STEEL)
		beam(end - Z * 0.32, end + Z * 0.32, 0.24, DARK)
		beam(end + Z * 0.32, end + Z * 0.36, 0.175, STEEL)
		beam(end + Z * 0.36, end + Z * 0.39, 0.098, IRON)
		cable(anchor + Z * 0.24, end + Z * 0.24, 0.42, 0.023)
		anchor = end
	for sign_x in [-1, 1]:
		var jaw := wrist + Vector3(0.14 * sign_x, -0.25, 0)
		beam(wrist, jaw, 0.098, IRON, false)
		beam(jaw, jaw + Vector3(-0.07 * sign_x, -0.22, 0), 0.07, STEEL, false)
	light(wrist - Vector3.UP * 0.19, Vector3(0.12, 0.05, 0.1), WARM)
