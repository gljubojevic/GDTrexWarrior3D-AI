extends Node3D

const Duel = preload("res://combat/duel.gd")
const PULSE := preload("res://combat/audio/pulse.wav")
const BEAM := preload("res://combat/audio/beam.wav")
const SHIELD := preload("res://combat/audio/shield.wav")
const DRONE := preload("res://combat/audio/drone.wav")
const SPARKS := preload("res://combat/audio/sparks.wav")
const BLAST := preload("res://combat/audio/blast.wav")

@export_range(-40, 6, 1, "suffix:dB") var mix_db := 0.0
@onready var duel: Duel = get_parent()
var cannons: AudioStreamPlayer3D
var shields: AudioStreamPlayer3D
var voices: Array[AudioStreamPlayer3D] = []
var next_voice := 0
var volley_tick := -1
var volley: Array[AudioStreamPlayer3D] = []
var variation := RandomNumberGenerator.new()


func _ready() -> void:
	# The dummy backend cannot drain pending voices in fast headless simulations.
	if DisplayServer.get_name() == "headless" and AudioServer.get_driver_name() == "Dummy" \
			and Engine.get_write_movie_path().is_empty():
		return
	# Keep the pilot's feedback centered and independent of the selected camera.
	cannons = setup_local(PULSE, -12)
	shields = setup_local(SHIELD, -9)
	# Bound the number of sources and reuse the oldest during heavy crossfire.
	for i in 12:
		var voice := AudioStreamPlayer3D.new()
		voice.max_distance = 230
		voice.attenuation_filter_cutoff_hz = 9000
		add_child(voice)
		voices.append(voice)
	duel.weapon_fired.connect(on_fire)
	duel.impact.connect(on_impact)
	duel.surface_hit.connect(on_surface_hit)
	duel.exploded.connect(on_explosion)
	duel.round_started.connect(reset)


func setup_local(stream: AudioStream, level: float) -> AudioStreamPlayer3D:
	var player := AudioStreamPlayer3D.new()
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	player.attenuation_filter_cutoff_hz = 20000
	player.panning_strength = 0.0
	player.stream = stream
	player.volume_db = level + mix_db
	player.max_polyphony = 3
	add_child(player)
	return player


func reset() -> void:
	cannons.stop()
	shields.stop()
	for voice in voices:
		voice.stop()
	next_voice = 0
	volley.clear()


func spatial(stream: AudioStream, at: Vector3, level: float, reach: float) -> void:
	var voice := voices[next_voice]
	next_voice = (next_voice + 1) % voices.size()
	voice.stop()
	voice.stream = stream
	voice.global_position = at
	# Synchronized shots can reinforce each other. Share gain across matching
	# cues before the physics tick hands them to the audio mixer.
	var tick := Engine.get_physics_frames()
	if tick != volley_tick:
		volley.clear()
		volley_tick = tick
	volley.erase(voice)
	volley.append(voice)
	var count := 0
	for other in volley:
		if other.stream == stream:
			count += 1
	var gain := level + mix_db - linear_to_db(pow(count, .7))
	for other in volley:
		if other.stream == stream:
			other.volume_db = gain
			other.max_db = gain
	voice.unit_size = reach
	voice.pitch_scale = variation.randf_range(.94, 1.06)
	voice.play()


func on_fire(player: bool, at: Vector3) -> void:
	if player:
		cannons.pitch_scale = variation.randf_range(.97, 1.03)
		cannons.play()
	else:
		spatial(BEAM, at, -11, 35)


func on_impact(player_hit: bool, at: Vector3) -> void:
	if player_hit:
		# Multiple hits in one audio buffer should produce one clean shield transient.
		if not shields.playing or shields.get_playback_position() > .04:
			shields.play()
	else:
		spatial(DRONE, at, -10, 52)


func on_surface_hit(at: Vector3) -> void:
	spatial(SPARKS, at, -12, 25)


func on_explosion(at: Vector3) -> void:
	spatial(BLAST, at, -9, 48)
