extends Node

const Radar = preload("res://ui/forward_radar.gd")
const Flight = preload("res://vehicles/flight.gd")
const LEVELS := ["Off", "Low", "High"]

@export_enum("Off", "Low", "High") var level := 0
@onready var pilot: Flight = $"../Craft"
@onready var radar: Radar = $"../Instruments".radar
var screen := MeshInstance3D.new()
var effect := ShaderMaterial.new()
var notice := Label.new()
var notice_time := 0.0


func _ready() -> void:
	screen.name = "SceneryBlur"
	screen.mesh = QuadMesh.new()
	screen.position.z = -1
	screen.extra_cull_margin = 4
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	effect.shader = preload("res://arenas/industrial_waterfront/flight_blur.gdshader")
	# Draw from the opaque scene before the windshield and holographic displays.
	effect.render_priority = -100
	effect.set_shader_parameter("radar_cos", cos(Radar.HALF_ANGLE))
	screen.material_override = effect
	screen.visible = false
	pilot.camera.add_child(screen)
	notice.visible = false
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_font_size_override("font_size", 22)
	notice.add_theme_color_override("font_outline_color", Color("021523"))
	notice.add_theme_constant_override("outline_size", 5)
	add_child(notice)
	notice.set_anchors_preset(Control.PRESET_CENTER_TOP)
	notice.offset_left = -130
	notice.offset_right = 130
	notice.offset_top = 72


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_motion_blur"):
		level = (level + 1) % LEVELS.size()
		notice.text = "Motion blur · " + LEVELS[level]
		notice_time = 1.3


func _process(delta: float) -> void:
	notice_time = maxf(0, notice_time - delta)
	notice.visible = notice_time > 0
	var speed := Vector2(pilot.velocity.x, pilot.velocity.z).length()
	screen.visible = level > 0 and speed > 18 and pilot.camera.current
	if not screen.visible:
		return
	# Convert screen UVs to radar-local distances in units of one radius.
	var viewport := radar.get_viewport_rect().size
	var apex := radar.global_position / viewport
	var scale_uv := viewport / Radar.RADIUS
	var sector := Vector4(apex.x, apex.y, scale_uv.x, scale_uv.y)
	effect.set_shader_parameter("radar_sector", sector if radar.is_visible_in_tree() else Vector4.ZERO)
	var exposure := (0.004 if level == 1 else 0.009) * smoothstep(18, 48, speed)
	var travel := pilot.camera.global_basis.inverse() * pilot.velocity * exposure
	effect.set_shader_parameter("travel", travel)
	effect.set_shader_parameter("chase", pilot.view == Flight.View.CHASE)
