extends Node3D

signal player_shield_changed(player: int)
signal weapon_fired(player: bool, at: Vector3)
signal impact(player_hit: bool, at: Vector3)
signal surface_hit(at: Vector3)
signal exploded(at: Vector3)
signal round_finished(won: bool)
signal round_started
signal recharged(amount: int)

enum State { READY, ACTIVE, WON, LOST }

const Flight = preload("res://vehicles/flight.gd")
const Sentinel = preload("res://combat/sentinel.gd")
const Pad = preload("res://combat/shield_pad.gd")
const Cell = preload("res://combat/power_cell.gd")
const Impact = preload("res://combat/pulse_impact.gd")
const BURST := preload("res://combat/sentinel_burst.tscn")
const PULSE := Color(0.1, 3.0, 4.0)
const BOLT_RANGE := 200.0
const BEAM := preload("res://combat/energy_beam.tres")
const TRAIL_LENGTH := 12.0

@export var player_shield := 100
@export var pulse_damage := 20
@export var pulse_interval := 0.21
@export var bolt_damage := 5
@export var bolt_speed := 48.0
@export_range(0, 5, 0.05, "suffix:m/s") var kick_per_shield_point := 0.8
@export_range(1, 5, 0.1) var depleted_shield_multiplier := 3.0

@onready var craft: Flight = $Craft
@onready var drone: Sentinel = $Sentinel
@onready var pad: Pad = $ShieldPad
@onready var cell: Cell = $PowerCell
@onready var effects: Node3D = $Effects
@onready var muzzles: Array[Marker3D] = [$Craft/Hull/LeftMuzzle, $Craft/Hull/RightMuzzle]
var next_muzzle := 0
var state := State.READY
var shields: int
var drones: Array[Sentinel] = []
var pads: Array[Pad] = []
var last_pad: Pad
var target: Sentinel
var cooldown := 0.0
var targeted: bool:
	get: return target != null
var cell_targeted := false
var in_blast := false
var cover_normal := Vector3.ZERO
var aim_point := Vector3.ZERO
var bolts: Array[MeshInstance3D] = []
var trigger := false


func _ready() -> void:
	for child in get_children():
		if child is Sentinel:
			drones.append(child)
			child.build_route_map($District)
		elif child is Pad:
			pads.append(child)
	craft.flight_reset.connect(restart)
	restart()


func restart() -> void:
	clear_effects()
	state = State.READY
	shields = player_shield
	cooldown = 0.0
	target = null
	next_muzzle = 0
	trigger = false
	last_pad = null
	for pickup in pads:
		pickup.reset()
	cell.reset()
	cell_targeted = false
	in_blast = false
	for enemy in drones:
		enemy.reset()
		enemy.look_at(craft.position + Vector3.UP * 0.65)
	craft.set_physics_process(true)
	round_started.emit()
	player_shield_changed.emit(shields)


func clear_effects() -> void:
	bolts.clear()
	for effect in effects.get_children():
		effects.remove_child(effect)
		effect.queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("fire"):
		trigger = true


func _physics_process(delta: float) -> void:
	if state == State.WON or state == State.LOST:
		return
	var firing := trigger or Input.is_action_pressed("fire")
	trigger = false
	if state == State.READY and (firing or craft.velocity.length() > 0.5):
		state = State.ACTIVE
	if state == State.ACTIVE:
		var gained := 0
		for pickup in pads:
			var charge := pickup.collect(craft.position, player_shield - shields - gained, delta)
			if charge > 0:
				last_pad = pickup
				gained += charge
		if gained > 0:
			shields += gained
			player_shield_changed.emit(shields)
			recharged.emit(gained)
		in_blast = cell.phase == Cell.Phase.ARMED and cell.reaches(craft.position)
		if cell.tick(delta):
			detonate()
			if state != State.ACTIVE:
				return
		for enemy in drones:
			if enemy.shield > 0 and enemy.pursue(craft.position, delta):
				launch_bolt(enemy)
				if state == State.LOST:
					return
	var origin := craft.position + Vector3.UP * 0.65
	trace_cannon(origin)
	cooldown = maxf(0, cooldown - delta)
	if firing and cooldown <= 0:
		cooldown = pulse_interval
		pulse()
		if state == State.WON:
			return
	step_bolts(delta)


func detonate() -> void:
	exploded.emit(cell.global_position)
	# Resolve all targets together. A lethal self-hit loses the round.
	if cell.reaches(craft.position):
		shields = maxi(0, shields - cell.damage)
		impact.emit(true, craft.global_position)
	for enemy in drones:
		if enemy.shield > 0 and cell.reaches(enemy.position):
			enemy.take_damage(cell.damage, false)
			impact.emit(false, enemy.global_position)
	resolve_damage()


func trace_cannon(origin: Vector3) -> void:
	# Aim follows the craft, independent of chase-camera displacement and roll.
	var forward := -craft.basis.z
	# Assist vertically only for the nearest target already in the firing lane.
	var nearest := INF
	var rise := 0.0
	var shapes: Array[CollisionShape3D] = []
	for enemy in drones:
		if enemy.shield > 0:
			shapes.append(enemy.hit_shape)
	if cell.phase == Cell.Phase.LIVE:
		shapes.append($PowerCell/Target)
	for shape in shapes:
		var offset := shape.global_position - origin
		var depth := offset.dot(forward)
		var radius: float = shape.shape.radius
		if depth > 0.1 and depth < nearest and absf(offset.dot(craft.basis.x)) <= radius:
			nearest = depth
			rise = offset.y
	if is_finite(nearest):
		forward = (forward * nearest + Vector3.UP * rise).normalized()
	var ray := PhysicsRayQueryParameters3D.create(origin, origin + forward * 150, 1 | 2 | 8)
	ray.collide_with_areas = true
	ray.hit_from_inside = true
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	target = hit.get("collider") as Sentinel
	cell_targeted = hit.get("collider") == cell
	aim_point = hit.get("position", ray.to)
	cover_normal = hit.get("normal", Vector3.ZERO) if not targeted and not cell_targeted else Vector3.ZERO
	# Both pods converge on the same sight line, but cover can block one wing.
	var muzzle := muzzles[next_muzzle].global_position
	var cover := PhysicsRayQueryParameters3D.create(muzzle, aim_point, 1)
	cover.hit_from_inside = true
	var obstruction := get_world_3d().direct_space_state.intersect_ray(cover)
	if not obstruction.is_empty():
		aim_point = obstruction.position
		cover_normal = obstruction.normal
		target = null
		cell_targeted = false
	$Instruments.aim_point = aim_point


