extends Control

const Instruments = preload("res://ui/instruments.gd")
const Duel = preload("res://combat/duel.gd")
const CYAN := Color("71faff")
const RED := Color("ff5269")
const AMBER := Color("ffb64b")
const INK := Color("081422ee")
const SHIELD_SIZE := Vector2(176, 32)
const SHIELD_BAR := Vector2(120, 10)
const HIT_SECONDS := 0.3
@onready var instruments: Instruments = $"../Instruments"
@onready var duel: Duel = get_parent()
@onready var drone_shape: SphereShape3D = $"../Sentinel/HitShape".shape
var hull_glow := ShaderMaterial.new()
var hull_parts: Array[MeshInstance3D] = []
var drone_parts: Array[MeshInstance3D] = []
var drone_fade := 0.0
var shields: int
var armor: int
var clear_view := false
var flash := 0.0
var hit_marker := 0.0
var outcome := ""
var charge_time := 0.0
var gained := 0


func _ready() -> void:
	instruments.radar.draw_contacts.connect(draw_contacts)
	hull_glow.shader = preload("res://ui/hull_hit.gdshader")
	for part: MeshInstance3D in $"../Craft/Hull/Manta".find_children("*", "MeshInstance3D", true, false):
		hull_parts.append(part)
	for part: MeshInstance3D in $"../Sentinel".find_children("*", "MeshInstance3D", true, false):
		drone_parts.append(part)
	duel.shields_changed.connect(update_shields)
	duel.impact.connect(on_impact)
	duel.round_finished.connect(finish)
	duel.round_started.connect(reset)
	duel.recharged.connect(on_recharge)


func update_shields(player: int, enemy: int) -> void:
	shields = player
	armor = enemy
	instruments.display.shield_fraction = clampf(float(player) / maxi(1, duel.player_shield), 0, 1)
	hull_glow.set_shader_parameter("tint", instruments.display.shield_tint)


func on_impact(player_hit: bool) -> void:
	if player_hit:
		flash = HIT_SECONDS
		for part in hull_parts:
			part.material_overlay = hull_glow
		instruments.display.miniature.flash_hit()
	else:
		hit_marker = 0.14


func on_recharge(amount: int) -> void:
	charge_time = 1.25
	gained = amount


func clear_hull_glow() -> void:
	for part in hull_parts:
		part.material_overlay = null


func reset() -> void:
	clear_view = false
	set_drone_fade(0.0)
	clear_hull_glow()
	charge_time = 0
	outcome = ""
	flash = 0
	instruments.display.miniature.clear_hit()
	hit_marker = 0
	instruments.show_help = true
	instruments.show_reticle = true


func finish(won: bool) -> void:
	instruments.show_help = false
	instruments.show_reticle = false
	outcome = "SENTINEL DOWN" if won else "SHIELD LOST"


func chase_occlusion() -> float:
	var pilot := duel.craft
	if pilot.view != Duel.Flight.View.CHASE or not pilot.camera.current or duel.targeted:
		return 0.0
	# Use the actual boom after wall clearance. Keep approaching targets solid.
	var offset := pilot.to_local(duel.drone.global_position)
	if offset.z <= 0.0:
		return 0.0
	var nearest := Geometry3D.get_closest_point_to_segment(offset, Vector3.ZERO, pilot.camera.position)
	var radius := drone_shape.radius
	var overlap := 1.0 - smoothstep(radius, radius + 1.0, offset.distance_to(nearest))
	return overlap * smoothstep(0.0, 1.6, offset.z)


func set_drone_fade(amount: float) -> void:
	if drone_fade == amount:
		return
	drone_fade = amount
	for part in drone_parts:
		part.transparency = amount


func _physics_process(_delta: float) -> void:
	# The chase camera can be on the other side of cover from the guns.
	var camera := duel.craft.camera
	clear_view = false
	if armor <= 0 or not camera.current or not camera.is_position_in_frustum(duel.drone.global_position):
		return
	var ray := PhysicsRayQueryParameters3D.create(camera.global_position, duel.drone.global_position, 1)
	clear_view = camera.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _process(delta: float) -> void:
	set_drone_fade(chase_occlusion())
	charge_time = maxf(0, charge_time - delta)
	if flash > 0.0:
		flash = maxf(0, flash - delta)
		hull_glow.set_shader_parameter("phase", 1.0 - flash / HIT_SECONDS)
		if flash == 0.0:
			clear_hull_glow()
	hit_marker = maxf(0, hit_marker - delta)
	queue_redraw()


