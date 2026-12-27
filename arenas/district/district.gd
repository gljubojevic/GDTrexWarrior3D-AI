@tool
extends "res://arenas/shared/arena_base.gd"

const Road = preload("res://arenas/district/boulevard_road.gd")
const DEPOTS := [
	Rect2(-65, -44, 5, 88), Rect2(60, -44, 5, 88),
	Rect2(-64, -102, 14, 22), Rect2(50, -102, 14, 22),
	Rect2(-64, 80, 14, 22), Rect2(50, 80, 14, 22),
	Rect2(-18, -102, 36, 22), Rect2(-18, 80, 36, 22)
]


func draw_map(canvas: Control, origin: Vector2) -> void:
	for lot: Rect2 in DEPOTS:
		canvas.draw_rect(Rect2(origin + lot.position, lot.size), Color("546576"))
	canvas.draw_rect(Rect2(origin - Vector2(16, 42), Vector2(32, 84)), Color("546576"))
	canvas.draw_rect(Rect2(origin + Vector2(-57, 13), Vector2(14, 22)), Color("ffaf46"))
	for z in [-39, 3]:
		canvas.draw_line(origin + Vector2(-60, z), origin + Vector2(-50, z), Color("71faff"), 3)
		canvas.draw_line(origin + Vector2(-18, z), origin + Vector2(-16, z), Color("71faff"), 3)
	for z in [-22, 26]:
		var at := origin + Vector2(38, z)
		for side in [-1, 1]:
			canvas.draw_line(at + Vector2(11 * side, 0), at + Vector2(22 * side, 0), Color("ff74be"), 3)


func _ready() -> void:
	prepare_grain()
	blue_hour()
	var road := Road.new()
	add_child(road)
	road.build(self, HALF, surface_material(preload("res://arenas/district/pavement.gdshader")))
	block(Vector3(0, 13, 0), Vector3(32, 30, 84), WALL)
	for sign_x in [-1, 1]:
		block(Vector3((HALF.x + 1) * sign_x, 10, 0), Vector3(2, 20, HALF.y * 2 + 4), DARK)
		block(Vector3(0, 10, (HALF.y + 1) * sign_x), Vector3(HALF.x * 2, 20, 2), WALL)
		for z in range(-40, 41, 10):
			box(Vector3(59.6 * sign_x, 9, z), Vector3(0.8, 18, 1), WALL)
			box(Vector3(59.4 * sign_x, 1, z), Vector3(0.2, 0.22, 8), LIGHT)
		for z in range(-80, 81, 10):
			box(Vector3(16.1 * sign_x, 6, z / 2.0), Vector3(0.25, 12, 0.4), DARK)
		for z in range(-56, 57, 8):
			if (sign_x < 0 and z > 0) or (sign_x > 0 and absi(z) <= 24):
				continue
			box(Vector3(38 * sign_x, 0.012, z), Vector3(0.25, 0.02, 4), STEEL)
		for x in range(-32, 33, 8):
			box(Vector3(x, 0.012, 65 * sign_x), Vector3(4, 0.02, 0.25), STEEL)
		for x in [-78, -38, 38, 78]:
			# Striped turn markers face both travel directions.
			for i in range(-3, 4):
				box(Vector3(x + i * 2, 4, sign_x * (HALF.y - 0.4)), Vector3(1, 5, 0.3), GOLD, 0.45)
		box(Vector3(0, 1.8, sign_x * 42.2), Vector3(31, 0.22, 0.4), LIGHT)
	for x in [-55, 21, 55]:
		box(Vector3(x, 0.01, 0), Vector3(0.18, 0.02, 116), ORANGE)
	freight_loop()
	landing_deck()
	warehouse()
	boulevard()
	breach()
	skyline()
	build_batches()


func blue_hour() -> void:
	var sky := get_node_or_null("../Daylight") as WorldEnvironment
	if not sky:
		return
	var env := sky.environment.duplicate(true) as Environment
	sky.environment = env
	env.ambient_light_energy = 0.22
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.89
	env.ssr_max_steps = 84
	env.glow_intensity = 0.28
	env.fog_light_color = Color("476183")
	env.fog_density = 0.0028
	env.volumetric_fog_length = 232
	env.volumetric_fog_density = 0.00055
	drifting_fog(27, 24, 53, .014, Vector2(1.7, -.5), Color("93bef9"), .36)
	drifting_fog(68, 34, 98, .005, Vector2(2.6, .3), Color("c1c6ec"), .13)
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 0.84
	env.ssao_enabled = true
	env.ssao_radius = 1.65
	env.ssao_intensity = 2.4
	$"../Sun".light_energy = 0.72
	# A narrow row of maintenance spots grazes the wet approach.
	for z in [8, 24, 41]:
		var lamp := SpotLight3D.new()
		lamp.light_color = Color("ffbc7d")
		lamp.light_energy = 34
		lamp.spot_range = 30
		lamp.spot_angle = 27
		lamp.light_volumetric_fog_energy = 1.6
		add_child(lamp)
		lamp.look_at_from_position(Vector3(-48, 15, z), Vector3(-38, 0, z + 4))
	for z in [-32, -14, 1]:
		pool(Vector3(-36, 6, z), Color("ffb260"), 19, 12)
	# Cool light under the upper crossing catches the Manta’s bevels.
	pool(Vector3(-40, 8, 52), Color("b4d6ff"), 15, 9)
	pool(Vector3(-37, 7, 29), Color("feae65"), 17, 7)


