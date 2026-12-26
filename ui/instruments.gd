extends Control

const Radar = preload("res://ui/forward_radar.gd")
const Arena = preload("res://arenas/shared/arena_base.gd")
const FlightDisplay = preload("res://ui/flight_display.gd")
const Flight = preload("res://vehicles/flight.gd")
const Weather = preload("res://arenas/shared/weather.gd")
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
@onready var radar := Radar.new(craft, district)


func _ready() -> void:
	add_child(radar)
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


func draw_reticle() -> void:
	var point := aim_point if aim_point.is_finite() else craft.to_global(Vector3(0, 0.65, -90))
	var aim := craft.camera.unproject_position(point)
	var amber := Color("ffbf52")
	draw_circle(aim, 3, amber)
	draw_arc(aim, 12, 0, TAU, 48, INK, 4, true)
	draw_arc(aim, 12, 0, TAU, 48, amber, 2, true)
	for axis in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(aim + axis * 10, aim + axis * 24, amber, 2)


func write(at: Vector2, value: String, height: int, color := Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, height, color)
