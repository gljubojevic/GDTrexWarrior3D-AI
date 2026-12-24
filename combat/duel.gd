extends Node3D

signal shields_changed(player: int, enemy: int)
signal impact(player_hit: bool)
signal round_finished(won: bool)
signal round_started

enum State { READY, ACTIVE, WON, LOST }

const Flight = preload("res://vehicles/flight.gd")
const Sentinel = preload("res://combat/sentinel.gd")
const PULSE := Color(0.1, 3.0, 4.0)
const BOLT := Color(5.0, 0.18, 0.04)

@export var player_shield := 100
@export var drone_shield := 100
@export var pulse_damage := 20
@export var pulse_interval := 0.21
@export var bolt_damage := 25
@export var bolt_speed := 48.0

@onready var craft: Flight = $Craft
@onready var drone: Sentinel = $Sentinel
@onready var effects: Node3D = $Effects
@onready var muzzles: Array[Marker3D] = [$Craft/Hull/LeftMuzzle, $Craft/Hull/RightMuzzle]
var next_muzzle := 0
var state := State.READY
var shields: int
var armor: int
var cooldown := 0.0
var targeted := false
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
	if state == State.ACTIVE and drone.pursue(craft.position, delta):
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


func trace_cannon(origin: Vector3) -> void:
	# Aim follows the craft, independent of chase-camera displacement and roll.
	var forward := -craft.basis.z
	var offset := drone.position - origin
	var distance := offset.dot(forward)
	if distance > 0.1 and absf(offset.dot(craft.basis.x)) < 3.0:
		forward = (forward * distance + Vector3.UP * offset.y).normalized()
	var ray := PhysicsRayQueryParameters3D.create(origin, origin + forward * 150, 3)
	ray.hit_from_inside = true
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	targeted = hit.get("collider") == drone
	aim_point = hit.get("position", ray.to)
	# Both pods converge on the same sight line, but cover can block one wing.
	var muzzle := muzzles[next_muzzle].global_position
	var cover := PhysicsRayQueryParameters3D.create(muzzle, aim_point, 1)
	cover.hit_from_inside = true
	var obstruction := get_world_3d().direct_space_state.intersect_ray(cover)
	if not obstruction.is_empty():
		aim_point = obstruction.position
		targeted = false
	$Instruments.aim_point = aim_point


func pulse() -> void:
	var start := muzzles[next_muzzle].global_position
	next_muzzle = (next_muzzle + 1) % muzzles.size()
	if start.is_equal_approx(aim_point):
		return
	var length := start.distance_to(aim_point)
	var beam := light_mesh(PULSE, Vector3(0.085, 0.085, length))
	beam.position = start.lerp(aim_point, 0.5)
	beam.look_at(aim_point, Vector3.UP if absf(start.direction_to(aim_point).y) < 0.99 else Vector3.RIGHT)
	var fade := beam.create_tween()
	fade.tween_property(beam, "transparency", 1.0, 0.11)
	fade.tween_callback(beam.queue_free)
	if targeted:
		damage(false, pulse_damage)


func launch_bolt() -> void:
	var bolt := light_mesh(BOLT, Vector3(0.65, 0.65, 2.4))
	bolt.position = drone.position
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
		var end := bolt.position - bolt.basis.z * bolt_speed * delta
		var ray := PhysicsRayQueryParameters3D.create(bolt.position, end, 5)
		ray.hit_from_inside = true
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty() and end.length() < 200:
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
	shields_changed.emit(shields, armor)
	impact.emit(player_hit)
	if shields > 0 and armor > 0:
		return
	state = State.WON if armor == 0 else State.LOST
	craft.set_physics_process(false)
	craft.velocity = Vector3.ZERO
	drone.visible = armor > 0
	drone.collision_layer = 0
	targeted = false
	clear_effects()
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
