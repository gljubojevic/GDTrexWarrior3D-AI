@tool
extends "res://arenas/shared/arena_base.gd"

const Road = preload("res://arenas/shared/rolling_road.gd")
const DECK := 12.0
const BEND := 166.0
const HALL := 52.0
const ROOF := 16.0
const TRUSS_Y := ROOF - 1.5
const SHUTTER := Color("455260")
const BLUE := Color("263c4a")
const CHALK := Color("dce5e6")


func _init() -> void:
	super(2)
	drone_ground_height = height_at


static func height_at(x: float, z: float) -> float:
	# The two grades meet under the central island.
	return DECK if x > 0 else DECK * smoothstep(HALL, BEND, absf(z))


func _ready() -> void:
	prepare_grain()
	drifting_fog(51, 24, 92, .0027, Vector2(2.4, -.75), Color("dfedff"))
	drifting_fog(112, 32, 132, .0014, Vector2(4.2, .6), Color("d3e6ff"))
	var road := Road.new()
	add_child(road)
	road.build_surface(self, surface_material(preload("res://arenas/clear_skies/asphalt.gdshader")),
		[-102, -32, 32, 102], range(-264, 265, 2), height_at)
	# Retaining walls leave both ends open for a 64 m radius turn.
	obstacle(Vector3(0, 6, 0), Vector3(64, 22, 332), CONCRETE)
	for side: int in [-1, 1]:
		obstacle(Vector3(102 * side, 7, 0), Vector3(4, 22, 528), CONCRETE)
		obstacle(Vector3(0, 7, 262 * side), Vector3(200, 22, 4), CONCRETE)
		for z in range(-240, 260, 40):
			tower(Vector3((143 + posmod(z, 41)) * side, 0, z), 42 + posmod(z * 5 + side * 37, 82))
		for x in range(-90, 110, 36):
			tower(Vector3(x, 0, side * 304), 52 + posmod(x * 3, 83))
		for i in range(-4, 5):
			chevron(Vector3(i * 7, 15, side * 259.8), side)
		for z in range(-256, 257, 8):
			box(Vector3(101 * side, 19, z), Vector3(0.16, 2, 0.16), IRON)
		box(Vector3(101 * side, 20, 0), Vector3(0.18, 0.18, 518), STEEL)
		for x: int in [-88, 88]:
			beacon(Vector3(x, 94, side * 275), side)
	for z in [-118, -24, 90]:
		tower(Vector3(0, 0, z), 84 + posmod(z, 47))
	# A confined layer catches the light coming through the roof slots.
	var air := FogVolume.new()
	var dust := FogMaterial.new()
	dust.density = .009
	dust.edge_fade = .26
	air.size = Vector3(36,16,104)
	air.position = Vector3(-64,8,0)
	air.material = dust
	add_child(air)
	for z in [-38,-10,24,43]:
		pool(Vector3(-64,11,z),Color("ffd19c"),19,5)
	build_hall()
	streetscape()
	elevated_transit()
	build_batches()


func finish(color: Color) -> Material:
	if color == CONCRETE:
		var wall := ShaderMaterial.new()
		wall.shader = preload("res://arenas/clear_skies/retaining_wall.gdshader")
		wall.set_shader_parameter("grain", grain)
		bind_mineral(wall)
		return wall
	if color in [BLUE, SHUTTER, CHALK]:
		return plate_material(color)
	if color == WALL or color == DARK:
		var glazing := ShaderMaterial.new()
		glazing.shader = preload("res://arenas/clear_skies/glazing.gdshader")
		glazing.set_shader_parameter("tint", color)
		return glazing
	return super.finish(color)


func tower(at: Vector3, height: int) -> void:
	var width := 21 + height % 10
	var glass := WALL if height % 3 else DARK
	city_block(at, Vector2(width, 28), height, glass, LIGHT if height % 2 else PINK)
	# Reflective fins project beyond the glazing on the long faces.
	for side: int in [-1, 1]:
		for z in [-12, -6, 0, 6, 12]:
			var rib := at + Vector3(side * (width * .5 + .32), height * .5, z)
			box(rib, Vector3(.84, height + 1, .32), STEEL)
			if z == 0:
				box(rib + Vector3(side * .48, height * .35, 0), Vector3(.2, height * .3, .48), LIGHT)


