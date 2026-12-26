extends Node3D

signal shields_changed(player: int, enemy: int)
signal impact(player_hit: bool)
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
const BOLT := Color(5.0, 0.18, 0.04)

@export var player_shield := 100
@export var drone_shield := 100
@export var pulse_damage := 20
@export var pulse_interval := 0.21
@export var bolt_damage := 25
@export var bolt_speed := 48.0

@onready var craft: Flight = $Craft
@onready var drone: Sentinel = $Sentinel
@onready var pad: Pad = $ShieldPad
@onready var cell: Cell = $PowerCell
@onready var effects: Node3D = $Effects
@onready var muzzles: Array[Marker3D] = [$Craft/Hull/LeftMuzzle, $Craft/Hull/RightMuzzle]
var next_muzzle := 0
var state := State.READY
var shields: int
var armor: int
var cooldown := 0.0
var targeted := false
var cell_targeted := false
var in_blast := false
var cover_normal := Vector3.ZERO
var aim_point := Vector3.ZERO
var bolts: Array[MeshInstance3D] = []
var trigger := false
var hits := 0


func _ready() -> void:
	drone.build_route_map($District)
	craft.flight_reset.connect(restart)
	restart()


func restart() -> void:
	clear_effects()
	state = State.READY
	shields = player_shield
	armor = drone_shield
	cooldown = 0.0
	targeted = false
	hits = 0
	next_muzzle = 0
	trigger = false
	pad.reset()
	cell.reset()
	cell_targeted = false
	in_blast = false
	drone.reset()
	drone.look_at(craft.position + Vector3.UP * 0.65)
	craft.set_physics_process(true)
	round_started.emit()
	shields_changed.emit(shields, armor)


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
		var gained := pad.collect(craft.position, player_shield - shields, delta)
		if gained > 0:
			shields += gained
			shields_changed.emit(shields, armor)
			recharged.emit(gained)
		in_blast = cell.phase == Cell.Phase.ARMED and cell.reaches(craft.position)
		if cell.tick(delta):
			detonate()
			if state != State.ACTIVE:
				return
		if drone.pursue(craft.position, delta):
			launch_bolt()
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
	# Resolve both targets together. A lethal self-hit loses the round.
	if cell.reaches(craft.position):
		shields = maxi(0, shields - cell.damage)
		impact.emit(true)
	if cell.reaches(drone.position):
		armor = maxi(0, armor - cell.damage)
		impact.emit(false)
	resolve_damage()


func trace_cannon(origin: Vector3) -> void:
	# Aim follows the craft, independent of chase-camera displacement and roll.
	var forward := -craft.basis.z
	# Assist vertically only for the nearest target already in the firing lane.
	var nearest := INF
	var rise := 0.0
	for shape: CollisionShape3D in [$Sentinel/HitShape, $PowerCell/Target]:
		if shape.get_parent() == cell and cell.phase != Cell.Phase.LIVE:
			continue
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
	targeted = hit.get("collider") == drone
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
		targeted = false
		cell_targeted = false
	$Instruments.aim_point = aim_point


func pulse() -> void:
	var start := muzzles[next_muzzle].global_position
	next_muzzle = (next_muzzle + 1) % muzzles.size()
	if start.is_equal_approx(aim_point):
		return
	if targeted or not cover_normal.is_zero_approx():
		var flash := Impact.new()
		effects.add_child(flash)
		if targeted:
			flash.ripple(drone, aim_point)
		else:
			flash.sparks(aim_point, cover_normal)
	var length := start.distance_to(aim_point)
	var beam := light_mesh(PULSE, Vector3(0.085, 0.085, length))
	beam.position = start.lerp(aim_point, 0.5)
	beam.look_at(aim_point, Vector3.UP if absf(start.direction_to(aim_point).y) < 0.99 else Vector3.RIGHT)
	var fade := beam.create_tween()
	fade.tween_property(beam, "transparency", 1.0, 0.11)
	fade.tween_callback(beam.queue_free)
	if cell_targeted:
		cell.arm()
	elif targeted:
		damage(false, pulse_damage)


func launch_bolt() -> void:
	var bolt := light_mesh(BOLT, Vector3(0.65, 0.65, 2.4))
	bolt.position = drone.position
	bolt.set_meta("launch_position", bolt.position)
	if drone.position.is_equal_approx(craft.position):
		bolt.queue_free()
		damage(true, bolt_damage)
		return
	var direction := drone.position.direction_to(craft.position)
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
			continue
		bolts.remove_at(i)
		bolt.queue_free()
		if hit.get("collider") == craft:
			damage(true, bolt_damage)
			if state == State.LOST:
				return


func damage(player_hit: bool, amount: int) -> void:
	if player_hit:
		shields = maxi(0, shields - amount)
	else:
		armor = maxi(0, armor - amount)
		hits += 1
		if armor > 0 and hits % 2 == 0:
			drone.evade()
	impact.emit(player_hit)
	resolve_damage()


func resolve_damage() -> void:
	shields_changed.emit(shields, armor)
	if shields > 0 and armor > 0:
		return
	state = State.LOST if shields == 0 else State.WON
	craft.set_physics_process(false)
	craft.velocity = Vector3.ZERO
	drone.visible = armor > 0
	drone.collision_layer = 0
	targeted = false
	clear_effects()
	if armor == 0:
		var burst := BURST.instantiate() as Node3D
		burst.transform = effects.global_transform.affine_inverse() * drone.global_transform
		effects.add_child(burst)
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
