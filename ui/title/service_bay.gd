extends Node3D

const STEEL := Color("36475e")
const DARK := Color("152235")
const PAINT := Color("f06d1d")
const LIGHT := Color("ffac51")
const BLUE := Color("49dfff")
var materials: Dictionary[Color, StandardMaterial3D] = {}
var elapsed := 0.0


func _ready() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	world.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("5278bb")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("90afff")
	env.ambient_light_energy = 0.26
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.18
	add_child(world)
	build_pad()
	build_hall()
	service_arm(-1)
	service_arm(1)
	lamp(Vector3(-3, 6, 4), Color("bddfff"), 5, 14)
	lamp(Vector3(4, 5, -2), Color("ff9856"), 5, 12)
	lamp(Vector3(0, 0.6, 2), BLUE, 3, 5)
	get_viewport().size_changed.connect(frame_ship)
	frame_ship()


func frame_ship() -> void:
	var size := get_viewport().get_visible_rect().size
	var aspect := size.x / size.y
	# Hold the wings within the right two thirds on taller displays.
	$Camera3D.position.z = 14 * maxf(1, (16.0 / 9) / aspect)
	$Camera3D.position.x = -0.115 * aspect * $Camera3D.position.z
	$Camera3D.rotation.x = -atan(2.0 / $Camera3D.position.z)


func _process(delta: float) -> void:
	elapsed += delta
	$Manta.position.y = 2 + sin(elapsed * 1.6) * 0.12
	$Manta.rotation.z = sin(elapsed) * 0.022


func lamp(at: Vector3, tint: Color, power: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = tint
	light.light_energy = power
	light.omni_range = reach
	add_child(light)


func part(mesh: PrimitiveMesh, at: Vector3, tint: Color) -> MeshInstance3D:
	if not materials.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.metallic = 0.36
		mat.roughness = 0.38
		if tint in [LIGHT, BLUE]:
			mat.emission_enabled = true
			mat.emission = tint
			mat.emission_energy_multiplier = 4
		materials[tint] = mat
	var item := MeshInstance3D.new()
	mesh.material = materials[tint]
	item.mesh = mesh
	item.position = at
	add_child(item)
	return item


func box(at: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(mesh, at, tint)


func build_pad() -> void:
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.colors = PackedColorArray([Color(0, 0, 0, 0.9), Color(0, 0, 0, 0)])
	fade.fill = GradientTexture2D.FILL_RADIAL
	fade.fill_from = Vector2(0.5, 0.5)
	fade.fill_to = Vector2(1, 0.5)
	var shade := StandardMaterial3D.new()
	shade.albedo_texture = fade
	shade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var shadow := PlaneMesh.new()
	shadow.size = Vector2(10, 7)
	var patch := part(shadow, Vector3.ZERO, DARK)
	patch.material_override = shade
	patch.rotation.y = $Manta.rotation.y

	box(Vector3(0, -0.22, 6), Vector3(48, 0.4, 40), DARK)
	for radius: float in [5.8, 5.2, 4.1]:
		var ring := TorusMesh.new()
		ring.inner_radius = radius - 0.045
		ring.outer_radius = radius + 0.045
		part(ring, Vector3.ZERO, LIGHT if radius == 5.2 else STEEL)
	for i in 48:
		var angle := TAU * i / 48
		var point := Vector3(sin(angle), 0, cos(angle)) * 5.5
		box(point, Vector3(0.35, 0.03, 0.36), PAINT if i % 6 < 3 else STEEL).rotation.y = angle
	for i in range(-5, 6):
		box(Vector3(i * 3, -0.018, 6), Vector3(0.025, 0.01, 38), STEEL)


func build_hall() -> void:
	# Leave an opening behind the port wing for the city.
	for side in [-1, 1]:
		box(Vector3(-3 + side * 13, 6, -11), Vector3(19, 13, 1), DARK)
		box(Vector3(-3 + side * 3.6, 5, -10), Vector3(0.07, 10, 0.1), BLUE)
		for i in 6:
			var x: float = -3 + side * (4 + 2.5 * i)
			box(Vector3(x, 5, -10), Vector3(0.4, 10, 0.6), STEEL)
			box(Vector3(x + side, 5.6, -10), Vector3(1.6, 0.09, 0.25), LIGHT)
			box(Vector3(x, 3, -9.9), Vector3(0.12, 4, 0.6), PAINT)
	for i in 9:
		var x := i * 1.8 - 11
		var height := 4 + (i * 13 % 9)
		box(Vector3(x, 0, -21 - i % 3), Vector3(1.7, height * 2, 2), STEEL)
		for j in height:
			box(Vector3(x, j, -19.9 - i % 3), Vector3(1.1, 0.09, 0.1), LIGHT if i % 3 == 0 else BLUE)
	for i in 5:
		box(Vector3(0, 7.3, i * 3 - 10), Vector3(38, 0.55, 0.65), STEEL)
		box(Vector3(0, 7, i * 3 - 10), Vector3(8, 0.08, 0.2), LIGHT)
	box(Vector3(0, 8, 0), Vector3(48, 0.5, 25), DARK)


func service_arm(side: int) -> void:
	var start := Vector3(side * 7, 7.3, -2)
	var elbow := Vector3(side * 5, 5.6, -2)
	var tip := Vector3(side * 3.4, 5, -2)
	for point: Vector3 in [elbow, tip]:
		var bar := box((start + point) / 2, Vector3(start.distance_to(point), 0.37, 0.48), PAINT)
		bar.rotation.z = (Vector2(point.x, point.y) - Vector2(start.x, start.y)).angle()
		var joint := CylinderMesh.new()
		joint.top_radius = 0.32
		joint.bottom_radius = 0.32
		joint.height = 0.64
		part(joint, point, DARK).rotation.x = PI / 2
		box(point + Vector3(0, 0, 0.33), Vector3(0.25, 0.06, 0.04), LIGHT)
		start = point
	box(tip - Vector3.UP * 0.4, Vector3(0.22, 0.6, 0.24), STEEL)
	box(tip - Vector3.UP * 0.72, Vector3(0.38, 0.05, 0.28), LIGHT)