func beacon(at: Vector3, side: int) -> void:
	var tint := PINK if at.x < 0 else LIGHT
	box(at, Vector3(23, 35, 3), BLUE)
	for x in [-10, 10]:
		box(at + Vector3(x, 0, -side * 1.6), Vector3(0.45, 31, 0.22), tint)
		box(at + Vector3(x, -55, 0), Vector3(1.6, 78, 1.6), IRON)
	for i in 3:
		for half in [-1, 1]:
			box(at + Vector3(side * (6 - i * 6), half * 5, -side * 1.6), Vector3(12.4, 2, 0.2), tint, side * half * 0.96)


func obstacle(at: Vector3, dimensions: Vector3, color: Color) -> void:
	block(at, dimensions, color)
	var footprint := Vector2(dimensions.x, dimensions.z)
	map_blocks.append(Rect2(Vector2(at.x, at.z) - footprint / 2, footprint))


func chevron(at: Vector3, side: int) -> void:
	for half in [-1, 1]:
		box(at + Vector3(0, 0.9 * half, 0), Vector3(3.2, 0.64, 0.14), GOLD, side * half * 0.68)


func build_hall() -> void:
	# 36 m wide by 16 m high through both portals.
	for x in [-91, -39]:
		obstacle(Vector3(x, ROOF / 2, 0), Vector3(18 if x == -91 else 14, ROOF, 104), BLUE)
	# Roof slots between trusses admit strips of direct sunlight.
	for z in range(-48, 49, 16):
		block(Vector3(-66, ROOF + 2, z), Vector3(68, 4, 8), CONCRETE)
		truss(-64, TRUSS_Y, z, 9)
		for side: int in [-1, 1]:
			var x := -64 + 18 * side
			box(Vector3(x + side * 0.25, ROOF / 2, z), Vector3(0.5, ROOF, 1.3), STEEL)
			box(Vector3(x - side * 0.22, 3, z), Vector3(0.15, 0.16, 12), LIGHT)
			box(Vector3(x - side * 6, ROOF - 0.2, z + 2), Vector3(7, 0.14, 0.6), WORKLIGHT)
		if z < 48:
			for x in range(-80, -45, 4):
				box(Vector3(x, ROOF + 1, z + 8), Vector3(0.26, 0.6, 8), IRON)
			for side: int in [-1, 1]:
				var x := -64 + side * 17.94
				box(Vector3(x, 6, z + 8), Vector3(0.15, 9, 12), IRON)
				for y in range(2, 11):
					box(Vector3(x - side * 0.1, y, z + 8), Vector3(0.12, 0.88, 11.6), SHUTTER)
				box(Vector3(x - side * 0.2, 11, z + 8), Vector3(0.16, 0.28, 11.6), WORKLIGHT)
	for side: int in [-1, 1]:
		build_portal(side)


