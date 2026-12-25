extends Node3D

const Flight = preload("res://vehicles/flight.gd")
const MantaProjection = preload("res://ui/manta_projection.gd")
const CABIN := preload("res://vehicles/cockpit.glb")
const HUD := preload("res://ui/hologram.gdshader")
const LIGHT := Color("83f7ff")
const AMBER := Color("ffac51")
const LABEL := Color("85e8ff")
const DIM := Color("83f7ff88")
const GLASS := Color("03162425")
const DIAL_OFFSET := 540.0
const DIAL_SCALE := 0.5
const DISPLAY := Vector2i(1672, 488)
const CABIN_LAYER := 1 << 9

var miniature := MantaProjection.new()
var windshield := MeshInstance3D.new()
var projector := SubViewport.new()
var readouts := Node2D.new()
var speed := 0.0
var shield_tint := LIGHT
var shield_fraction := 1.0:
	set(value):
		shield_fraction = clampf(value, 0, 1)
		if shield_fraction <= 0.25:
			shield_tint = Color("ff4756").lerp(AMBER, shield_fraction * 4)
		elif shield_fraction <= 0.5:
			shield_tint = AMBER.lerp(Color("ffed72"), (shield_fraction - 0.25) * 4)
		else:
			shield_tint = Color("ffed72").lerp(LIGHT, (shield_fraction - 0.5) * 2)
		miniature.set_tint(shield_tint)
		readouts.queue_redraw()
var fraction := 0.0
var elevation := 0.0
var altitude := 0.0
var climb := 0.0
var heading := 0.0
var bank := 0.0
var surface := ""


func _ready() -> void:
	var cockpit := CABIN.instantiate()
	add_child(cockpit)
	var grain := NoiseTexture2D.new()
	var noise := FastNoiseLite.new()
	noise.frequency = 0.21
	grain.noise = noise
	grain.seamless = true
	for shell: MeshInstance3D in cockpit.find_children("*", "MeshInstance3D", true, false):
		shell.layers = CABIN_LAYER
		shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in shell.mesh.get_surface_count():
			var base := shell.mesh.surface_get_material(i) as StandardMaterial3D
			if base.emission_enabled:
				continue
			var skin := ShaderMaterial.new()
			skin.shader = preload("res://ui/coaming.gdshader")
			skin.set_shader_parameter("grain", grain)
			skin.set_shader_parameter("paint", base.albedo_color)
			skin.set_shader_parameter("metal", base.metallic)
			skin.set_shader_parameter("finish", base.roughness)
			skin.set_shader_parameter("weave", base.resource_name.begins_with("Carbon"))
			shell.set_surface_override_material(i, skin)
	for side in [-1, 1]:
		var light := OmniLight3D.new()
		light.position = Vector3(side * 0.28, -0.085, -0.47)
		light.light_cull_mask = CABIN_LAYER
		light.light_color = Color("ffe1bb") if side > 0 else Color("cceaff")
		light.omni_range = 0.83
		light.light_energy = 0.09
		add_child(light)
	miniature.name = "MantaProjection"
	add_child(miniature)
	miniature.set_tint(shield_tint)
	miniature.position = Vector3(0,-0.223,-0.44)
	windshield.visible = false
	windshield.name = "Windscreen"
	windshield.mesh = QuadMesh.new()
	windshield.mesh.size = Vector2(2.1, 1.2)
	windshield.position.z = -0.79
	windshield.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var drops := ShaderMaterial.new()
	drops.shader = preload("res://ui/windscreen.gdshader")
	drops.render_priority = -2
	windshield.material_override = drops
	add_child(windshield)
	projector.size = DISPLAY
	projector.disable_3d = true
	projector.transparent_bg = true
	projector.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(projector)
	readouts.draw.connect(draw_displays)
	projector.add_child(readouts)
	var pane := MeshInstance3D.new()
	pane.name = "Combiner"
	pane.mesh = curved_glass()
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var hologram := ShaderMaterial.new()
	hologram.shader = HUD
	hologram.set_shader_parameter("dial_offset", DIAL_OFFSET)
	hologram.set_shader_parameter("lens_radius", 192.0 * DIAL_SCALE)
	hologram.set_shader_parameter("readout", projector.get_texture())
	pane.material_override = hologram
	add_child(pane)


