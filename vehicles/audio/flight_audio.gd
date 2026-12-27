extends Node

const Flight = preload("res://vehicles/flight.gd")
const TURBINE := preload("res://vehicles/audio/turbine.wav")
const EXHAUST := preload("res://vehicles/audio/exhaust.wav")
const CLANG := preload("res://vehicles/audio/hull_clang.wav")
const SLAM := preload("res://vehicles/audio/hull_slam.wav")

@export_range(-40, 6, 1, "suffix:dB") var engine_db := -10.0
@export_range(-40, 6, 1, "suffix:dB") var impact_db := 0.0

@onready var craft: Flight = get_parent()
var turbine := AudioStreamPlayer.new()
var exhaust := AudioStreamPlayer.new()
var impact := AudioStreamPlayer.new()
var spool := 0.0
var thrust := 0.0
var power := 0.0
var cooldown := 0.0


func _ready() -> void:
	for player in [turbine, exhaust, impact]:
		add_child(player)
	if DisplayServer.get_name() == "headless" and AudioServer.get_driver_name() == "Dummy" \
			and Engine.get_write_movie_path().is_empty():
		set_physics_process(false)
		return
	turbine.stream = TURBINE
	exhaust.stream = EXHAUST
	craft.obstacle_hit.connect(on_hit)
	craft.flight_reset.connect(reset)
	reset()


func reset() -> void:
	spool = 0.0
	thrust = 0.0
	cooldown = 0.0
	impact.stop()


func _physics_process(delta: float) -> void:
	cooldown = maxf(0, cooldown - delta)
	# The flight controller stops at game over and victory. Let the turbine wind down.
	var flying := craft.is_physics_processing()
	power = move_toward(power, 1.0 if flying else 0.0, delta * 3.0)
	if power <= 0.0:
		turbine.stop()
		exhaust.stop()
		return
	var speed := Vector2(craft.velocity.x, craft.velocity.z).length()
	var target := clampf(speed / maxf(craft.top_speed, .01), 0, 1) if flying else 0.0
	spool = lerpf(spool, target, 1.0 - exp(-5.0 * delta))
	thrust = lerpf(thrust, craft.thrust_load if flying else 0.0, 1.0 - exp(-9.0 * delta))
	var fade := linear_to_db(power)
	turbine.pitch_scale = .69 + .61 * spool + .22 * thrust
	turbine.volume_db = engine_db + fade - 26.0 + 3.0 * spool
	exhaust.pitch_scale = .78 + .19 * spool + .13 * thrust
	exhaust.volume_db = engine_db + fade + linear_to_db(.12 + .48 * spool + .40 * thrust) - 17.0
	if not turbine.playing:
		turbine.play()
		exhaust.play()


func on_hit(closing_speed: float) -> void:
	# Ignore resting contact and coalesce the separate contacts of a corner strike.
	if closing_speed < 2.0 or cooldown > 0.0:
		return
	cooldown = .16
	var force := clampf(closing_speed / maxf(craft.top_speed, .01), 0, 1)
	impact.stream = SLAM if force >= .33 else CLANG
	impact.pitch_scale = lerpf(1.13, .86, force)
	impact.volume_db = impact_db + lerpf(-20.0, -6.0, sqrt(force))
	impact.play()