func build_portal(side: int) -> void:
	var z := side * HALL
	box(Vector3(-64, ROOF + 2, z), Vector3(41, 4, 0.8), IRON)
	box(Vector3(-64, ROOF + 2, z + side * 0.46), Vector3(31, 3.2, 0.2), ORANGE)
	for x in range(-98, -32, 4):
		box(Vector3(x, ROOF + 5.3, z), Vector3(0.16, 2.6, 0.16), IRON)
	box(Vector3(-66, ROOF + 6.6, z), Vector3(68, 0.16, 0.16), IRON)
	for edge: int in [-1, 1]:
		var x := -64 + edge * 19
		box(Vector3(x, ROOF / 2, z), Vector3(2, ROOF, 0.8), CHALK)
		for y in range(1, 16, 3):
			box(Vector3(x, y, z + side * 0.45), Vector3(2, 1.2, 0.15), ORANGE)
		for i in 3:
			box(Vector3(x - edge * (i + 1), ROOF + 2, z + side * 0.55), Vector3(0.5, 2, 0.15), WORKLIGHT, edge * 0.38)
		var wing := x + edge * 6
		box(Vector3(wing, ROOF / 2, z), Vector3(10, ROOF, 0.75), CONCRETE)
		box(Vector3(wing, 8, z + side * 0.4), Vector3(8, 8, 0.24), IRON)
		for i in 10:
			box(Vector3(wing, 5 + i * 0.68, z + side * 0.65), Vector3(7.5, 0.3, 0.52), BLUE)
		box(Vector3(wing, 12.5, z + side * 0.6), Vector3(8, 0.32, 0.28), LIGHT)
	var sign := Label3D.new()
	sign.text = "01    /    FREIGHT"
	sign.font_size = 128
	sign.pixel_size = 0.022
	sign.outline_size = 0
	sign.modulate = DARK
	sign.position = Vector3(-64, ROOF + 2, z + side * 0.6)
	sign.rotation.y = PI if side < 0 else 0.0
	add_child(sign)


func streetscape() -> void:
	# Utilities remain behind the racing line and above jump clearance.
	for side: int in [-1, 1]:
		for z in range(-246, 247, 12):
			var x := 99.87 * side
			var base := height_at(x, z)
			box(Vector3(x,base+1.6,z),Vector3(.34,3.2,.46),IRON)
			for y in [.42,1.8,3.2]:
				box(Vector3(x,base+y,z),Vector3(.29,.12,11.8),STEEL)
		hall_trim(side)
		display(-99.28, side * 107, 1, Color("f250b8"))
		display(-32.72, side * 98, -1, Color("48d5ff"))
		# Low retaining wall pilasters and wind-blown clumps at the road edge.
		for i in range(64, 164, 8):
			var depth := i * side
			var ground := height_at(-64,depth)
			for wall_x: int in [-100,-32]:
				var inward := 1 if wall_x == -100 else -1
				var x := wall_x + inward * .14
				box(Vector3(x,9,depth), Vector3(.36,18,.52),IRON)
				box(Vector3(x,ground+1.23,depth),Vector3(.44,.16,7.99),STEEL)
				box(Vector3(x,16.9,depth),Vector3(.82,.48,7.98),IRON)
				for k in 3:
					box(Vector3(x,13.3+k*.32,depth),Vector3(.26,.17,7.98),OXIDE)
				if i%16 == 0:
					box(Vector3(x,12.6,depth),Vector3(.76,.33,2),WORKLIGHT)
				box(Vector3(x,ground+1.4,depth),Vector3(.48,.1,1.24),WORKLIGHT)
				for k in 18:
					var f := i*3.71+k*1.35
					var tuft := Vector3(x+inward*(.62+sin(f)*.32),ground+.14,depth+sin(f*3)*1.3)
					tuft.y = height_at(tuft.x,tuft.z)+.11
					box(tuft,Vector3(.11,.34+cos(f)*.17,.085),Color("92804a") if k%2 else Color("69723b"),sin(f))
		var z := side * 52
		# A broken parapet and exposed reinforcing bars above the numbered portal.
		var rng := RandomNumberGenerator.new()
		rng.seed = 781 + side
		for i in 34:
			var x := -99 + i * 2
			var h := rng.randf_range(.2,1.45)
			box(Vector3(x,20+h*.5,z),Vector3(1.99,h,1.12),CONCRETE,rng.randf_range(-.13,.13))
			if i % 3:
				box(Vector3(x,21,z+.41),Vector3(.08,h+1.7,.1),OXIDE,rng.randf_range(-.3,.3))
		for x in [-98,-80,-48,-34]:
			box(Vector3(x,22,z),Vector3(.62,6,.64),IRON)
			box(Vector3(x,24.8,z),Vector3(.8,.21,1.16),WORKLIGHT)
		for x in [-93,-38]:
			for i in 42:
				var width := rng.randf_range(.24,1.28)
				var depth := rng.randf_range(1.,5.)
				var y := (5.0-depth)*rng.randf_range(.09,.43)
				box(Vector3(x+rng.randf_range(-4,4),y,z+side*depth),
					Vector3(width*1.36,width*.82,width),CONCRETE,rng.randf_range(-.8,.8))


