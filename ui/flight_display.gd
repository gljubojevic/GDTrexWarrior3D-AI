extends Node3D

const Flight = preload("res://vehicles/flight.gd")
const MantaProjection = preload("res://ui/manta_projection.gd")
const Cockpit = preload("res://ui/cockpit.gd")
const HUD := preload("res://ui/hologram.gdshader")
const LIGHT := Color("83f7ff")
const AMBER := Color("ffac51")
const LABEL := Color("85e8ff")
const DIM := Color("83f7ff88")
const GLASS := Color("03162425")
const DIAL_SCALE := 0.5
const LENS_RADIUS := 192.0 * DIAL_SCALE
const GLASS_SIZE := Vector2i(1672, 488)
const FLAT_SIZE := Vector2i(1920, 488)
# At 1080p the curved lens projects to 297 × 246 px, equivalent to a 270 px circle.
const FLAT_ZOOM := 1.5 * 270.0 / (2.0 * LENS_RADIUS)
const FLAT_DEPTH := 0.16
const MINIATURE_POSITION := Vector3(0, -0.223, -0.44)

var miniature := MantaProjection.new()
var cabin := Cockpit.new()
var pane := MeshInstance3D.new()
var flat := QuadMesh.new()
var curved: ArrayMesh
var hologram := ShaderMaterial.new()
var view := -1
var dial_offset := 0.0
var compass := Vector2.ZERO
var zoom := 1.0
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
	add_child(cabin)
	curved = cabin.curved_glass()
	miniature.name = "MantaProjection"
	add_child(miniature)
	miniature.set_tint(shield_tint)
	projector.disable_3d = true
	projector.transparent_bg = true
	projector.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(projector)
	readouts.draw.connect(draw_displays)
	projector.add_child(readouts)
	pane.name = "Combiner"
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hologram.shader = HUD
	hologram.set_shader_parameter("readout", projector.get_texture())
	pane.material_override = hologram
	add_child(pane)


func select_view(mode: Flight.View, width: int) -> void:
	view = mode
	var seated := view == Flight.View.COCKPIT
	cabin.visible = seated
	miniature.visible = view != Flight.View.CHASE
	miniature.scale = Vector3.ONE
	pane.mesh = curved if seated else flat
	pane.position = Vector3.ZERO
	projector.size = GLASS_SIZE if seated else Vector2i(width, FLAT_SIZE.y)
	dial_offset = 540.0 if seated else width * 0.5 - 272.0
	compass = Vector2(projector.size.x * 0.5, 359)
	if not seated:
		compass.y = 120 if view == Flight.View.FIRST_PERSON else 396
	hologram.set_shader_parameter("flat_display", not seated)
	hologram.set_shader_parameter("compass", compass)
	zoom = 1.0 if seated else FLAT_ZOOM
	hologram.set_shader_parameter("dial_offset", dial_offset)
	hologram.set_shader_parameter("lens_radius", LENS_RADIUS * zoom)
	hologram.set_shader_parameter("display_size", Vector2(projector.size))


func place_flat_display(camera: Camera3D, viewport: Vector2) -> void:
	# Keep the panel circular and anchored to the bottom as the chase FOV widens.
	var frustum := 2.0 * tan(deg_to_rad(camera.fov) * 0.5)
	var height := FLAT_DEPTH * frustum
	var canvas_height := maxf(viewport.y, 1080.0)
	var units_per_pixel := height / canvas_height
	var panel_size := Vector2(projector.size) * units_per_pixel
	if not flat.size.is_equal_approx(panel_size):
		flat.size = panel_size
	pane.position = Vector3(0, (panel_size.y - height) * 0.5, -FLAT_DEPTH)
	if miniature.visible:
		# Keep the hologram below the compass on taller windows.
		var relative_y := 0.5 - 176.0 / canvas_height
		miniature.position = Vector3(0, relative_y * frustum, 1) * MINIATURE_POSITION.z
		miniature.scale = Vector3.ONE * (1.4 * 1080.0 / canvas_height)


func update_flight(craft: Flight, viewport: Vector2) -> void:
	var motion := craft.get_real_velocity() if craft.is_physics_processing() else Vector3.ZERO
	speed = Vector2(motion.x, motion.z).length() * 3.6
	fraction = clampf(speed / maxf(1, craft.top_speed * 3.6), 0, 1)
	altitude = maxf(0, craft.position.y)
	elevation = maxf(0, altitude - craft.spawn.origin.y)
	climb = 0 if craft.is_on_floor() else motion.y
	# Only the raised landing deck sits 2.5 m above the street datum.
	var on_deck := absf(elevation - 2.5) < 0.05
	surface = "AIR" if not craft.is_on_floor() else ("DECK" if on_deck else "ROAD")
	heading = fposmod(-craft.rotation_degrees.y, 360)
	bank = -craft.camera.rotation_degrees.z
	var width := maxi(FLAT_SIZE.x, roundi(viewport.x))
	if craft.view != view or (not cabin.visible and width != projector.size.x):
		select_view(craft.view, width)
	if cabin.visible:
		# Small eye displacement gives near switches more parallax than the HUD.
		position = Vector3(-craft.turn_bank * 0.011, clampf(climb * 0.0002, -0.003, 0.003), 0)
		scale.x = viewport.aspect() / (16.0 / 9.0) if viewport.y > 0 else 1.0
		miniature.position = MINIATURE_POSITION
	else:
		position = Vector3.ZERO
		scale = Vector3.ONE
		place_flat_display(craft.camera, viewport)
	miniature.rotation_degrees = Vector3(2 + climb * 0.19, 0, -bank * 0.65)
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
		var origin := Vector2(projector.size.x * 0.5 + dial_offset * side, 232)
		readouts.draw_set_transform(origin, 0, Vector2(-side, 1) * DIAL_SCALE * zoom)
		for radius in [177, 151, 126, 101]:
			readouts.draw_circle(Vector2.ZERO, radius, GLASS)
		draw_dial(fraction if side < 0 else shield_fraction, LIGHT if side < 0 else shield_tint)
		# Keep units legible independently of the scaled tick marks.
		if side < 0:
			readouts.draw_set_transform(origin + Vector2(0, -18 * zoom), 0, Vector2.ONE * DIAL_SCALE * zoom)
			number("%03d" % roundi(speed))
			readouts.draw_set_transform(origin, 0, Vector2.ONE * zoom)
			text(0, 15, "KM/H", 16, LABEL)
			readouts.draw_line(Vector2(-42, 22), Vector2(42, 22), DIM, 1)
			text(0, 43, "ALT  %.1f M" % altitude, 18)
			if surface == "AIR":
				text(0, 63, "%+.1f M/S" % climb, 15, AMBER)
			elif not cabin.visible and surface == "DECK":
				text(0, 63, "DECK", 15, AMBER)
		else:
			readouts.draw_set_transform(origin, 0, Vector2.ONE * zoom)
			text(0, -16, "SHIELD", 17, shield_tint)
			text(0, 27, "%d%%" % roundi(100 * shield_fraction), 36, shield_tint)
	readouts.draw_set_transform(compass, 0, Vector2.ONE * (1.0 if cabin.visible else 1.2))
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
