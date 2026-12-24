extends Control

const District = preload("res://arenas/district.gd")
const Flight = preload("res://vehicles/flight.gd")
const CYAN := Color("71faff")
const INK := Color("0d1624")
const PANEL := Color("081422dc")
var show_help := true
var aim_point := Vector3.INF
@onready var craft: Flight = $"../Craft"


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var center := size / 2
	var travel := craft.get_real_velocity() if craft.is_physics_processing() else Vector3.ZERO
	var speed := roundi(Vector2(travel.x, travel.z).length() * 3.6)
	if craft.view == Flight.View.COCKPIT:
		cockpit(center, speed)
	else:
		draw_rect(Rect2(28, size.y-87, 164, 56), PANEL)
		write(Vector2(42, size.y-48), "%03d" % speed, 32)
		write(Vector2(118, size.y-50), "KM/H", 16, CYAN)
	var elevation := maxf(0, craft.position.y - craft.spawn.origin.y)
	var state := "AIR" if not craft.is_on_floor() else ("DECK" if elevation > 0.1 else "ROAD")
	draw_rect(Rect2(28, 73, 164, 34), PANEL)
	write(Vector2(42, 96), "%s    %.1f m" % [state, elevation], 16, CYAN)
	draw_rect(Rect2(28, 28, 270, 42), PANEL)
	draw_rect(Rect2(28, 28, 4, 42), CYAN)
	write(Vector2(46, 55), "V    /    " + Flight.View.keys()[craft.view].replace("_", " "), 16)
	if speed > 1:
		show_help = false
	if show_help and size.x >= 1240:
		draw_rect(Rect2(center.x-317, 28, 634, 42), PANEL)
		write(Vector2(center.x-302, 55), "WS Thrust   AD Strafe   QE Turn   Shift Jump   Space Brake   R Reset", 16)
	var point := aim_point if aim_point.is_finite() else craft.to_global(Vector3(0, 0.65, -90))
	var aim := craft.camera.unproject_position(point)
	draw_circle(aim, 2.5, CYAN)
	for side in [-1, 1]:
		draw_line(aim + Vector2(9 * side, 0), aim + Vector2(24 * side, 0), CYAN, 2)
	# North-up diagram in world metres.
	var origin := Vector2(size.x, 0) + District.MAP_CENTER
	var extent := Vector2(District.HALF)
	draw_rect(Rect2(origin - extent, extent * 2).grow(12), PANEL)
	draw_rect(Rect2(origin - extent, extent * 2), Color("7a99af"), false, 2)
	for lot: Rect2 in District.DEPOTS:
		draw_rect(Rect2(origin + lot.position, lot.size), Color("546576"))
	draw_rect(Rect2(origin - Vector2(16, 42), Vector2(32, 84)), Color("546576"))
	draw_rect(Rect2(origin + Vector2(-57, 13), Vector2(14, 22)), Color("ffaf46"))
	for z in [-39, 3]:
		gate(origin + Vector2(-38, z), CYAN)
	for z in [-22, 26]:
		gate(origin + Vector2(38, z), Color("ff74be"))
	draw_set_transform(origin + Vector2(craft.position.x, craft.position.z), -craft.rotation.y)
	draw_colored_polygon([Vector2(0,-8), Vector2(6,6), Vector2(0,3), Vector2(-6,6)], Color.WHITE)


func gate(at: Vector2, color: Color) -> void:
	for side in [-1, 1]:
		draw_line(at + Vector2(11 * side, 0), at + Vector2(22 * side, 0), color, 3)


func cockpit(center: Vector2, speed: int) -> void:
	for side in [-1, 1]:
		var rail := PackedVector2Array([center + Vector2(side * 0.57 * size.x, 0.38 * size.y),
			center + Vector2(side * 0.36 * size.x, -0.32 * size.y),
			center + Vector2(side * 0.2 * size.x, -0.52 * size.y)])
		draw_polyline(rail, INK, 43, true)
		draw_polyline(rail, Color("475568"), 12, true)
	var y := size.y
	var lip := PackedVector2Array([Vector2(0,y*0.73),Vector2(center.x-250,y-82),
		Vector2(center.x-166,y-138),Vector2(center.x+166,y-138),
		Vector2(center.x+250,y-82),Vector2(size.x,y*0.73)])
	var panel := lip.duplicate()
	panel.append_array([size,Vector2(0,y)])
	draw_colored_polygon(panel, INK)
	draw_polyline(lip, Color("657583"), 7, true)
	write(Vector2(center.x-91,y-66), "%03d" % speed, 48, CYAN)
	write(Vector2(center.x+30,y-67), "KM/H", 18)
	for i in 28:
		var color := CYAN if i < speed / (craft.top_speed * 3.6) * 28 else Color("344050")
		draw_rect(Rect2(center.x-140+i*10,y-45,7,10), color)


func write(at: Vector2, value: String, height: int, color := Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, height, color)