func pulse() -> void:
	var start := muzzles[next_muzzle].global_position
	next_muzzle = (next_muzzle + 1) % muzzles.size()
	if start.is_equal_approx(aim_point):
		return
	weapon_fired.emit(true, start)
	if targeted or not cover_normal.is_zero_approx():
		var flash := Impact.new()
		effects.add_child(flash)
		if targeted:
			flash.ripple(target, aim_point)
		else:
			flash.sparks(aim_point, cover_normal)
			surface_hit.emit(aim_point)
	var length := start.distance_to(aim_point)
	var beam := light_mesh(PULSE, Vector3(0.085, 0.085, length))
	beam.position = start.lerp(aim_point, 0.5)
	beam.look_at(aim_point, Vector3.UP if absf(start.direction_to(aim_point).y) < 0.99 else Vector3.RIGHT)
	var fade := beam.create_tween()
	fade.tween_property(beam, "transparency", 1.0, 0.11)
	fade.tween_callback(beam.queue_free)
	if cell_targeted:
		surface_hit.emit(aim_point)
		cell.arm()
	elif targeted:
		damage_drone(target, pulse_damage)


func launch_bolt(source: Sentinel = drone) -> void:
	weapon_fired.emit(false, source.global_position)
	var bolt := MeshInstance3D.new()
	bolt.mesh = BEAM
	bolt.custom_aabb = AABB(Vector3(-.85, -.85, 0), Vector3(1.7, 1.7, TRAIL_LENGTH))
	bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	effects.add_child(bolt)
	bolt.position = source.position
	bolt.set_meta("launch_position", bolt.position)
	if source.position.is_equal_approx(craft.position):
		bolt.queue_free()
		damage_player(bolt_damage, -source.basis.z)
		return
	var direction := source.position.direction_to(craft.position)
	bolt.look_at(craft.position, Vector3.UP if absf(direction.y) < 0.99 else Vector3.RIGHT)
	bolts.append(bolt)


func step_bolts(delta: float) -> void:
	for i in range(bolts.size() - 1, -1, -1):
		var bolt := bolts[i]
		var launch: Vector3 = bolt.get_meta("launch_position")
		var remaining := BOLT_RANGE - bolt.position.distance_to(launch)
		var travel := minf(remaining, bolt_speed * delta)
		var end := bolt.position - bolt.basis.z * travel
		var ray := PhysicsRayQueryParameters3D.create(bolt.position, end, 5)
		ray.hit_from_inside = true
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty() and travel < remaining:
			bolt.position = end
			if remaining > BOLT_RANGE - TRAIL_LENGTH:
				bolt.set_instance_shader_parameter("trail_length", clampf(launch.distance_to(end), .1, TRAIL_LENGTH))
			continue
		bolts.remove_at(i)
		bolt.queue_free()
		if hit.get("collider") == craft:
			damage_player(bolt_damage, -bolt.basis.z)
			if state == State.LOST:
				return
		elif not hit.is_empty():
			surface_hit.emit(hit.position)


func damage_player(amount: int, incoming := Vector3.ZERO) -> void:
	var before := shields
	shields = maxi(0, before - amount)
	if shields > 0 and not incoming.is_zero_approx():
		# Use the charge before impact so doubling damage doubles the impulse.
		var depleted := 1.0 - float(before) / maxi(1, player_shield)
		var kick := (before - shields) * kick_per_shield_point
		craft.velocity += incoming.normalized() * kick * lerpf(1.0, depleted_shield_multiplier, depleted)
	impact.emit(true, craft.global_position)
	resolve_damage()


func damage_drone(victim: Sentinel, amount: int) -> void:
	victim.take_damage(amount, true)
	impact.emit(false, victim.global_position)
	resolve_damage()


func resolve_damage() -> void:
	player_shield_changed.emit(shields)
	var alive := false
	for enemy in drones:
		if enemy.shield > 0:
			alive = true
	var finished := shields == 0 or not alive
	if finished:
		state = State.LOST if shields == 0 else State.WON
		craft.set_physics_process(false)
		craft.velocity = Vector3.ZERO
		target = null
		clear_effects()
	for enemy in drones:
		if finished or enemy.shield == 0:
			enemy.collision_layer = 0
		if enemy.shield == 0 and enemy.visible:
			exploded.emit(enemy.global_position)
			enemy.hide()
			if target == enemy:
				target = null
			var burst := BURST.instantiate() as Node3D
			burst.transform = effects.global_transform.affine_inverse() * enemy.global_transform
			effects.add_child(burst)
	if finished:
		round_finished.emit(state == State.WON)


func light_mesh(color: Color, dimensions: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	mesh.material = material
	var effect := MeshInstance3D.new()
	effect.mesh = mesh
	effect.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	effects.add_child(effect)
	return effect
