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
	daylight.environment.fog_density = 0.00082
	var clouds := ShaderMaterial.new()
	clouds.shader = preload("res://arenas/industrial_waterfront/harbour_sky.gdshader")
	clouds.set_shader_parameter("clouds", preload("res://arenas/industrial_waterfront/belfast_sunset_puresky_2k.hdr"))
	daylight.environment.sky.sky_material = clouds
	daylight.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	daylight.environment.tonemap_exposure = .87
	daylight.environment.ambient_light_energy = .78
	daylight.environment.fog_light_color = Color("566583")
	daylight.environment.ssao_enabled = true
	daylight.environment.ssao_radius = 2.8
	daylight.environment.volumetric_fog_enabled = true
	daylight.environment.volumetric_fog_length = 465
	daylight.environment.volumetric_fog_density = 0.00022
	drifting_fog(17, 17, 92, .0043, Vector2(-2.2, .75), Color("bed9ec"))
	drifting_fog(56, 30, 138, .0046, Vector2(-3.4, 1.8), Color("adbfdf"))
	# Sea mist rises past the hull and dissipates at the quay wall.
	var sea_mist := drifting_fog(14, 20, 74, .024, Vector2(-2.2, 1.4), Color("9ed5ff"), .28)
	sea_mist.size.x = 660
	sea_mist.position.x = 501
	$"../Sun".rotation_degrees = Vector3(-22, 126, 0)
	$"../Sun".light_color = Color("ffcbac")
	$"../Sun".light_energy = 1.42
	$"../Sun".directional_shadow_max_distance = 295
	daylight.environment.fog_sky_affect = 0.05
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
	freight_shed()
	high_flank()
	harbour()
	dock_fittings()
	build_batches()
	wetness.runoff(-50, 256, 200)
	wetness.prepare()
	if not Engine.is_editor_hint():
		weather.surface_water = wetness.sample


func _physics_process(delta: float) -> void:
	if not Engine.is_editor_hint():
		wetness.advance(weather.raining, delta)
		pad_light.visible = pad.remaining <= 0.0
		# Fade direct glare as the cloud cover builds over the exposed apron.
		$"../Sun".light_energy = lerpf(1.42, .24, wetness.water.x)
		$"../Daylight".environment.background_energy_multiplier = lerpf(1.0, .54, wetness.water.x)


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
	if color == SEA:
		var water := ShaderMaterial.new()
		water.shader = preload("res://arenas/industrial_waterfront/harbour.gdshader")
		water.set_shader_parameter("grain", grain)
		return water
	if color in [PLATE, AMBER]:
		var finish_steel := preload("res://arenas/industrial_waterfront/materials/painted_steel.tres").duplicate() as ShaderMaterial
		finish_steel.set_shader_parameter("tint", color)
		finish_steel.set_shader_parameter("tile_metres", 4.0)
		wetness.surfaces.append(finish_steel)
		return finish_steel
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
	for z in range(-248,257,16):
		if abs(z) < 30:
			continue
		truss(0, 33, z, 26)
		for h in [32,34]:
			box(Vector3(0,h,z),Vector3(103,.16,.51),OXIDE)
		for x in [-42,-16,16,42]:
			box(Vector3(x,34,z),Vector3(.34,2,15.9),STEEL)
			box(Vector3(x,32.96,z),Vector3(.18,.09,15.8),OXIDE)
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


