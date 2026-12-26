extends CharacterBody3D

const Arena = preload("res://arenas/shared/arena_base.gd")
@export_range(1, 999) var max_shield := 100
var shield: int
var hits := 0
@onready var hit_shape: CollisionShape3D = $HitShape
@export var speed := 32.0
@export var attack_distance := 36.0
@export var fire_interval := 1.75
@onready var spawn := transform
var ground_height: Callable
var hover_height: float
var cell_metres := 1
var grid := AStarGrid2D.new()
var cooldown := 0.0
var route_timer := 0.0
var waypoint := Vector3.ZERO
var sighted := false
var dodge := Vector3.ZERO
var dodge_time := 0.0
var dodge_side := 1


func build_route_map(district: Arena) -> void:
	# Rasterize the blockout's axis-aligned colliders at drone height.
	ground_height = district.drone_ground_height
	hover_height = spawn.origin.y
	if ground_height.is_valid():
		hover_height -= ground_height.call(spawn.origin.x, spawn.origin.z)
	cell_metres = district.cell_metres
	grid.region = Rect2i(-Arena.HALF, Arena.HALF * 2 + Vector2i.ONE)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for child in district.get_children():
		if not child is CollisionShape3D or not child.shape is BoxShape3D:
			continue
		var half: Vector3 = child.shape.size * 0.5
		var center: Vector3 = child.position
		if absf(center.y - flight_height(center)) > half.y + $HitShape.shape.radius:
			continue
		var extent: Vector2 = Vector2(half.x, half.z) + Vector2.ONE * $HitShape.shape.radius
		var origin := Vector2(center.x, center.z)
		var lower := Vector2i(((origin - extent) / cell_metres).floor())
		var upper := Vector2i(((origin + extent) / cell_metres).ceil())
		grid.fill_solid_region(Rect2i(lower, upper - lower + Vector2i.ONE).intersection(grid.region))


func take_damage(amount: int, pulse: bool) -> void:
	shield = maxi(0, shield - amount)
	if pulse:
		hits += 1
		if shield > 0 and hits % 2 == 0:
			evade()


func reset() -> void:
	shield = max_shield
	hits = 0
	transform = spawn
	velocity = Vector3.ZERO
	visible = true
	collision_layer = 2
	cooldown = fire_interval
	route_timer = 0
	sighted = false
	dodge_time = 0.0
	dodge_side = 1
	$Eye.scale = Vector3.ONE


func cell(point: Vector3) -> Vector2i:
	return Vector2i(roundi(point.x / cell_metres), roundi(point.z / cell_metres))


func next_waypoint(target: Vector3) -> Vector3:
	# The player can jump onto the deck. Approach its closest reachable edge.
	var path := grid.get_id_path(cell(position), cell(target), true)
	if path.size() < 2:
		return position
	var end := 1
	while end + 1 < path.size() and end < 12:
		if path[end + 1] - path[end] != path[1] - path[0]:
			break
		end += 1
	return Vector3(path[end].x * cell_metres, position.y, path[end].y * cell_metres)


func flight_height(at: Vector3) -> float:
	if not ground_height.is_valid():
		return position.y
	return hover_height + ground_height.call(at.x, at.z)


func flight_step(horizontal: Vector3) -> Vector3:
	var step := Vector3(horizontal.x, 0, horizontal.z)
	step.y = flight_height(position + step) - position.y
	return step


func evade() -> void:
	# Pick a clear side before committing to a short burst across the sights.
	for side in [dodge_side, -dodge_side]:
		var offset: Vector3 = basis.x * side * 7.0
		var destination := cell(position + offset)
		if not grid.is_in_boundsv(destination) or grid.is_point_solid(destination):
			continue
		if not test_move(global_transform, flight_step(offset)):
			dodge_side = -side
			dodge_time = 0.36
			dodge = offset / dodge_time
			route_timer = 0
			return


func pursue(target: Vector3, delta: float) -> bool:
	var flat := Vector3(target.x, position.y, target.z)
	var distance := position.distance_to(flat)
	if distance > 0.1:
		look_at(flat)
	var ray := PhysicsRayQueryParameters3D.create(position, target, 1)
	sighted = get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
	route_timer -= delta
	if dodge_time > 0:
		velocity = flight_step(dodge * minf(delta, dodge_time)) / delta
		dodge_time -= delta
		move_and_slide()
	elif sighted and distance < 10:
		evade()
	elif sighted and distance <= attack_distance:
		velocity = Vector3.ZERO
		route_timer = 0
	else:
		waypoint.y = position.y
		if route_timer <= 0 or position.distance_to(waypoint) < 0.25:
			# Preserve the approach angle instead of snapping onto the player's lane.
			var approach := position.direction_to(flat) * maxf(0, distance - attack_distance)
			var destination := cell(position + approach)
			var clear_lane := sighted and distance > attack_distance and not grid.is_point_solid(destination)
			if clear_lane and not test_move(global_transform, flight_step(approach)):
				waypoint = position + approach
			else:
				waypoint = next_waypoint(flat)
			route_timer = 0.18
		var heading := waypoint - position
		velocity = flight_step(heading.limit_length(speed * delta)) / delta
		move_and_slide()
	cooldown = maxf(0, cooldown - delta)
	if not sighted or distance > 80:
		cooldown = maxf(cooldown, 0.6)
	$Eye.scale = Vector3.ONE * (1.0 + 1.35 * (1.0 - smoothstep(0, 0.5, cooldown)))
	if cooldown <= 0:
		cooldown = fire_interval
		if dodge_time <= 0:
			evade()
		return true
	return false
