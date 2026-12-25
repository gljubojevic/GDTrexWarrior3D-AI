extends Control

const Arena = preload("res://arenas/arena_base.gd")
const District = preload("res://arenas/district.gd")
const FlightDisplay = preload("res://ui/flight_display.gd")
const Flight = preload("res://vehicles/flight.gd")
const Weather = preload("res://arenas/weather.gd")
const CYAN := Color("71faff")
const INK := Color("0d1624")
const PANEL := Color("081422dc")
var display := FlightDisplay.new()
var show_help := true
var show_reticle := true
var aim_point := Vector3.INF
@onready var district: Arena = $"../District"
@onready var weather: Weather = $"../Weather"
@onready var craft: Flight = $"../Craft"


func _ready() -> void:
	craft.camera.add_child(display)
	update_display()


func _process(_delta: float) -> void:
	update_display()
	queue_redraw()


func update_display() -> void:
	display.update_flight(craft, size)
	display.cabin.windshield.visible = display.cabin.visible and weather.exposed
	if display.speed > 1:
		show_help = false


func _draw() -> void:
	var center := size / 2
	if show_help:
		draw_rect(Rect2(28, 28, 270, 42), PANEL)
		draw_rect(Rect2(28, 28, 4, 42), CYAN)
		write(Vector2(46, 55), "V    /    " + Flight.View.keys()[craft.view].replace("_", " "), 16)
	if show_help and size.x >= 1240:
		draw_rect(Rect2(center.x-317, 28, 634, 42), PANEL)
		write(Vector2(center.x-302, 55), "WS Thrust   AD Strafe   QE Turn   Shift Jump   Space Brake   R Reset", 16)
	if show_reticle:
		draw_reticle()
	# Draw the north-up diagram in navigation cells.
	var origin := Vector2(size.x, 0) + Arena.MAP_CENTER
	var extent := Vector2(Arena.HALF)
	draw_rect(Rect2(origin - extent, extent * 2).grow(12), Color("03152177"))
	draw_rect(Rect2(origin - extent, extent * 2), Color("7a99af"), false, 2)
	if district.map_blocks.is_empty():
		draw_boulevard(origin)
	else:
		for footprint in district.map_blocks:
			draw_rect(Rect2(origin + footprint.position / district.cell_metres,
				footprint.size / district.cell_metres), Color("7393a4"))
	draw_set_transform(origin + Vector2(craft.position.x, craft.position.z) / district.cell_metres, -craft.rotation.y)
	draw_colored_polygon([Vector2(0,-8), Vector2(6,6), Vector2(0,3), Vector2(-6,6)], Color.WHITE)


func draw_boulevard(origin: Vector2) -> void:
	for lot: Rect2 in District.DEPOTS:
		draw_rect(Rect2(origin + lot.position, lot.size), Color("546576"))
	draw_rect(Rect2(origin - Vector2(16, 42), Vector2(32, 84)), Color("546576"))
	draw_rect(Rect2(origin + Vector2(-57, 13), Vector2(14, 22)), Color("ffaf46"))
	for z in [-39, 3]:
		draw_line(origin + Vector2(-60, z), origin + Vector2(-50, z), CYAN, 3)
		draw_line(origin + Vector2(-18, z), origin + Vector2(-16, z), CYAN, 3)
	for z in [-22, 26]:
		gate(origin + Vector2(38, z), Color("ff74be"))


func draw_reticle() -> void:
	var point := aim_point if aim_point.is_finite() else craft.to_global(Vector3(0, 0.65, -90))
	var aim := craft.camera.unproject_position(point)
	var amber := Color("ffbf52")
	draw_circle(aim, 3, amber)
	draw_arc(aim, 12, 0, TAU, 48, INK, 4, true)
	draw_arc(aim, 12, 0, TAU, 48, amber, 2, true)
	for axis in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(aim + axis * 10, aim + axis * 24, amber, 2)


func gate(at: Vector2, color: Color) -> void:
	for side in [-1, 1]:
		draw_line(at + Vector2(11 * side, 0), at + Vector2(22 * side, 0), color, 3)


func write(at: Vector2, value: String, height: int, color := Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, height, color)
