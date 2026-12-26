@tool
extends "res://arenas/shared/arena_base.gd"

const ShieldPad = preload("res://combat/shield_pad.gd")
const Weather = preload("res://arenas/shared/weather.gd")
const BAY_Z := 224
const BAY_COUNT := 4
const BAY_LENGTH := 32
const BAY_END := BAY_Z - (BAY_COUNT - 1) * BAY_LENGTH
const BAY_WALL := -52.0
const CELL := 4
const END := HALF.y * CELL
const GATE_LIGHT := Color(0.16, 0.87, 1.24)
const AMBER := Color("ea8126")
const PLATE := Color("465467")
const SEA := Color("16425c")

var wetness := preload("res://arenas/industrial_waterfront/wetness.gd").new()
@onready var pad: ShieldPad = $"../ShieldPad"
@onready var pad_light: OmniLight3D = $"../ShieldPad/PadLight"
@onready var weather: Weather = $"../Weather"


func _init() -> void:
	super(CELL)


func _ready() -> void:
	prepare_grain()
	var daylight: WorldEnvironment = $"../Daylight"
	daylight.environment = daylight.environment.duplicate(true)
	# Limit halos around the gate lamps where they cross the cockpit dials.
	daylight.environment.glow_intensity = 0.12
	daylight.environment.glow_hdr_threshold = 1.15
	daylight.environment.adjustment_enabled = true
	daylight.environment.adjustment_contrast = 1.035
	daylight.environment.adjustment_saturation = 0.96
	daylight.environment.ssr_max_steps = 64
	daylight.environment.fog_density = 0.00115
	daylight.environment.volumetric_fog_enabled = false
	daylight.environment.fog_sky_affect = 0.18
	var road := preload("res://arenas/industrial_waterfront/approach_road.gd").new()
	add_child(road)
	road.build(self, END, finish(ROAD))
	for side in [-1, 1]:
		block(Vector3(0, 6, side * (END + 1)), Vector3(396, 12, 2), WALL)
		block(Vector3(side * 197, 4, 0), Vector3(2, 8, END * 2), CONCRETE)
		box(Vector3(side * 195.9, 3, 0), Vector3(0.3, 0.3, END * 2), LIGHT)
		for z in [-172, 172]:
			pier(side * 72, z, 40, 168, 38)
		for z in range(-256, 257, 32):
			if abs(z) < 88 or (side == -1 and z >= BAY_END and z <= BAY_Z):
				continue
			var gate := absi(z) == 256
			box(Vector3(side * 52, 4, z), Vector3(0.4, 6, 1), GATE_LIGHT if gate else WORKLIGHT)
			if gate:
				pool(Vector3(side * 50, 4, z + signi(z) * 2), Color("63afff"), 25, 9)
	crane_hall()
	high_flank()
	harbour()
	build_batches()
	wetness.runoff(-50, 256, 200)
	wetness.prepare()
	if not Engine.is_editor_hint():
		weather.surface_water = wetness.sample


func _physics_process(delta: float) -> void:
	if not Engine.is_editor_hint():
		wetness.advance(weather.raining, delta)
		pad_light.visible = pad.remaining <= 0.0


func draw_map(canvas: Control, origin: Vector2) -> void:
	for x in [-96, 49]:
		canvas.draw_rect(Rect2(origin + Vector2(x, -144), Vector2(47, 288)), Color("162432"))
	canvas.draw_rect(Rect2(origin + Vector2(-49, -50), Vector2(26, 100)), Color("276d78"))
	super.draw_map(canvas, origin)


func finish(color: Color) -> Material:
	if color == ROAD:
		var asphalt := surface_material(preload("res://arenas/industrial_waterfront/waterfront.gdshader"))
		wetness.surfaces.append(asphalt)
		wetness.pavement.append(asphalt)
		return asphalt
	var material := super.finish(color)
	if color == CONCRETE:
		wetness.surfaces.append(material as ShaderMaterial)
	return material