func freight_shed() -> void:
	# Keep the visual framing outside the existing route and roof cut-out.
	for end in [-1, 1]:
		var z: float = end * 256
		for side in [-1, 1]:
			var sign_face := Label3D.new()
			sign_face.text = "B / 01" if side < 0 else "DOCK"
			sign_face.modulate = Color("121722")
			sign_face.outline_size = 0
			sign_face.font_size = 128
			sign_face.pixel_size = .056
			sign_face.position = Vector3(side * 72,22,z+end*1.22)
			sign_face.rotation.y = 0 if end > 0 else PI
			add_child(sign_face)
			box(Vector3(side * 72,22,z+end*.96),Vector3(26,10,.42),CONCRETE)
			# Straps and flanges pick out the piers at oblique angles.
			for h in [15,29,34]:
				box(Vector3(side*72,h,z+end*1.22),Vector3(38,.16,.35),OXIDE)
			for j in 7:
				var p := Vector3(side*50,0,end*(250-j*32))
				if side > 0 or end < 0:
					box(p + Vector3.UP*2.7,Vector3(1.4,5.4,5.4),CONCRETE)
					box(p + Vector3.UP*5.5,Vector3(1.6,.33,5.8),IRON)
					for h in [10,23]:
						box(p+Vector3.UP*h,Vector3(3.2,.39,31.9),IRON)
						box(p+Vector3(-side*1.49,h+1.18,0),Vector3(.1,.12,31.9),AMBER)
						for k in 8:
							box(p+Vector3(-side*1.49,h+.57,k*4-14),Vector3(.16,1.21,.16),STEEL)
		for j in range(-48,49,6):
			box(Vector3(j,43,z+end*1.4),Vector3(.32,12,.45),IRON)
			box(Vector3(j,48,z+end*1.4),Vector3(6,.17,.19),OXIDE)
		# Fine sill lights pick out the recessed glazing above the crane.
		for x in range(-44, 49, 8):
			box(Vector3(x,37.6,z + end * 1.4),Vector3(7.7,.15,1.22),IRON)
			box(Vector3(x,37.38,z + end * 1.6),Vector3(2,.085,.16),WORKLIGHT)
		for i in range(-9, 10):
			var x := i * 10
			box(Vector3(x, 42, z), Vector3(9.95, 8, 1.2), PLATE)
			box(Vector3(x, 46, z), Vector3(10, .45, 1.9), IRON)
			for j in 5:
				box(Vector3(x - 4 + j * 2,41,z + end * .66),Vector3(1.75,3.8,.2),IRON)
				for k in 3:
					var window := Vector3(x - 4 + j * 2,39.7 + k * 1.23,z + end * .82)
					box(window,Vector3(1.55,1.08,.14),Color(1.09,.49,.21) if (i+j+k)%5 else DARK)
			box(Vector3(x - 5,42,z + end), Vector3(.38, 9.4, .45), IRON)
		for side in [-1, 1]:
			var x: float = side * 72
			for i in range(-4, 5):
				box(Vector3(x + i * 4.6, 25, z + end * .6),Vector3(.34,24,.87),IRON)
			for y in [14, 30, 35]:
				box(Vector3(x,y,z + end),Vector3(40,.44,2),IRON)
			for i in [-14, 0, 14]:
				box(Vector3(x+i,30,z+end*2),Vector3(2,.35,1.1),WORKLIGHT)
				pool(Vector3(x+i,28,z+end*4),Color("ffb45c"),20,14)
			for j in range(0, 152, 8):
				var depth: float = end * (252 - j)
				var wall: float = side * 51.65
				if side > 0 or end < 0:
					box(Vector3(wall,16,depth), Vector3(.8,32,.64),IRON)
					for h in [9,20,27]:
						box(Vector3(wall,h,depth),Vector3(2,.38,8),OXIDE)
						for k in 5:
							var pane := Vector3(wall - side * .24,h-3,depth-3+k*1.5)
							box(pane,Vector3(.2,4.6,1.35),Color("aa6844") if (k+j)%4 else DARK)
							box(pane,Vector3(.34,.13,1.4),IRON)
				box(Vector3(side * 50,32,depth),Vector3(3.2,1.2,7.8),IRON)
		for i in range(5):
			var depth: float = end * (245 - 32 * i)
			var side := 1 if i%2 else -1
			var key := SpotLight3D.new()
			key.light_color = Color("ffb46d")
			key.light_energy = 92
			key.light_volumetric_fog_energy = 1.52
			key.spot_angle = 13
			key.spot_range = 76
			key.spot_attenuation = .78
			add_child(key)
			key.look_at_from_position(Vector3(side * 36,31,depth), Vector3(side * 10,0,depth+6))
			pool(Vector3(-side*40,7,depth), Color("ffa359"),32,16)
	# Ribbed roof monitors and glazing over the side galleries.
	for z in range(-240, 256, 32):
		if abs(z) < 88:
			continue
		for x in range(-88,89,16):
			box(Vector3(x,43,z),Vector3(.46,13,31),IRON)
			box(Vector3(x+7.7,43.2,z),Vector3(19,.58,31),PLATE,-.63)
			for k in 6:
				box(Vector3(x,44,z - 13 + k * 5),Vector3(.52,9,.33),STEEL)
	var haze := FogVolume.new()
	haze.size = Vector3(104, 35, 510)
	haze.position = Vector3(0,17,0)
	var mist := FogMaterial.new()
	mist.edge_fade = .14
	mist.density = .0032
	haze.material = mist
	add_child(haze)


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
	# Cargo lashings and lattice booms catch the last light behind the quay.
	for z in range(-206,211,12):
		box(Vector3(314,14,z),Vector3(.88,22,.55),IRON)
		box(Vector3(313,26,z),Vector3(1,.21,11.8),AMBER)
		for y in [29,32]:
			box(Vector3(313,y,z),Vector3(.44,.21,12),STEEL)
	for z in [-138, -10]:
		box(Vector3(352, 62, z), Vector3(8, 64, 8), AMBER)
		box(Vector3(352, 92, z - 22), Vector3(6, 5, 60), AMBER)
		box(Vector3(352, 81, z - 46), Vector3(1, 20, 1), IRON)
		for i in range(-3,4):
			box(Vector3(352,62+i*7,z),Vector3(11,.66,11),STEEL)
		box(Vector3(352,70,z-46),Vector3(11,5,16),OXIDE)
		box(Vector3(352,96,z),Vector3(1.6,1.8,1.6),WORKLIGHT)
	for z in range(-192, 100, 32):
		box(Vector3(360, 42, z), Vector3(72, 18, 29), OXIDE if z % 64 else PLATE)
	for x in [-96, 96]:
		box(Vector3(x, 72, -654), Vector3(14, 144, 24), CONCRETE)
		box(Vector3(x, 142, -654), Vector3(15, 3, 25), PINK)
	box(Vector3(0, 58, -654), Vector3(820, 8, 24), IRON)
	for i in range(-12, 13):
		var height := 50 + posmod(i * 83, 124)
		city_block(Vector3(i * 62, 0, -800), Vector2(48, 60), height, DARK, GOLD)
		var base := Vector3(-340 - posmod(i * 43, 149), 0, i * 69)
		city_block(base, Vector2(56, 42), height, WALL, LIGHT)