func freight_loop() -> void:
	# Leave cross streets at Z = ±65 between the depots and the original loop.
	for lot: Rect2 in DEPOTS:
		var center := lot.get_center()
		var height := 24.0 if lot.size.x > 20 else 18.0
		block(Vector3(center.x, height / 2, center.y), Vector3(lot.size.x, height, lot.size.y), WALL)
		var accent := LIGHT if center.x < 0 else PINK
		for side in [-1, 1]:
			var edge: float = center.y + side * lot.size.y * 0.5
			box(Vector3(center.x, 8, edge), Vector3(lot.size.x, 0.22, 0.4), accent)
			if lot.size.x >= 14:
				label("C   /   02", Vector3(center.x, 5, edge + side * 0.16), side)
			var x: float = center.x + side * lot.size.x * 0.5
			box(Vector3(x, 2, center.y), Vector3(0.35, 0.18, lot.size.y), accent)
			for y in [10, 15, height]:
				box(Vector3(x, y, center.y), Vector3(.9, .34, lot.size.y), IRON)
			for i in range(3, int(lot.size.y) - 2, 6):
				var vent := Vector3(x, 12.5, lot.position.y + i)
				box(vent, Vector3(.46, 4.5, 5.2), IRON)
				for k in range(-3, 4):
					box(vent + Vector3(side * .32, k * .49, 0), Vector3(.24, .16, 5), STEEL)
				box(vent + Vector3(side * .36, 1.99, 0), Vector3(.21, .1, 3), accent)
			for i in range(2, int(lot.size.y), 6):
				box(Vector3(x, 5, lot.position.y + i), Vector3(0.55, 10, 0.65), DARK)
	for side in [-1, 1]:
		for z in range(-112, 113, 8):
			# The northwest dashes are painted directly on the sloping mesh.
			if side > 0 or z > -72:
				box(Vector3(78 * side, 0.012, z), Vector3(0.25, 0.02, 4), STEEL)
			box(Vector3(95.7 * side, 4, z), Vector3(0.5, 0.26, 7.5), LIGHT)
		# Wall recesses and marker lights give a sense of speed on the long runs.
		for z in range(-120, 121, 16):
			var x: float = side * 95.75
			box(Vector3(x, 8, z), Vector3(0.8, 16, 1.5), DARK)
			box(Vector3(x - side * 0.44, 8, z), Vector3(0.12, 12, 0.28), PINK)
			for y in range(6, 11):
				box(Vector3(x, y, z + 8), Vector3(0.6, 0.48, 13), DARK)
		for x in range(-72, 73, 8):
			box(Vector3(x, 9, side * 143.8), Vector3(7.5, 0.2, 0.4), LIGHT)
			box(Vector3(x, 13, side * 143.8), Vector3(0.45, 10, 0.55), DARK)
			if side > 0 or x > -32:
				box(Vector3(x, 0.012, 120 * side), Vector3(4, 0.02, 0.25), STEEL)
		for z in [-42, 0, 42]:
			express_gate(side, z)
		for end in [-1, 1]:
			turn_ring(side, end)


func express_gate(side: int, z: int) -> void:
	var center := 80.5 * side
	block(Vector3(center, 15, z), Vector3(31, 4, 4), DARK)
	truss(center, 18, z, 8)
	for face: int in [-1, 1]:
		# Count the stages in travel order from either direction.
		var stage := 2 - signi(z) * face
		var accent: Color = [LIGHT, PINK, GOLD][stage - 1]
		var caption: String = ["EXPRESS", "MID   /   02", "EXIT   /   03"][stage - 1]
		var front := z + face * 2.2
		box(Vector3(center, 15, front), Vector3(30, 3.8, 0.32), IRON)
		label(caption, Vector3(center, 15, front + face * 0.2), face)
		box(Vector3(center, 13, front), Vector3(31, 0.18, 0.28), accent)
		for edge: int in [-1, 1]:
			for i in stage:
				box(Vector3(center + edge * (10 + i * 1.4), 15, front + face * 0.2),
					Vector3(0.65, 2.5, 0.14), accent, edge * 0.42)
	# Frame the opening against the existing walls, leaving the full lane clear.
	for edge: int in [-1, 1]:
		var x := center + edge * 15.35
		box(Vector3(x, 6.5, z), Vector3(0.7, 13, 3.8), IRON)
		box(Vector3(x - edge * 1.8, 11.4, z), Vector3(0.65, 5, 3), IRON, edge * 0.8)
		for offset: int in [-1, 1]:
			box(Vector3(x, 6.8, z + offset * 1.95), Vector3(0.42, 9, 0.16), WORKLIGHT)
		for i in 4:
			box(Vector3(x - edge * 0.38, 3 + i * 1.7, z), Vector3(0.12, 0.55, 3), OXIDE)