func _draw() -> void:
	var center := size / 2
	if flash > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.04, 0.1, flash * 2), false, 24)
	if not outcome.is_empty():
		var tint := CYAN if shields > 0 else RED
		var panel := Rect2(center.x - 206, size.y * 0.09, 412, 108)
		draw_rect(panel, INK)
		draw_rect(Rect2(panel.position, Vector2(panel.size.x, 3)), tint)
		message(outcome, panel.position.y + 49, tint, 32)
		message("R   /   RESTART", panel.position.y + 84, Color.WHITE, 18)
		return
	if duel.state == Duel.State.READY:
		draw_rect(Rect2(center.x - 242, 80, 484, 42), INK)
		message("MOVE TO ENGAGE     /     F OR LEFT CLICK TO FIRE", 107, CYAN, 16)
	draw_tactics(center)
	var enemy := duel.drone.global_position
	var camera := duel.craft.camera
	var show_marker := clear_view and duel.drone.is_visible_in_tree() and armor > 0
	if show_marker and drone_fade < 0.5 and not camera.is_position_behind(enemy):
		var point := camera.unproject_position(enemy)
		var edge := camera.unproject_position(enemy + camera.global_basis.x * drone_shape.radius)
		var radius := clampf(point.distance_to(edge) + 6.0, 18, size.y * 0.4)
		# Keep the close-range indicator above the cockpit console.
		if duel.craft.view == Duel.Flight.View.COCKPIT:
			var clearance := size.y * 0.78 - point.y
			radius = minf(radius, maxf(18, clearance - size.y * 0.06))
		# A shrinking ring warns the pilot before each hostile shot.
		var warning := radius
		if duel.drone.cooldown < 0.5:
			warning += duel.drone.cooldown * size.y * 0.12
			draw_arc(point, warning, 0, TAU, 96, INK, 9, true)
			draw_arc(point, warning, 0, TAU, 96, RED, 5, true)
		draw_drone_shield(shield_rect(point, warning))
		for i in 4:
			var start := i * PI / 2 + 0.5
			draw_arc(point, radius, start, start + 0.57, 8, INK, 7, true)
			draw_arc(point, radius, start, start + 0.57, 8, CYAN if duel.targeted else RED, 3, true)
	if hit_marker > 0:
		var aim := camera.unproject_position(duel.aim_point)
		for i in 4:
			var axis := Vector2.ONE.rotated(i * PI / 2)
			draw_line(aim + axis * 5, aim + axis * 11, Color.WHITE, 3)


func shield_rect(point: Vector2, outer_radius: float) -> Rect2:
	if not Rect2(Vector2.ZERO, size).has_point(point):
		return Rect2()
	var left := clampf(point.x - SHIELD_SIZE.x / 2, 4, size.x - SHIELD_SIZE.x - 4)
	var top := point.y - outer_radius - 10 - SHIELD_SIZE.y
	if top < 4:
		return Rect2()
	return Rect2(Vector2(left, top).round(), SHIELD_SIZE)


func draw_drone_shield(bounds: Rect2) -> void:
	if not bounds.has_area():
		return
	var fraction := clampf(float(armor) / maxi(1, duel.drone_shield), 0, 1)
	var bar := Rect2(bounds.position + Vector2(0, (bounds.size.y - SHIELD_BAR.y) / 2), SHIELD_BAR)
	draw_rect(bar, Color("d3e6ff55"))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * fraction, bar.size.y)), RED)
	draw_rect(bar.grow(1), Color("ffe6eb"), false, 1)
	var label := bounds.position + Vector2(SHIELD_BAR.x + 8, 25)
	var points := str(armor)
	draw_string_outline(ThemeDB.fallback_font, label, points, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 5, INK)
	draw_string(ThemeDB.fallback_font, label, points, HORIZONTAL_ALIGNMENT_LEFT, -1, 24)


func message(value: String, y: float, tint: Color, height: int) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(0, y), value, HORIZONTAL_ALIGNMENT_CENTER, size.x, height, tint)


func draw_contacts(canvas: Control) -> void:
	if not outcome.is_empty():
		return
	var radar := instruments.radar
	var pad := duel.pad
	var pad_point := radar.project(pad.position)
	if radar.covers(pad_point):
		var tint := CYAN if pad.remaining <= 0 else Color("94a1b3")
		canvas.draw_circle(pad_point, maxf(6.0, pad.radius * radar.PX_PER_M), INK)
		for axis in [Vector2.RIGHT, Vector2.UP]:
			canvas.draw_line(pad_point - axis * 5, pad_point + axis * 5, tint, 2)
	var cell := duel.cell
	if cell.phase != Duel.Cell.Phase.SPENT:
		var point := radar.project(cell.position)
		canvas.draw_arc(point, cell.blast_radius * radar.PX_PER_M, 0, TAU, 48, AMBER, 2, true)
		if radar.covers(point):
			canvas.draw_rect(Rect2(point - Vector2(3, 3), Vector2(6, 6)), AMBER)
	var marker := radar.project(duel.drone.position)
	if radar.covers(marker):
		canvas.draw_circle(marker, 6, RED)
		canvas.draw_circle(marker, 2, INK)


func draw_tactics(center: Vector2) -> void:
	var pad := duel.pad
	var cell := duel.cell
	if pad.remaining > 0 or charge_time > 0:
		var status := "PAD   %02ds" % ceili(pad.remaining)
		if charge_time > 0:
			status = "+%d SHIELD  %02ds" % [gained, ceili(pad.remaining)]
		draw_rect(Rect2(28, 170, 164, 34), INK)
		draw_string(ThemeDB.fallback_font, Vector2(40, 193), status, 0, -1, 16, CYAN)
	if cell.phase == Duel.Cell.Phase.SPENT:
		return
	if cell.phase == Duel.Cell.Phase.ARMED:
		var warning := "BLAST   %.1f s" % cell.remaining
		if duel.in_blast:
			warning = "EVADE   /   " + warning
		draw_rect(Rect2(center.x - 156, 96, 312, 44), INK)
		message(warning, 125, AMBER, 20)
	elif duel.cell_targeted:
		var aim := duel.craft.camera.unproject_position(duel.aim_point)
		draw_arc(aim, 15, 0, TAU, 32, AMBER, 3, true)
