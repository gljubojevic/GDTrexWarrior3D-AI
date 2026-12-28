@tool
extends StaticBody3D

# Shared by the independent arena generators. The grid dimensions stay
# fixed while the world distance represented by a cell varies by arena.
const HALF := Vector2i(96, 144)
const CONCRETE := Color("928d84")
const ROAD := Color("394452")
const WALL := Color("526378")
const DARK := Color("202939")
const IRON := Color("292b32")
const OXIDE := Color("985230")
const WORKLIGHT := Color(3.4, 1.65, 0.58)
const STEEL := Color("91a1ac")
const ORANGE := Color("fe722c")
const LIGHT := Color(0.16, 1.58, 1.92)
const PINK := Color(1.82, 0.12, 0.99)
const GOLD := Color(1.86, 1.14, 0.38)

var cell_metres: int
# Optional road profile for arenas where drones must follow changes in elevation.
var drone_ground_height: Callable
var map_blocks: Array[Rect2] = []
var grain := NoiseTexture2D.new()
var batches: Dictionary[Color, Array] = {}


func _init(metres_per_cell := 1) -> void:
	cell_metres = metres_per_cell


func draw_map(canvas: Control, origin: Vector2) -> void:
	for footprint in map_blocks:
		canvas.draw_rect(Rect2(origin + footprint.position / cell_metres,
			footprint.size / cell_metres), Color("7393a4"))


func prepare_grain() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.075
	grain.noise = noise
	grain.seamless = true


func block(at: Vector3, size: Vector3, color: Color) -> void:
	box(at, size, color)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	collider.position = at
	add_child(collider)


func box(at: Vector3, size: Vector3, color: Color, tilt := 0.0) -> void:
	if not batches.has(color):
		batches[color] = []
	batches[color].append(Transform3D(Basis(Vector3.BACK, tilt) * Basis.from_scale(size), at))


func build_batches() -> void:
	for color in batches:
		var mesh := BoxMesh.new()
		mesh.material = finish(color)
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = mesh
		batch.instance_count = batches[color].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i, batches[color][i])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = batch
		add_child(instance)
	batches.clear()


func surface_material(shader: Shader) -> ShaderMaterial:
	var surface := ShaderMaterial.new()
	surface.shader = shader
	surface.set_shader_parameter("grain", grain)
	bind_asphalt(surface)
	return surface


static func bind_asphalt(surface: ShaderMaterial) -> void:
	surface.set_shader_parameter("asphalt_color", preload("res://arenas/shared/materials/asphalt_02_diff_2k.jpg"))
	surface.set_shader_parameter("asphalt_arm", preload("res://arenas/shared/materials/asphalt_02_arm_2k.jpg"))
	surface.set_shader_parameter("asphalt_normal", preload("res://arenas/shared/materials/asphalt_02_nor_gl_2k.jpg"))


static func bind_mineral(surface: ShaderMaterial) -> void:
	surface.set_shader_parameter("mineral", preload("res://arenas/shared/materials/concrete_wall_006_diff_1k.jpg"))
	surface.set_shader_parameter("mineral_arm", preload("res://arenas/shared/materials/concrete_wall_006_arm_1k.jpg"))
	surface.set_shader_parameter("mineral_normal", preload("res://arenas/shared/materials/concrete_wall_006_nor_gl_1k.jpg"))


func plate_material(color: Color) -> ShaderMaterial:
	var plate := ShaderMaterial.new()
	plate.shader = preload("res://arenas/shared/materials/plate.gdshader")
	plate.set_shader_parameter("tint", color)
	bind_mineral(plate)
	return plate


func finish(color: Color) -> Material:
	if color == CONCRETE:
		var concrete := ShaderMaterial.new()
		concrete.shader = preload("res://arenas/shared/concrete.gdshader")
		concrete.set_shader_parameter("grain", grain)
		bind_mineral(concrete)
		return concrete
	if color == WALL or color == DARK:
		var facade := ShaderMaterial.new()
		facade.shader = preload("res://arenas/shared/facade.gdshader")
		facade.set_shader_parameter("cladding", color)
		bind_mineral(facade)
		return facade
	if color in [IRON, OXIDE, STEEL, ORANGE]:
		return plate_material(color)
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if color.v > 1:
		material.emission_enabled = true
		material.emission = color
	return material