func dock_fittings() -> void:
	# Project the stern gallery past the hull and step it in towards the waterline.
	for level in 4:
		var y := 6 + level * 7
		box(Vector3(360, y, 223 + level * 2), Vector3(66 + level * 7, 7, 11),
			OXIDE if level < 2 else PLATE)
		for x in range(-28, 29, 7):
			box(Vector3(360 + x, y, 229 + level * 2), Vector3(1, 7, 1.8), IRON)
	box(Vector3(360, 32, 229), Vector3(93, 2, 15), STEEL)
	for j in range(-7, 8):
		var x := 360 + j * 6
		box(Vector3(x, 34, 236), Vector3(.26, 2, .28), IRON)
		if j % 3 == 0:
			box(Vector3(x, 31, 237), Vector3(3.2, .7, .45), WORKLIGHT)
	box(Vector3(360, 35, 236), Vector3(85, .3, .3), AMBER)
	# Deckhouses, projecting bridge wings and an aft funnel.
	for level in [39, 50, 61, 72]:
		var station := Vector3(360, level, 144)
		box(station, Vector3(89, 1, 68), PLATE)
		for j in range(-5, 6):
			var window := station + Vector3(-39.4, -3.2, j * 5)
			box(window, Vector3(1, 3.6, 4.7), IRON)
			box(window + Vector3.LEFT * .6, Vector3(.28, 2, 3.6),
				WORKLIGHT if (j + level) % 4 == 0 else GATE_LIGHT)
			box(window + Vector3(-4.7, 4.1, 0), Vector3(.18, 1.8, .18), STEEL)
		for side: int in [-1, 1]:
			box(station + Vector3(0, -3, side * 30.2), Vector3(77, 3.7, 1), IRON)
			for i in range(-8, 9):
				box(station + Vector3(i * 4.4, -3, side * 30.8), Vector3(3.6, 2.4, .38),
					GATE_LIGHT if i % 3 else WORKLIGHT)
		box(station + Vector3(-44.1, 1.7, 0), Vector3(.22, .22, 65), STEEL)
	box(Vector3(357, 58, 194), Vector3(34, 52, 23), PLATE)
	for x in [347, 367]:
		box(Vector3(x, 81, 194), Vector3(13, 30, 18), OXIDE, -.12)
		for y in [88, 95]:
			box(Vector3(x + 1.5, y, 194), Vector3(14, 3, 19), IRON)
	for z in [-138, -10]:
		for side: int in [-1, 1]:
			var peak := Vector3(352 + side * 3, 110, z)
			brace(peak, Vector3(peak.x, 90, z), 1.4, AMBER)
			brace(peak, Vector3(peak.x, 92, z - 50), .6, STEEL)
			brace(peak, Vector3(peak.x, 92, z + 8), .6, STEEL)
	# Corrugated cargo ends with different stack heights behind the bulwark.
	for z in range(-192, 100, 32):
		for j in [-1, 0, 1]:
			var stack := Vector3(324, 51, z + j * 9)
			for tier in 1 + posmod(z + j, 3):
				var center := stack + Vector3(-2, 4 + tier * 8, 0)
				var paint := OXIDE if (j + tier) % 2 else PLATE
				box(center, Vector3(19, 7.8, 8.7), paint)
				for k in range(-3, 4):
					box(center + Vector3(-9.57, 0, k), Vector3(.29, 7.4, .32), IRON)
	# Exposed lattice at the shed ridge and braced lighting towers at either side.
	for end: int in [-1, 1]:
		var z := 258.0 * end
		truss(0, 47, z, 46)
		for x in range(-80, 81, 20):
			var peak := Vector3(x - 9, 54, z)
			brace(Vector3(x - 9, 47, z), peak, .68, IRON)
			brace(peak, Vector3(x + 9, 47, z), .72, OXIDE)
			brace(peak, Vector3(x - 9, 49, z - end * 17), .56, IRON)
			for k in range(1, 5):
				box(Vector3(x - 9 + k * 3, 50 - k * .54, z), Vector3(.24, 6 - k * 1.06, .3), STEEL)
		for side: int in [-1, 1]:
			var x := 91 * side
			for dx in [-2, 2]:
				box(Vector3(x + dx, 35, z), Vector3(.7, 48, .7), IRON)
			for i in range(11, 59, 4):
				brace(Vector3(x - 2, i, z), Vector3(x + 2, i + 4, z), .39, STEEL)
			box(Vector3(x, 60, z), Vector3(7, 2, 3), PLATE)
			for k in [-2, 0, 2]:
				box(Vector3(x + k, 60, z + end * 1.6), Vector3(1.4, 1.1, .32), WORKLIGHT)