func turn_ring(side: int, end: int) -> void:
	# The wheel sits behind the perimeter wall above the existing hazard stripes.
	var hub := Vector3(side * 78, 32, end * 151)
	var accent := LIGHT if side < 0 else PINK
	for edge: int in [-1, 1]:
		box(hub + Vector3(edge * 8, -10, end * 2), Vector3(2, 19, 4), IRON)
		var x := hub.x + edge * 12
		for i in 3:
			for half: int in [-1, 1]:
				box(Vector3(x + side * (i - 1) * 2, 6 + half, end * 143.45),
					Vector3(0.48, 2.65, 0.22), accent, -side * half * 0.68)
	for i in 32:
		var angle := TAU * i / 32
		var radial := Vector3(cos(angle), sin(angle), 0)
		box(hub + radial * 10, Vector3(2.4, 2.2, 3), IRON, angle)
		var lamp := hub + radial * 10 + Vector3.FORWARD * end * 1.6
		box(lamp, Vector3(1.1, 1.75, 0.3), WORKLIGHT if i % 8 == 0 else accent, angle)


func landing_deck() -> void:
	# Keep the middle of the boulevard open for a lap without jumping.
	block(Vector3(-50, 1.25, 24), Vector3(14, 2.5, 22), DARK)
	box(Vector3(-50, 2.5, 24), Vector3(13.9, 0.015, 21.9), WALL)
	for side in [-1, 1]:
		box(Vector3(-50 + side * 6.8, 2.51, 24), Vector3(0.35, 0.05, 22), GOLD)
		box(Vector3(-50, 2.4, 24 + side * 11), Vector3(14, 0.2, 0.1), GOLD)
		for i in range(-2, 3):
			box(Vector3(-50 + i * 2.6, 1.1, 24 + side * 11), Vector3(0.6, 2, 0.1), ORANGE, 0.5)
	for z in [40, 42, 44]:
		box(Vector3(-50, 0.02, z), Vector3(8, 0.03, 0.4), GOLD)


func warehouse() -> void:
	# Through lanes at X = -38 and -24 share a wide broken doorway.
	for z in [-39, 3]:
		block(Vector3(-55, 9, z), Vector3(10, 18, 2), CONCRETE)
		block(Vector3(-17, 9, z), Vector3(2, 18, 2), CONCRETE)
		block(Vector3(-34, 15, z), Vector3(32, 6, 2), CONCRETE)
	for z in range(-36, 4, 6):
		block(Vector3(-38, 18, z), Vector3(44, 1, 4.8), DARK)
		block(Vector3(-53, 9, z), Vector3(1.6, 18, 1.6), DARK)
	# Service canopy and elevated crossing.
	block(Vector3(-23, 12, 21), Vector3(14, 1, 34), CONCRETE)
	block(Vector3(-30.6, 6, 20), Vector3(1.2, 12, 3), CONCRETE)
	block(Vector3(-30.6, 9, -29), Vector3(1.2, 18, 8), CONCRETE)
	block(Vector3(-38, 17, 38), Vector3(44, 2, 5), CONCRETE)
	warehouse_front()
	gantry()
	warehouse_light()