func pool(at: Vector3, color: Color, radius: float, power: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.light_energy = power
	lamp.light_volumetric_fog_energy = 0.15
	lamp.omni_range = radius
	lamp.position = at
	add_child(lamp)


func truss(x: float, y: float, z: float, bays: int) -> void:
	for offset in [-1, 1]:
		box(Vector3(x, y + offset, z), Vector3(4 * bays, 0.23, 0.42), IRON)
	for i in bays:
		var mid := x - bays * 2 + i * 4 + 2
		box(Vector3(mid, y, z), Vector3(0.18, 2, 0.3), IRON)
		for side in [-1, 1]:
			box(Vector3(mid + side, y, z), Vector3(0.16, 2.85, 0.2), IRON, side * PI / 4)


# Uncollided structural members for distant scenery. Use the existing material batches.
func brace(a: Vector3, b: Vector3, gauge: float, color: Color) -> void:
	var direction := b - a
	var size := Vector3(gauge, direction.length(), gauge)
	box((a + b) * 0.5, size, color)
	var rotation := Basis(Quaternion(Vector3.UP, direction.normalized()))
	batches[color][-1] = Transform3D(rotation.scaled_local(size), (a + b) * 0.5)


func city_block(at: Vector3, span: Vector2, height: float, glass: Color, accent: Color) -> void:
	# Stable variations in elevation, roof plant and service cores at each address.
	var address := absi(hash(Vector2i(roundi(at.x), roundi(at.z))))
	var w := span.x
	var d := span.y
	var flank := -1.0 if address % 2 else 1.0
	var roof := at + Vector3.UP * height
	box(at + Vector3.UP * height * .5, Vector3(w, height, d), glass)
	var core := Vector3(flank * w * .34, 0, 0)
	var rise := minf(height * .21, w * (.24 + .18 * (address % 4)))
	box(at + core + Vector3.UP * (height + rise) * .5,
		Vector3(w * .21, height + rise, d + 1.4), IRON)
	box(roof + core + Vector3.UP * rise, Vector3(w * .225, .65, d + 1.6), STEEL)
	for face: int in [-1, 1]:
		var edge := core + Vector3(0, 0, face * (d * .5 + .81))
		box(at + edge + Vector3.UP * height * .62, Vector3(w * .12, height * .76, .25), STEEL)
		box(roof + edge, Vector3(.48, rise * 1.78, .45), accent)
		var rib := Vector3(face * (.5 * w + .18), height * .5, flank * d * .24)
		box(at + rib, Vector3(.62, height, d * .095), IRON)
	# Set-back mechanical storeys and louvred transfer floors.
	box(roof + Vector3(-flank * w * .09, rise * .28, 0),
		Vector3(w * .57, rise * .56, d * .79), glass)
	for level in range(24 + address % 14, int(height) - 3, 26 + address % 12):
		var floor_at := at + Vector3.UP * level
		box(floor_at, Vector3(w + .8, 2.8, d + .8), IRON)
		for y in [-1.4, 0, 1.4]:
			box(floor_at + Vector3.UP * y, Vector3(w + 1.2, .22, d + 1.2), STEEL)
	if address % 3 == 0:
		var mast := roof + core + Vector3.UP * rise
		var length := w * .82
		box(mast + Vector3.UP * length * .5, Vector3(.62, length, .62), STEEL)
		for side: int in [-1, 1]:
			brace(mast + Vector3(0, 0, side * d * .39), mast + Vector3.UP * length * .68, .21, IRON)
		box(mast + Vector3.UP * length, Vector3.ONE * 1.1, accent)


func local_haze(center: Vector3, size: Vector3, density: float, edge_fade: float) -> void:
	if RenderingServer.get_current_rendering_method() != "forward_plus":
		return
	var haze := FogVolume.new()
	haze.size = size
	haze.position = center
	var mist := FogMaterial.new()
	mist.density = density
	mist.edge_fade = edge_fade
	haze.material = mist
	add_child(haze)


# Centre and half-height are in world metres. Keep the edges beyond the camera's fog range.
func drifting_fog(elevation: float, half_height: float, width: float, density: float,
		wind: Vector2, tint: Color, airglow := 0.0) -> FogVolume:
	if RenderingServer.get_current_rendering_method() != "forward_plus":
		return null
	var material := ShaderMaterial.new()
	material.shader = load("res://arenas/shared/drifting_fog.gdshader")
	material.set_shader_parameter("tint", tint)
	material.set_shader_parameter("bank_width", width)
	material.set_shader_parameter("peak_density", density)
	material.set_shader_parameter("wind", wind)
	material.set_shader_parameter("airglow", airglow)
	var volume := FogVolume.new()
	volume.name = "DriftingFog"
	volume.size = Vector3(960 * cell_metres, half_height * 2, 960 * cell_metres)
	volume.position.y = elevation
	volume.material = material
	add_child(volume, true)
	return volume