func pier(x: int, z: int, width: int, depth: int, height: int) -> void:
	block(Vector3(x, height * 0.5, z), Vector3(width, height, depth), PLATE)
	map_blocks.append(Rect2(x - width * 0.5, z - depth * 0.5, width, depth))
	for face in [-1, 1]:
		var front: float = z + face * (depth * 0.5 + 0.1)
		box(Vector3(x, 6, front), Vector3(width, 12, 0.2), IRON)
		for i in range(-16, 17, 8):
			box(Vector3(x + i, 5, front + face * 0.2), Vector3(3, 10, 0.3), AMBER, -0.4)
		box(Vector3(x, 13, front), Vector3(width, 0.6, 0.5), GOLD)


func roof(area: Rect2i) -> void:
	var center := Vector2(area.position) + Vector2(area.size) * 0.5
	block(Vector3(center.x, 37, center.y), Vector3(area.size.x, 2, area.size.y), IRON)
	wetness.shelter(area)


func crane_hall() -> void:
	for i in BAY_COUNT:
		var bay := preload("res://arenas/industrial_waterfront/crane_bay.tscn").instantiate()
		var z := BAY_Z - i * BAY_LENGTH
		var size: Vector3 = bay.shape.size
		bay.bay_number = i + 1
		if i > 0:
			bay.name = "CraneBay%02d" % (i + 1)
		bay.position = Vector3(BAY_WALL + size.x / 2, size.y / 2, z)
		add_child(bay)
		var model: MeshInstance3D = bay.get_node("Structure/Backing")
		for slot in model.mesh.get_surface_count():
			if model.mesh.surface_get_material(slot).resource_name in ["Aggregate", "DrainSteel"]:
				wetness.surfaces.append(model.get_active_material(slot))
		map_blocks.append(Rect2(BAY_WALL, z - size.z / 2, size.x, size.z))
		for offset in [-6, 6]:
			pool(Vector3(BAY_WALL + 1.86, 1.1, z + offset), Color("55dfff"), 2.8, 0.72)
		var light := Color("78ecff") if z == BAY_END else Color("ffbe7a")
		pool(Vector3(-46, 5, z), light, 19, 3.2)
	# Leave a 32 x 20 m opening between the central trusses.
	roof(Rect2i(-52, -256, 104, 262))
	roof(Rect2i(-52, 26, 104, 230))
	roof(Rect2i(-52, 6, 36, 20))
	roof(Rect2i(16, 6, 36, 20))
	for z in range(-256, 257, 32):
		if z == BAY_Z:
			continue
		truss(0, 34, z, 26)
		for side in [-1, 1]:
			box(Vector3(side * 36, 32, z), Vector3(14, 0.5, 2), WORKLIGHT)
	for side in [-1, 1]:
		box(Vector3(side * 50, 29, 0), Vector3(4, 3, 512), PLATE)
		box(Vector3(side * 48, 29, 0), Vector3(0.3, 0.4, 512), GOLD)
		for z in range(-256, 257, 32):
			if abs(z) >= 96 and not (side == -1 and z >= BAY_END and z <= BAY_Z):
				box(Vector3(side * 52, 18, z), Vector3(0.5, 28, 4), IRON)
	var crane: StaticBody3D = preload("res://arenas/industrial_waterfront/overhead_crane.tscn").instantiate()
	crane.position.z = BAY_Z
	add_child(crane)
	for side in [-1, 1]:
		pool(Vector3(side * 29, 29, BAY_Z + 13), Color("ffce93"), 48, 14)
	pool(Vector3(0, 18, BAY_Z), Color("ffbb78"), 58, 12)
	far_crane(-220)
	var air := preload("res://arenas/industrial_waterfront/hall_air.gd").new()
	air.name = "HallAir"
	add_child(air)


