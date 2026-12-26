extends RefCounted

const Sentinel = preload("res://combat/sentinel.gd")
const Flight = preload("res://vehicles/flight.gd")

var enemy: Sentinel
var parts: Array[MeshInstance3D] = []
var fade := 0.0
var clear_view := false
var point: Vector2
var radius: float
var warning: float
var bounds := Rect2()


func _init(drone: Sentinel) -> void:
	enemy = drone
	for part: MeshInstance3D in enemy.find_children("*", "MeshInstance3D", true, false):
		parts.append(part)


func is_visible() -> bool:
	return clear_view and fade < 0.5 and enemy.is_visible_in_tree() and enemy.shield > 0


func check_cover(camera: Camera3D) -> void:
	clear_view = false
	if enemy.shield <= 0 or not camera.current or not camera.is_position_in_frustum(enemy.global_position):
		return
	var ray := PhysicsRayQueryParameters3D.create(camera.global_position, enemy.global_position, 1)
	clear_view = camera.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func chase_occlusion(pilot: Flight) -> float:
	if pilot.view != Flight.View.CHASE or not pilot.camera.current:
		return 0.0
	var offset := pilot.to_local(enemy.global_position)
	if offset.z <= 0.0:
		return 0.0
	var nearest := Geometry3D.get_closest_point_to_segment(offset, Vector3.ZERO, pilot.camera.position)
	var hull_radius: float = enemy.hit_shape.shape.radius
	var overlap := 1.0 - smoothstep(hull_radius, hull_radius + 1.0, offset.distance_to(nearest))
	return overlap * smoothstep(0.0, 1.6, offset.z)


func set_fade(amount: float) -> void:
	if fade == amount:
		return
	fade = amount
	for part in parts:
		part.transparency = amount


func project(pilot: Flight, height: float) -> void:
	var camera := pilot.camera
	var center := enemy.global_position
	point = camera.unproject_position(center)
	var edge := camera.unproject_position(center + camera.global_basis.x * enemy.hit_shape.shape.radius)
	radius = clampf(point.distance_to(edge) + 6.0, 18, height * 0.4)
	if pilot.view == Flight.View.COCKPIT:
		var clearance := height * 0.78 - point.y
		radius = minf(radius, maxf(18, clearance - height * 0.06))
	warning = radius
	if enemy.cooldown < 0.5:
		warning += enemy.cooldown * height * 0.12