func breach() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 603
	for z in [-22, 26]:
		for side in [-1, 1]:
			for i in 4:
				var height: int = 7 + i * 3 + side * 2
				var x: float = 38 + side * (11.5 + 3 * i)
				# Extend the footings below the sloped shoulder.
				block(Vector3(x, height * 0.5 - 0.25, z), Vector3(3, height + 0.5, 4), CONCRETE)
				# Broken caps and exposed reinforcement sit above the solid wall.
				for j in 5:
					var offset := rng.randf_range(-1, 1)
					box(Vector3(x + offset, height + 0.6, z + rng.randf_range(-1.6, 1.6)),
						Vector3(0.09, rng.randf_range(1.7, 3.8), 0.09), DARK, rng.randf_range(-0.45, 0.45))
				for face in [-1, 1]:
					var front: float = z + face * 2
					box(Vector3(x, height, front - face * 0.72), Vector3(2.45, 0.84, 1.6),
						CONCRETE, rng.randf_range(-0.4, 0.4))
					for j in 6:
						box(Vector3(x + rng.randf_range(-1, 1), rng.randf_range(0.05, 0.46), front),
							Vector3(rng.randf_range(0.3, 1.1), 0.6, 0.9), CONCRETE, rng.randf_range(-1, 1))
					if i == 1:
						box(Vector3(x, 4, front), Vector3(2.6, 6, 0.24), DARK)
						for j in 4:
							box(Vector3(x, 2.4 + j, front + face * 0.14),
								Vector3(1.7, 0.34, 0.14), GOLD, -side * 0.43)
			for i in 3:
				box(Vector3(38 + side * 10, 2 + i * 0.55, z), Vector3(0.22, 0.19, 4.2), PINK)
			pool(Vector3(38 + side * 9, 3.8, z), Color("ff427e"), 9, 8)
	for side in [-1, 1]:
		for y in [9, 15, 21]:
			block(Vector3(38 + side * 16, y, 2), Vector3(12, 1, 44), CONCRETE)
			for z in range(-19, 24, 3):
				var x: float = 38 + side * 10
				box(Vector3(x, y, z), Vector3(0.4, rng.randf_range(0.4, 1.25), 2.65),
					CONCRETE, rng.randf_range(-0.4, 0.4))
				box(Vector3(x, y + 0.8, z), Vector3(0.08, 2, 0.08), DARK, rng.randf_range(-0.8, 0.8))
				if rng.randf() > 0.56:
					box(Vector3(x + side, y - 0.54, z), Vector3(1.75, 0.14, 0.28), GOLD)
		for z in [-13, 0, 13]:
			var x: float = 38 + side * 15
			block(Vector3(x, 10, z), Vector3(2, 20, 2), DARK)
			for y in [8, 14, 20]:
				box(Vector3(x, y, z), Vector3(9, 0.52, 0.62), STEEL)
				box(Vector3(x - side * 1.9, y - 1.5, z), Vector3(0.32, 4.1, 0.42), ORANGE, side * 0.76)
			box(Vector3(x - side, 4, z), Vector3(0.18, 4.2, 0.3), PINK)
			pool(Vector3(x - side * 3, 6, z), Color("ffc083"), 12, 15)
	# Anchor each fallen section to the remaining second floor.
	broken_floor(-1, 22, rng)
	broken_floor(1, -18, rng)
	for side: int in [-1, 1]:
		# Fragments of the old curb follow the slope outside the dashed lane.
		for z in range(-18, 19, 2):
			var x := 38 + side * rng.randf_range(9.5, 12.0)
			var at := Vector3(x, Road.height_at(x, z), z)
			var grade := atan2(Road.height_at(x + 1, z) - Road.height_at(x - 1, z), 2)
			box(at, Vector3(rng.randf_range(1.3, 2.7), 0.52, 1.85), CONCRETE,
				grade + rng.randf_range(-0.2, 0.2))
			if z % 6 == 0:
				box(at + Vector3.UP * 0.28, Vector3(1.7, 0.09, 0.16), GOLD, grade)
			for i in 3:
				var chip_x := x - side * rng.randf_range(1.0, 2.8)
				box(Vector3(chip_x, Road.height_at(chip_x, z), z + i * 0.35),
					Vector3(0.6, 0.44, 0.48), CONCRETE, rng.randf_range(-1, 1))


func broken_floor(side: int, z: int, rng: RandomNumberGenerator) -> void:
	var tilt := side * 0.34
	var axes := Basis(Vector3.BACK, tilt)
	var hinge := Vector3(38 + side * 10, 15, z)
	var size := Vector3(11, 0.9, 5)
	var center := hinge - axes.x * side * 5.5
	box(center, size, CONCRETE, tilt)
	var collider := CollisionShape3D.new()
	var slab := BoxShape3D.new()
	slab.size = size
	collider.shape = slab
	collider.transform = Transform3D(axes, center)
	add_child(collider)
	# Fractured lip and bent bars follow the slab down toward its free end.
	var tip := center - axes.x * side * 5.5
	for i in 9:
		var chip := tip + Vector3.BACK * (i - 4) * 0.54
		box(chip, Vector3(rng.randf_range(0.5, 1.6), 0.86, 0.63),
			CONCRETE, tilt + rng.randf_range(-0.3, 0.3))
		var bar := chip - axes.x * side * 0.85
		box(bar, Vector3(2.2, 0.1, 0.1), IRON, tilt)
		if i % 2 == 0:
			box(bar - axes.x * side * 1.05 - Vector3.UP * 0.48,
				Vector3(0.1, 1.1, 0.1), OXIDE, rng.randf_range(-0.42, 0.42))
	for face: int in [-1, 1]:
		var beam := center + Vector3.BACK * face * 2.4 - axes.y * 0.55
		box(beam, Vector3(10, 0.4, 0.38), IRON, tilt)
		for i in 3:
			box(beam + axes.x * (i - 1) * 3 - axes.y * 0.23,
				Vector3(2.1, 0.11, 0.44), WORKLIGHT, tilt)