func hall_trim(edge: int) -> void:
	var x := -64. + 18. * edge
	for i in 6:
		var z := -40 + 16 * i
		box(Vector3(x-edge*.2,11.85,z),Vector3(.7,.44,15.95),OXIDE)
		for k in 9:
			var window := Vector3(x-edge*.1,13.8,z-6.4+1.6*k)
			box(window,Vector3(.2,2.85,1.5),DARK)
			for h in [-.82,.82]:
				box(window + Vector3(-edge*.13,h,0),Vector3(.09,.06,1.59),IRON)
	for i in 7:
		var brace := Vector3(x-edge*.37,8,-48+16*i)
		box(brace,Vector3(.22,15.8,.72),OXIDE)
		for h in range(1,16,3):
			box(brace+Vector3(0,h-8,0),Vector3(.38,.23,.91),STEEL)


func display(x: float, z: float, side: int, ink: Color) -> void:
	var panel := MeshInstance3D.new()
	var screen := QuadMesh.new()
	screen.size = Vector2(26,12)
	var film := ShaderMaterial.new()
	film.shader = preload("res://arenas/clear_skies/display.gdshader")
	film.set_shader_parameter("poster", preload("res://arenas/clear_skies/market_display.png"))
	film.set_shader_parameter("ink", ink)
	screen.material = film
	panel.mesh = screen
	panel.rotation.y = side * PI / 2
	panel.position = Vector3(x,21,z)
	add_child(panel)
	box(panel.position - Vector3.RIGHT * side * .52, Vector3(.91,13,27), IRON)
	for depth in [-12,0,12]:
		box(Vector3(x-side*.51,16,z+depth), Vector3(.5,11,.4), STEEL)
	for y in [14.2,27.7]:
		box(Vector3(x,y,z),Vector3(.9,.2,27),OXIDE)


func elevated_transit() -> void:
	# A viaduct runs along the outside of the trench. The inner route stays clear.
	for side: int in [-1, 1]:
		var x := side * 119
		for z in range(-240, 241, 48):
			box(Vector3(x, 17, z), Vector3(4, 34, 5), CONCRETE)
			for edge: int in [-1, 1]:
				brace(Vector3(x, 23, z), Vector3(x + edge * 6, 34, z), 1.7, STEEL)
			box(Vector3(x, 34, z), Vector3(14, 2, 6), CONCRETE)
		box(Vector3(x, 36, 0), Vector3(13, 2, 492), IRON)
		for y in [35, 38, 40]:
			box(Vector3(x - 6 * side, y, 0), Vector3(1.4, .37, 492), STEEL)
		for z in range(-244, 245, 4):
			box(Vector3(x - 6 * side, 38, z), Vector3(.26, 4, .21), IRON)
			if z % 16 == 0:
				box(Vector3(x - 6.7 * side, 36, z), Vector3(.23, .42, 4), LIGHT)
		# A second, taller layer breaks up the gaps behind the near office towers.
		for i in range(-4, 5):
			var at := Vector3(i * 59 + 13, 0, side * 392)
			city_block(at, Vector2(39, 43), 130 + posmod(i * 51 + side * 23, 106), DARK, PINK)
		var front := side * (HALL + 1.0)
		truss(-64, ROOF + 5.3, front, 16)
		for edge: int in [-1, 1]:
			var pier := Vector3(-64 + edge * 21, 0, front)
			for offset in [-1, 1]:
				box(pier + Vector3(offset, 11, 0), Vector3(.36, 22, .58), STEEL)
			for i in range(1, 21, 3):
				brace(pier + Vector3(-1, i, 0), pier + Vector3(1, i + 3, 0), .21, IRON)
			box(pier + Vector3(0, 23, 0), Vector3(.32, 6, .32), IRON)
			box(pier + Vector3(0, 26, 0), Vector3(.46, .54, .46), WORKLIGHT)