func curved_glass() -> ArrayMesh:
	# A curved combiner floats just above the projector. Its sides wrap
	# toward the pilot, while the central sight line stays unobstructed.
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Equal arc lengths receive equal texture widths. Perspective now
	# foreshortens the dials as the glass wraps around the pilot.
	const ROWS := 28
	const COLUMNS := 96
	for i in COLUMNS + 1:
		var u := float(i) / COLUMNS
		var theta := (u - 0.5) * 1.78
		for row in ROWS + 1:
			var v := float(row) / ROWS
			var phi := (v - 0.32) * 0.54
			var radius := 0.98 * cos(phi)
			var x := radius * sin(theta)
			var depth := radius * cos(theta) - 0.13 - v * 0.048
			mesh.set_uv(Vector2(u, v))
			mesh.add_vertex(Vector3(x, -0.98 * sin(phi), -depth))
			if i > 0 and row > 0:
				var base := (i - 1) * (ROWS + 1) + row - 1
				for corner in [0, 1, ROWS + 1, ROWS + 1, 1, ROWS + 2]:
					mesh.add_index(base + corner)
	mesh.generate_normals()
	return mesh.commit()


func update_flight(craft: Flight, viewport: Vector2) -> void:
	var motion := craft.get_real_velocity() if craft.is_physics_processing() else Vector3.ZERO
	speed = Vector2(motion.x, motion.z).length() * 3.6
	fraction = clampf(speed / maxf(1, craft.top_speed * 3.6), 0, 1)
	altitude = maxf(0, craft.position.y)
	elevation = maxf(0, altitude - craft.spawn.origin.y)
	climb = 0 if craft.is_on_floor() else motion.y
	surface = "AIR" if not craft.is_on_floor() else ("DECK" if elevation > 0.1 else "ROAD")
	heading = fposmod(-craft.rotation_degrees.y, 360)
	bank = -craft.camera.rotation_degrees.z
	# Small eye displacement gives near switches more parallax than the HUD.
	position = Vector3(-craft.turn_bank * 0.011, clampf(climb * 0.0002, -0.003, 0.003), 0)
	miniature.rotation_degrees = Vector3(2 + climb * 0.19, 0, -bank * 0.65)
	scale.x = viewport.aspect() / (16.0 / 9.0) if viewport.y > 0 else 1.0
	readouts.queue_redraw()


func text(x: float, y: float, value: String, height: int, tint := LIGHT) -> void:
	var at := Vector2(x-160,y)
	readouts.draw_string_outline(ThemeDB.fallback_font, at, value,
		HORIZONTAL_ALIGNMENT_CENTER, 320, height, 3, Color("02243199"))
	readouts.draw_string(ThemeDB.fallback_font, at, value,
		HORIZONTAL_ALIGNMENT_CENTER, 320, height, tint)


# Hand-drawn instrument numerals with the wide, rounded corners of study 11.
const DIGITS := {
	"0": [[0,0, 44,0, 44,55, 0,55, 0,0]],
	"1": [[1,8, 18,0, 18,55]],
	"2": [[0,0, 44,0, 44,24, 0,31, 0,55, 44,55]],
	"3": [[0,0, 44,0, 44,27, 11,27], [28,27, 44,27, 44,55, 0,55]],
	"4": [[34,55, 34,0, 30,0, 0,38, 46,38]],
	"5": [[44,0, 0,0, 0,25, 44,25, 44,55, 0,55]],
	"6": [[42,0, 0,0, 0,55, 44,55, 44,26, 0,26]],
	"7": [[0,0, 44,0, 14,55]],
	"8": [[14,27, 0,27, 0,0, 44,0, 44,27, 0,27, 0,55, 44,55, 44,27, 27,27]],
	"9": [[0,55, 44,55, 44,0, 0,0, 0,27, 44,27]]
}


func number(value: String) -> void:
	var x := 8.0
	for digit in value:
		x -= digit_width(digit) * 0.5
	for digit in value:
		if digit == ".":
			readouts.draw_rect(Rect2(x-3,23,11,9),LIGHT)
		else:
			for coords: Array in DIGITS[digit]:
				var path := PackedVector2Array()
				for i in range(0,coords.size(),2):
					path.append(Vector2(x+coords[i],coords[i+1]-28))
				var line := rounded(path)
				readouts.draw_polyline(line,Color("01344694"),13,true)
				readouts.draw_polyline(line,LIGHT,8.5,true)
		x += digit_width(digit)


func digit_width(digit: String) -> float:
	return 22.0 if digit == "." else (38.0 if digit == "1" else 61.0)


func rounded(path: PackedVector2Array) -> PackedVector2Array:
	var line := PackedVector2Array()
	var loop := path[0] == path[-1]
	if loop:
		path.remove_at(path.size()-1)
	for i in path.size():
		var p := path[i]
		if not loop and (i == 0 or i == path.size()-1):
			line.append(p)
			continue
		var prev := path[i-1]
		var next := path[(i+1)%path.size()]
		var a := p.move_toward(prev,minf(11,p.distance_to(prev)*0.46))
		var b := p.move_toward(next,minf(11,p.distance_to(next)*0.46))
		for j in 7:
			var t := j/6.0
			line.append(a.lerp(p,t).lerp(p.lerp(b,t),t))
	if loop:
		line.append(line[0])
	return line