func ruins_crane(end: int) -> void:
	# Leave the boom visible above the far wall in either direction.
	var mast := Vector3(49, 0, end * 169)
	for x in [-2, 2]:
		box(mast + Vector3(x, 35, 0), Vector3(0.8, 70, 3), OXIDE)
	for i in 14:
		box(mast + Vector3(0, 2.5 + 5 * i, 0), Vector3(0.52, 6.4, 1),
			IRON, 0.67 if i % 2 else -0.67)
	truss(36, 54, mast.z, 13)
	box(mast + Vector3(-13, 52.6, 0), Vector3(52, 0.7, 1), WORKLIGHT)
	box(mast + Vector3(9, 51, 0), Vector3(8, 4, 5), IRON)
	box(mast + Vector3(0, 70, 0), Vector3(1.8, 1.8, 2), PINK)
	box(mast + Vector3(-18, 62, 0), Vector3(39, 0.45, 0.45), IRON, 0.4)
	box(mast + Vector3(-26, 42, 0), Vector3(0.42, 21, 0.42), IRON)
	box(mast + Vector3(-26, 32, 0), Vector3(3, 3, 3), GOLD)


func skyline() -> void:
	for end in [-1, 1]:
		ruins_crane(end)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2412
	for x in range(-182, 183, 26):
		for z in range(-234, 235, 26):
			if abs(x) < HALF.x + 12 and abs(z) < HALF.y + 12:
				continue
			var h := rng.randf_range(24, 126)
			if x in [26, 52] and absi(z) >= 156:
				h = 18 + h * 0.07
			# Keep the illuminated wheels clear of the window grid at both ends.
			if absi(x) == 78 and absi(z) >= 156:
				continue
			# Leave a notch over the north turn. Keep the seeded city elsewhere.
			if z <= -156 and x >= -104 and x <= 26:
				if x == -26 and z == -182:
					beacon_tower(Vector3(x, 0, z))
					continue
				if x in [-52, -26, 0]:
					h = 22 + h * 0.18
				elif z == -156:
					h *= 0.56
			var neon := PINK if z % 3 else LIGHT
			city_block(Vector3(x, 0, z), Vector2(22, 22), h, WALL if x % 3 else DARK, neon)
			if h > 45 and z % 3 == 0:
				box(Vector3(x, h * .71, z), Vector3(22.5, .33, 22.5), neon)
	# Enclosed pedestrian links between the upper floors behind the perimeter.
	for side: int in [-1, 1]:
		var crossing := Vector3(13, 21, side * 182)
		box(crossing, Vector3(30, 4, 5), IRON)
		truss(13, 21, side * 179.1, 7)
		for x in range(1, 26, 2):
			box(Vector3(x, 21, side * 179.46), Vector3(1.7, 1.65, .12), GOLD if x % 5 else DARK)
	# Service galleries and illuminated plant along the central exchange.
	for face: int in [-1, 1]:
		var z := 42.45 * face
		for floor_y in [15, 24, 28]:
			box(Vector3(0, floor_y, z), Vector3(32, .48, 1.5), IRON)
			for k in range(-15, 16, 3):
				box(Vector3(k, floor_y + .72, z + face * .68), Vector3(.1, 1.5, .12), STEEL)
			box(Vector3(0, floor_y + 1.42, z + face * .68), Vector3(30, .11, .13), STEEL)
		for x in [-14, -7, 7, 14]:
			box(Vector3(x, 20, z), Vector3(.85, 16, .96), IRON)
			box(Vector3(x, 21, z + face * .52), Vector3(.19, 12, .12), LIGHT)
		for x in [-11, 6]:
			box(Vector3(x, 30, face * 35), Vector3(8, 4, 12), IRON)
			for y in range(6):
				box(Vector3(x, 29 + y * .44, face * 41.1), Vector3(7, .13, .32), STEEL)


