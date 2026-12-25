extends Node3D

const MANTA := preload("res://vehicles/manta.glb")
const PROJECTION := preload("res://ui/manta_projection.gdshader")

const HOLD_SECONDS := 0.08
const FADE_SECONDS := 0.55

var hit_remaining := 0.0
var materials: Array[ShaderMaterial] = []


func _ready() -> void:
	set_process(false)
	# Share the flight mesh, keeping the projection's materials local to this cabin.
	var model := MANTA.instantiate() as Node3D
	model.scale = Vector3.ONE * 0.026
	add_child(model)
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in part.mesh.get_surface_count():
			var base := part.mesh.surface_get_material(i) as StandardMaterial3D
			var film := ShaderMaterial.new()
			film.shader = PROJECTION
			# Composite the engine cores after the transparent hull surfaces.
			film.render_priority = 1 if base.emission_enabled else 0
			film.set_shader_parameter("tone", 0.055 + base.albedo_color.v * 0.74)
			film.set_shader_parameter("lit", base.emission_enabled)
			part.set_surface_override_material(i, film)
			materials.append(film)


func set_tint(tint: Color) -> void:
	for film in materials:
		film.set_shader_parameter("tint", tint)


func flash_hit() -> void:
	hit_remaining = HOLD_SECONDS + FADE_SECONDS
	set_flash(1.0)
	set_process(true)


func clear_hit() -> void:
	hit_remaining = 0.0
	set_flash(0.0)
	set_process(false)


func _process(delta: float) -> void:
	hit_remaining -= delta
	if hit_remaining <= 0.0:
		clear_hit()
	else:
		set_flash(smoothstep(0.0, FADE_SECONDS, hit_remaining))


# Keep the live shield tint independent so recharging can change the fade target.
func set_flash(strength: float) -> void:
	for film in materials:
		film.set_shader_parameter("hit", strength)