func draw_displays() -> void:
	for side in [-1, 1]:
		var origin := Vector2(836 + DIAL_OFFSET * side, 232)
		readouts.draw_set_transform(origin, 0, Vector2(-side, 1) * DIAL_SCALE)
		for radius in [177, 151, 126, 101]:
			readouts.draw_circle(Vector2.ZERO, radius, GLASS)
		draw_dial(fraction if side < 0 else shield_fraction, LIGHT if side < 0 else shield_tint)
		# Keep units legible independently of the scaled tick marks.
		if side < 0:
			readouts.draw_set_transform(origin + Vector2(0, -18), 0, Vector2.ONE * DIAL_SCALE)
			number("%03d" % roundi(speed))
			readouts.draw_set_transform(origin)
			text(0, 15, "KM/H", 16, LABEL)
			readouts.draw_line(Vector2(-42, 22), Vector2(42, 22), DIM, 1)
			text(0, 43, "ALT  %.1f M" % altitude, 18)
			if surface == "AIR":
				text(0, 63, "%+.1f M/S" % climb, 15, AMBER)
		else:
			readouts.draw_set_transform(origin)
			text(0, -26, "SHIELD", 17, shield_tint)
			text(0, 17, "%d%%" % roundi(100 * shield_fraction), 36,
				shield_tint)
			for i in 4:
				var segment := Rect2(-39 + i * 20, 31, 17, 7)
				readouts.draw_rect(segment, Color("184152"))
				segment.size.x *= clampf(4 * shield_fraction - i, 0, 1)
				if segment.size.x > 0:
					readouts.draw_rect(segment, shield_tint)
	readouts.draw_set_transform(Vector2(836,359))
	draw_compass()


func arc(radius: float, start: float, end: float, tint: Color, width := 1.0) -> void:
	readouts.draw_arc(Vector2.ZERO,radius,deg_to_rad(start),deg_to_rad(end),
		maxi(4,ceili(absf(start-end)/3.0)),tint,width,true)


func draw_dial(value: float, tint: Color) -> void:
	var faint := Color(tint, 0.53)
	# Both scales open toward the sight line. A moving sector shows the reading.
	arc(200,148,212,faint)
	arc(192,183,321,tint,1.6)
	arc(181,129,240,tint,1.3)
	arc(175,63,184,faint)
	arc(167,125,264,tint)
	arc(148,130,270,tint,1.5)
	arc(149,270,331,faint)
	arc(144,9,112,tint)
	arc(134,93,119,tint,4)
	arc(181,122,136,AMBER,3)
	arc(160,77,111,Color(tint, 0.33),12)
	arc(159,132,132+value*131,Color(tint, 0.52),14)
	arc(158,132+value*131,134+value*131,tint,20)
	for i in 61:
		var ray := Vector2.RIGHT.rotated(deg_to_rad(100+i*3.84))
		var major := i % 5 == 0
		readouts.draw_line(ray*(137 if major else 144),ray*148,tint if major else faint,1,true)
		if i >= 8 and i <= 42:
			readouts.draw_line(ray*153,ray*(171 if major else 165),faint,1,true)
	for angle in [149,181,266]:
		var ray := Vector2.RIGHT.rotated(deg_to_rad(angle))
		readouts.draw_line(ray*185,ray*221,tint,2,true)


func draw_compass() -> void:
	var labels := ["N","NE","E","SE","S","SW","W","NW"]
	for i in 23:
		var angle := floori(heading/10)*10 + (i-11)*10
		var x := (angle-heading) * 2.13
		var y := 21.0 + x*x*.00023
		readouts.draw_line(Vector2(x,y-6),Vector2(x,y+5),LABEL,1,true)
	for i in 5:
		var sector := roundi(heading/45) + i - 2
		var x := (sector*45-heading) * 2.13
		text(x,42+x*x*.00023,labels[posmod(sector,8)],16,AMBER if i == 2 else LIGHT)
	var tape := PackedVector2Array()
	for x in range(-256,257,8):
		tape.append(Vector2(x,21+x*x*.00023))
	readouts.draw_polyline(tape,DIM,1,true)
	for side in [-1,1]:
		var line := PackedVector2Array()
		for x in range(12,245,8):
			line.append(Vector2(side*x,x*x*.00021))
		readouts.draw_polyline(line,AMBER,1.6,true)
	readouts.draw_polyline([Vector2(0,-11),Vector2(9,7),Vector2(-9,7),Vector2(0,-11)],AMBER,4,true)
