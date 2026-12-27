extends Node3D

@onready var pilot: CharacterBody3D = get_parent()
var wash := OmniLight3D.new()


func _ready() -> void:
	apply_finish($Manta, 1)
	wash.position = Vector3(0, -0.75, 2.45)
	wash.light_color = Color("20caff")
	wash.omni_range = 5.0
	add_child(wash)


func _process(_delta: float) -> void:
	wash.light_energy = 1.0 + 0.045 * pilot.velocity.length()


static func apply_finish(model: Node3D, layers: int) -> void:
	for item: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		item.layers = layers
		for index in item.mesh.get_surface_count():
			var base := item.get_active_material(index) as StandardMaterial3D
			if not base or base.resource_name in ["Running lights", "Visor"]:
				continue
			var skin := ShaderMaterial.new()
			skin.shader = preload("res://vehicles/hull.gdshader")
			skin.set_shader_parameter("steel", preload("res://vehicles/metal_plate_02_arm_2k.jpg"))
			skin.set_shader_parameter("paint", base.albedo_color)
			skin.set_shader_parameter("metal", base.metallic)
			skin.set_shader_parameter("finish", base.roughness + 0.08)
			skin.set_shader_parameter("nozzle", base.resource_name in ["Ion", "Core"])
			item.set_surface_override_material(index, skin)