func far_crane(z: int) -> void:
	box(Vector3(0, 26, z), Vector3(104, 5, 8), AMBER)
	for face in [-1, 1]:
		truss(0, 26, z + face * 4.3, 26)
		box(Vector3(0, 23.6, z + face * 4.3), Vector3(104, 0.45, 0.4), GOLD)
	box(Vector3(-16, 21, z), Vector3(14, 6, 11), IRON)
	box(Vector3(-16, 18, z), Vector3(12, 0.4, 10), GOLD)
	pool(Vector3(0, 18, z), Color("ffbb78"), 58, 12)


func high_flank() -> void:
	# Two solid inclined slabs meet at a 24 m crest. Their box footprints
	# also close this route to the Sentinel's fixed-altitude navigation grid.
	for side in [-1, 1]:
		var slope := Basis(Vector3.RIGHT, side * atan2(24, 200))
		var size := Vector3(104, 28, Vector2(24, 200).length())
		var center := Vector3(-144, 12, side * 100) - slope.y * 14
		block(center, size, ROAD)
		var collider := get_child(-1) as CollisionShape3D
		collider.basis = slope
		batches[ROAD][-1] = Transform3D(slope.scaled_local(size), center)
		for z in range(24, 200, 24):
			for x in [-193, -95]:
				box(Vector3(x, 25 - z * 0.12, side * z), Vector3(1, 2, 3), LIGHT)
	# Broken rail viaduct above the summit.
	wetness.shelter(Rect2i(-196, -7, 102, 14))
	block(Vector3(-150, 53, 0), Vector3(112, 5, 14), IRON)
	for side in [-1, 1]:
		box(Vector3(-144 + side * 40, 45, 0), Vector3(6, 24, 12), OXIDE, side * 0.8)
		block(Vector3(-144 + side * 50, 31, 0), Vector3(4, 16, 12), CONCRETE)


func harbour() -> void:
	box(Vector3(470, -4, 0), Vector3(550, 2, 1600), SEA)
	box(Vector3(360, 12, 0), Vector3(88, 32, 448), OXIDE)
	box(Vector3(360, 26, 0), Vector3(90, 14, 450), IRON)
	box(Vector3(360, 56, 144), Vector3(78, 46, 60), STEEL)
	box(Vector3(360, 74, 144), Vector3(82, 5, 64), IRON)
	box(Vector3(318, 74, 144), Vector3(2, 1, 58), LIGHT)
	box(Vector3(360, 90, 144), Vector3(4, 28, 4), STEEL)
	box(Vector3(360, 104, 144), Vector3(4, 2, 4), PINK)
	for level in [86, 96]:
		box(Vector3(360, level, 144), Vector3(4, 2, 30), IRON)
	for z in range(-210, 224, 14):
		box(Vector3(314, 28, z), Vector3(2, 1, 5), WORKLIGHT)
	for z in [-138, -10]:
		box(Vector3(352, 62, z), Vector3(8, 64, 8), AMBER)
		box(Vector3(352, 92, z - 22), Vector3(6, 5, 60), AMBER)
		box(Vector3(352, 81, z - 46), Vector3(1, 20, 1), IRON)
	for z in range(-192, 100, 32):
		box(Vector3(360, 42, z), Vector3(72, 18, 29), OXIDE if z % 64 else PLATE)
	for x in [-96, 96]:
		box(Vector3(x, 72, -654), Vector3(14, 144, 24), CONCRETE)
		box(Vector3(x, 142, -654), Vector3(15, 3, 25), PINK)
	box(Vector3(0, 58, -654), Vector3(820, 8, 24), IRON)
	for i in range(-12, 13):
		var height := 60 + posmod(i * 83, 180)
		box(Vector3(i * 62, height * 0.5, -800), Vector3(48, height, 60), DARK)
		box(Vector3(-270, height * 0.5, i * 58), Vector3(80, height, 48), WALL)
