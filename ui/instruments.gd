extends Control

const District = preload("res://arenas/district.gd")
const Cockpit = preload("res://ui/cockpit.gd")
const Flight = preload("res://vehicles/flight.gd")
const CYAN := Color("71faff")
const INK := Color("0d1624")
const PANEL := Color("081422dc")
var cabin := Cockpit.new()
var show_help := true
var show_reticle := true
var aim_point := Vector3.INF
const Weather = preload("res://arenas/weather.gd")
@onready var weather: Weather = $"../Weather"
@onready var craft: Flight = $"../Craft"


func _ready() -> void:
	cabin.visible = false
	craft.camera.add_child(cabin)


func _process(_delta: float) -> void:
	cabin.visible = craft.view == Flight.View.COCKPIT
	cabin.windshield.visible = cabin.visible and weather.exposed
	if cabin.visible:
		cabin.update_flight(craft, size)
	queue_redraw()


func _draw() -> void:
	var center := size / 2
	var travel := craft.get_real_velocity() if craft.is_physics_processing() else Vector3.ZERO
	var speed := roundi(Vector2(travel.x, travel.z).length() * 3.6)
	if craft.view != Flight.View.COCKPIT:
		draw_rect(Rect2(28, size.y-87, 164, 56), PANEL)
		write(Vector2(42, size.y-48), "%03d" % speed, 32)
		write(Vector2(118, size.y-50), "KM/H", 16, CYAN)
		var elevation := maxf(0, craft.position.y - craft.spawn.origin.y)
		var state := "AIR" if not craft.is_on_floor() else ("DECK" if elevation > 0.1 else "ROAD")
		draw_rect(Rect2(28, 73, 164, 34), PANEL)
		write(Vector2(42, 96), "%s    %.1f m" % [state, elevation], 16, CYAN)
	var seated := craft.view == Flight.View.COCKPIT
	if not seated or show_help:
		draw_rect(Rect2(28, 28, 270, 42), PANEL)
		draw_rect(Rect2(28, 28, 4, 42), CYAN)
		write(Vector2(46, 55), "V    /    " + Flight.View.keys()[craft.view].replace("_", " "), 16)
	if speed > 1:
		show_help = false
	if show_help and size.x >= 1240:
		draw_rect(Rect2(center.x-317, 28, 634, 42), PANEL)
		write(Vector2(center.x-302, 55), "WS Thrust   AD Strafe   QE Turn   Shift Jump   Space Brake   R Reset", 16)
	if show_reticle:
		draw_reticle(seated)
	# North-up diagram in world metres.
	var origin := Vector2(size.x, 0) + District.MAP_CENTER
	var extent := Vector2(District.HALF)
	draw_rect(Rect2(origin - extent, extent * 2).grow(12), Color("03152177") if seated else PANEL)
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


func draw_reticle(seated: bool) -> void:
	var point := aim_point if aim_point.is_finite() else craft.to_global(Vector3(0, 0.65, -90))
	var aim := craft.camera.unproject_position(point)
	if seated:
		var amber := Color("ffbf52")
		draw_circle(aim, 3, amber)
		draw_arc(aim, 12, 0, TAU, 48, INK, 4, true)
		draw_arc(aim, 12, 0, TAU, 48, amber, 2, true)
		for axis in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			draw_line(aim + axis * 10, aim + axis * 24, amber, 2)
	else:
		draw_circle(aim, 5, INK)
		draw_circle(aim, 3, CYAN)
		for side in [-1, 1]:
			var start := aim + Vector2(9 * side, 0)
			var end := aim + Vector2(24 * side, 0)
			draw_line(start, end, INK, 7)
			draw_line(start, end, CYAN, 3)


func gate(at: Vector2, color: Color) -> void:
	for side in [-1, 1]:
		draw_line(at + Vector2(11 * side, 0), at + Vector2(22 * side, 0), color, 3)


func write(at: Vector2, value: String, height: int, color := Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, height, color)