func beacon_tower(base: Vector3) -> void:
	# Two offset spires share a stepped podium above the C / 02 exit.
	box(base + Vector3(0, 21, 0), Vector3(23, 42, 22), DARK)
	for side: int in [-1, 1]:
		var height := 29 + side * 10
		var foot := base + Vector3(side * 5, 42, 0)
		var crown := foot + Vector3.UP * height
		box(foot + Vector3.UP * height / 2, Vector3(8, height, 14), WALL)
		box(foot + Vector3(side * 3, height / 2.0, 7.1), Vector3(0.65, height, 0.3), LIGHT)
		box(crown, Vector3(9, 4, 15), IRON)
		box(crown, Vector3(9.2, 1, 15.2), PINK)
		box(crown + Vector3.UP * 8, Vector3(0.65, 12, 0.65), IRON)
		box(crown + Vector3.UP * 14, Vector3.ONE, WORKLIGHT)


func orbit_sign(at: Vector3, size: Vector2, ink: Color, yaw: float) -> void:
	var panel := QuadMesh.new()
	panel.size = size
	var material := ShaderMaterial.new()
	material.shader = preload("res://arenas/district/orbit_sign.gdshader")
	material.set_shader_parameter("ink", ink)
	material.set_shader_parameter("aspect", size.aspect())
	panel.material = material
	var display := MeshInstance3D.new()
	display.mesh = panel
	display.position = at
	display.rotation.y = yaw
	display.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(display)


func label(value: String, at: Vector3, face: int) -> void:
	var node := Label3D.new()
	node.text = value
	node.modulate = Color(1.7, 2.2, 2.5)
	node.line_spacing = -24
	node.font_size = 100
	node.pixel_size = 0.032
	node.position = at
	node.rotation.y = PI if face < 0 else 0
	add_child(node)


func warehouse_front() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2201
	for face: int in [-1, 1]:
		var z := 4.0 if face > 0 else -40.0
		# Broken slab ends, short lengths of exposed reinforcement and fallen masonry.
		for i in 32:
			var x := -49.5 + i
			var depth := rng.randf_range(0.05, 0.65) + maxf(0, absf(x + 34) - 11) * 0.58
			box(Vector3(x, 12.4 - depth / 2, z), Vector3(1.2, depth, 1.3),
				CONCRETE, rng.randf_range(-0.4, 0.4))
			if i % 3 and depth > 0.7:
				box(Vector3(x, 11.6 - depth, z), Vector3(0.05, 2.2, 0.08),
					IRON, rng.randf_range(-0.55, 0.55))
		for i in 54:
			var x := rng.randf_range(-57, -47)
			var spread := maxf(0, 1 - absf(x + 52) / 5)
			var scale := rng.randf_range(0.18, 1.1) * (0.35 + spread)
			box(Vector3(x, spread * rng.randf_range(0, 1.7), z + face * rng.randf_range(0, 3)),
				Vector3(scale * 1.5, scale, scale), CONCRETE, rng.randf_range(-1, 1))
		# Broken courses climb the jambs above the clearance of the flight lanes.
		for side: int in [-1, 1]:
			var edge := -34 + side * 16
			for i in 12:
				var reach := 0.35 + pow(i / 11.0, 2) * 3.8 + 0.25 * sin(i * 7.7 + side)
				var corner := Vector3(edge - side * reach * 0.5, 6.6 + i * 0.49, z)
				box(corner, Vector3(reach + 0.42, 0.54, 1.65), CONCRETE, side * 0.09)
				box(corner + Vector3(-side * reach * 0.45, 0, face * 0.82),
					Vector3(0.65, 0.52, 0.48), CONCRETE, sin(i * 2.4))
				if i % 4 == 2:
					box(corner - Vector3.RIGHT * side * reach * 0.5,
						Vector3(1.65, 0.06, 0.08), IRON, side * 0.32)
		# Recessed clerestory panes and a torn fascia frame the breach.
		truss(-34, 13.7, z + face * 0.56, 8)
		for i in 21:
			var pane_x := -58.0 + i * 2.0
			box(Vector3(pane_x, 16.4, z), Vector3(1.86, 2.35, 0.32), IRON)
			for j in 3:
				var glass := Color("755044") if rng.randf() > 0.3 else Color("273246")
				box(Vector3(pane_x, 15.65 + j * 0.73, z + face * 0.18), Vector3(1.64, 0.64, 0.1), glass)
		for i in 12:
			var x := -59 + i * 3.75
			box(Vector3(x, 16, z), Vector3(0.27, 5.3, 0.48), IRON)
			box(Vector3(x, 19.5, z), Vector3(0.1, 2.5, 0.12), IRON)
		for y in [18.1, 19.6, 20.45]:
			box(Vector3(-38, y, z), Vector3(44, 0.12, 0.24), IRON)
		var sign_z := z + face * 0.5
		for i in 10:
			box(Vector3(-54.7, 2.5 + i * 0.28, sign_z), Vector3(8, 0.18, 0.5), IRON)
		box(Vector3(-54.7, 7.6, sign_z), Vector3(8.3, 4.8, 0.6), IRON)
		label("B / 01", Vector3(-54.7, 7.6, sign_z + face * 0.34), face)
		for i in 3:
			box(Vector3(-54.7 + (i - 1) * 0.8, 6, sign_z + face * 0.34), Vector3(0.4, 0.72, 0.1), OXIDE, 0.55)
		box(Vector3(-54.7, 10.1, sign_z), Vector3(8.4, 0.12, 1), WORKLIGHT)
		for x in [-50, -18]:
			box(Vector3(x, 6, z), Vector3(0.35, 12, 0.34), IRON)
			for i in 3:
				box(Vector3(x, 3 + i * 1.12, sign_z), Vector3(0.2, 0.78, 0.14), WORKLIGHT)
		box(Vector3(-47, 10.6, z + face * 0.7), Vector3(9, 0.45, 0.55), IRON, 0.49)
		box(Vector3(-46.9, 10.3, z + face * 0.7), Vector3(9, 0.1, 0.63), OXIDE, 0.49)


