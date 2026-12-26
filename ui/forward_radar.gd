extends Control

signal draw_contacts(canvas: Control)

const Flight = preload("res://vehicles/flight.gd")
const Arena = preload("res://arenas/shared/arena_base.gd")
const RANGE_M := 100.0
const HALF_ANGLE := PI / 3.0
const RADIUS := 216.0
const PX_PER_M := RADIUS / RANGE_M
const CYAN := Color("71faff")
const INK := Color("031521")
var pilot: Flight
var arena: Arena
var sector := PackedVector2Array([Vector2.ZERO])
var contents := Control.new()


func _init(craft: Flight, district: Arena) -> void:
	pilot = craft
	arena = district
	for i in 65:
		sector.append(Vector2.UP.rotated(lerpf(-HALF_ANGLE, HALF_ANGLE, i / 64.0)) * RADIUS)
	# Clip whole footprints and partial blast rings, including those crossing the rim.
	var mask := Control.new()
	mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	mask.draw.connect(func() -> void: mask.draw_colored_polygon(sector, Color(1, 1, 1, 0.66)))
	add_child(mask)
	mask.add_child(contents)
	contents.draw.connect(draw_scope)
	var frame := Control.new()
	add_child(frame)
	frame.draw.connect(draw_frame.bind(frame))


func _process(_delta: float) -> void:
	var right_margin := roundf(RADIUS * sin(HALF_ANGLE)) + 32
	position = Vector2(get_parent_control().size.x - right_margin, RADIUS + 38)
	contents.queue_redraw()


func project(world: Vector3) -> Vector2:
	var offset := world - pilot.position
	return Vector2(offset.x, offset.z).rotated(pilot.rotation.y) * PX_PER_M


func covers(point: Vector2) -> bool:
	var distance := point.length()
	return distance > 0 and distance <= RADIUS and -point.y >= distance * cos(HALF_ANGLE)


func draw_scope() -> void:
	contents.draw_colored_polygon(sector, INK)
	contents.draw_set_transform(project(Vector3.ZERO), pilot.rotation.y, Vector2.ONE * arena.cell_metres * PX_PER_M)
	arena.draw_map(contents, Vector2.ZERO)
	contents.draw_set_transform(Vector2.ZERO)
	contents.draw_arc(Vector2.ZERO, RADIUS / 2, -PI/2 - HALF_ANGLE, -PI/2 + HALF_ANGLE, 48, Color("71faff77"), 1.5, true)
	contents.draw_dashed_line(Vector2.ZERO, Vector2.UP * RADIUS, Color("71faff66"), 1, 6)
	draw_contacts.emit(contents)


func draw_frame(frame: Control) -> void:
	frame.draw_polyline(sector, CYAN, 1.5, true)
	frame.draw_line(sector[-1], Vector2.ZERO, CYAN, 1.5, true)
	for i in range(-3, 4):
		var ray := Vector2.UP.rotated(i * HALF_ANGLE / 4)
		frame.draw_line(ray * RADIUS, ray * (RADIUS - 6), CYAN, 2, true)
	frame.draw_colored_polygon([Vector2(0,-11), Vector2(8,7), Vector2(0,4), Vector2(-8,7)], Color.WHITE)
	frame.draw_string(ThemeDB.fallback_font, Vector2(-50, -RADIUS - 7), "%d M" % RANGE_M, HORIZONTAL_ALIGNMENT_CENTER, 100, 15, CYAN)