func gantry() -> void:
	# Open web roof frames, side galleries and the overhead crane.
	for z in range(-36, 4, 6):
		for x in [-59.6, -16.4]:
			for y in [4.1, 10.4, 12.4]:
				for i in 6:
					var window := Vector3(x, y, z - 2.5 + i)
					box(window, Vector3(0.18, 1.72, 0.89), OXIDE)
					box(window, Vector3(0.21, 1.54, 0.78), Color("906045") if (z + i) % 4 else DARK)
					box(window, Vector3(0.23, 0.055, 0.9), IRON)
		truss(-38, 15.8, z, 11)
		for side in [-1, 1]:
			var x: float = -38 + side * 20.5
			box(Vector3(x, 8, z), Vector3(0.65, 16, 0.7), IRON)
			box(Vector3(x - side * 1.6, 13.4, z), Vector3(0.36, 5.4, 0.44), IRON, side * 0.7)
			box(Vector3(x - side * 0.5, 7.9, z), Vector3(2.4, 0.32, 6), IRON)
			for i in 4:
				box(Vector3(x - side * 1.6, 8.6, z - 3 + i * 1.5), Vector3(0.08, 1.4, 0.08), OXIDE)
			box(Vector3(x - side * 1.6, 9.3, z), Vector3(0.12, 0.1, 6), OXIDE)
			box(Vector3(x - side, 7.6, z), Vector3(0.3, 0.13, 3.8), WORKLIGHT)
			box(Vector3(x - side * 0.45, 3.6, z), Vector3(0.24, 4.4, 0.18), STEEL)
	for z in [-11, -8]:
		box(Vector3(-38, 13, z), Vector3(42, 1.5, 0.6), OXIDE)
		for y in [12.3, 13.7]:
			box(Vector3(-38, y, z), Vector3(42, 0.22, 1.1), ORANGE)
		for i in 18:
			box(Vector3(-57 + i * 2.2, 13, z), Vector3(0.13, 1.4, 0.8), IRON)
	box(Vector3(-46, 12.2, -9.5), Vector3(4.5, 1.3, 5), IRON)
	for x in [-46.5, -45.5]:
		box(Vector3(x, 10.5, -9.5), Vector3(0.08, 3.2, 0.08), IRON)
	box(Vector3(-46, 8.9, -9.5), Vector3(1.7, 0.9, 0.8), ORANGE)
	for i in 9:
		var angle := i * 0.56
		box(Vector3(-46 + sin(angle) * 0.52, 7.95 + cos(angle) * 0.52, -9.5),
			Vector3(0.42, 0.25, 0.25), IRON, -angle)


func warehouse_light() -> void:
	# Confine the haze to the shed so the street and HUD stay crisp.
	var haze := FogVolume.new()
	haze.size = Vector3(44, 18, 44)
	haze.position = Vector3(-38, 9, -18)
	var dust := FogMaterial.new()
	dust.density = 0.014
	dust.edge_fade = 0.18
	haze.material = dust
	add_child(haze)
	# Follow the open seams between the six-metre roof bays.
	for z: int in [-33, -21, -3]:
		var shaft := SpotLight3D.new()
		shaft.position = Vector3(-27, 17.1, z)
		shaft.light_color = Color("ffb564")
		shaft.light_energy = 72
		shaft.light_volumetric_fog_energy = 3.2
		shaft.spot_range = 34
		shaft.spot_attenuation = 0.72
		shaft.spot_angle = 7
		shaft.spot_angle_attenuation = 0.65
		add_child(shaft)
		var landing_x := -42 if z == -21 else -47
		shaft.look_at_from_position(shaft.position, Vector3(landing_x, 0, z + 3))
		box(Vector3(-27, 17.42, z), Vector3(6, 0.08, 0.7), WORKLIGHT)
	for z in [-34, -18, -2]:
		pool(Vector3(-48, 6, z), Color("ff9c4a"), 15, 8)
		pool(Vector3(-23, 6, z), Color("ffa34f"), 14, 7)


func boulevard() -> void:
	# Flush catch basins, maintenance hatches and conduits along the landing deck.
	for side in [-1, 1]:
		var x: float = -38.0 + side * 4.65
		for i in 12:
			var z := 9 + i * 4
			box(Vector3(x, 0.009, z), Vector3(0.34, 0.012, 3.92), IRON)
			for j in 17:
				box(Vector3(x, 0.018, z - 1.76 + j * 0.22), Vector3(0.32, 0.014, 0.04), STEEL)
	for i in range(14, 35, 3):
		box(Vector3(-42.99, 1.15, i), Vector3(.06, 1.9, 2.92), IRON)
		for y in range(5):
			box(Vector3(-42.93, 1 + y * .14, i), Vector3(.08, .045, 2.1), STEEL)
		box(Vector3(-42.94, 2.19, i), Vector3(.08, .06, 1.35), WORKLIGHT)
	# Mount the displays above the pipes, clear of the B / 01 lettering.
	for z: float in [16, 32]:
		box(Vector3(-59, 11.9, z), Vector3(0.5, 5.6, 14), IRON)
	orbit_sign(Vector3(-58.72, 11.9, 32), Vector2(13.6, 5.2), Color("ef64ff"), PI / 2)
	for i in 23:
		var height := 0.4 + 3.6 * pow(cos(i * 0.45) * sin(i * 0.88), 2)
		box(Vector3(-58.7, 11.9, 10.5 + i * 0.5), Vector3(0.06, height, 0.29), PINK)
	box(Vector3(-54.8, 13, 4.5), Vector3(9, 4.4, 0.5), IRON)
	orbit_sign(Vector3(-54.8, 13, 4.78), Vector2(8.6, 4), Color("42deff"), 0)
	# Track and maintenance walkway over the approach.
	for z in [35.5, 40.5]:
		truss(-38, 19.2, z, 11)
		for y in [16.2, 17.9]:
			box(Vector3(-38, y, z), Vector3(44, 0.26, 0.5), IRON)
		for x in range(-58, -16, 4):
			box(Vector3(x, 16, z), Vector3(1.3, 0.12, 0.36), WORKLIGHT)
	for z in range(6, 38, 5):
		box(Vector3(-23, 11.2, z), Vector3(14, 0.5, 0.42), IRON)
		box(Vector3(-23, 10.9, z), Vector3(5, 0.1, 0.3), LIGHT)
	for x in [-29.8, -16.3]:
		box(Vector3(x, 12, 21), Vector3(0.55, 1.4, 34), IRON)
		box(Vector3(x, 11.6, 21), Vector3(0.61, 0.09, 34), LIGHT)
	for side in [-1, 1]:
		var z: float = 20 + side * 1.53
		box(Vector3(-30.6, 5, z), Vector3(1.1, 7.2, 0.1), IRON)
		for i in 8:
			box(Vector3(-30.6, 2.5 + i * 0.8, z + side * 0.07), Vector3(0.97, 0.29, 0.14), GOLD, 0.36)
	for x in [-29.7, -16.3]:
		for z in [9, 20, 32]:
			box(Vector3(x, 11.0, z), Vector3(0.18, 0.8, 0.24), STEEL)
	for side in [-1, 1]:
		var x: float = -38 + side * 21.6
		# Service pipes and supports disappear beneath the covered loading lane.
		for height in [1.4, 2.0, 7.3]:
			box(Vector3(x - side * 0.54, height, 24), Vector3(0.23, 0.26, 40), IRON)
		for z in [8, 16, 24, 32, 40]:
			for y in range(5):
				box(Vector3(x - side * 0.27, 5 + y * 0.3, z), Vector3(0.3, 0.16, 3.4), IRON)
		for z in range(6, 44, 4):
			box(Vector3(x, 10, z), Vector3(0.65, 20, 0.8), IRON)
			box(Vector3(x - side * 0.36, 6, z), Vector3(0.1, 5, 0.13), STEEL)
			for y in [4, 4.5, 15]:
				box(Vector3(x, y, z - 2), Vector3(0.8, 0.2, 4), STEEL)
		for z in [14, 32]:
			pool(Vector3(x - side * 3, 5, z), Color("149fff") if side > 0 else Color("ff208a"), 18, 7)
			box(Vector3(x - side * 0.5, 9, z), Vector3(0.4, 0.15, 13), PINK if side < 0 else LIGHT)
