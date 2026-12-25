@tool
extends Node3D

const CURB := preload("res://arenas/industrial_waterfront/curb.gdshader")
const FINISH := preload("res://arenas/industrial_waterfront/bay_finish.gdshader")

@export_node_path("MeshInstance3D") var mesh_path := NodePath("Structure/Backing")
@export var bridge := false


func _ready() -> void:
	var model: MeshInstance3D = get_node(mesh_path)
	var grain: NoiseTexture2D = preload("res://arenas/industrial_waterfront/grain.tres")
	for i in model.mesh.get_surface_count():
		var base := model.mesh.surface_get_material(i) as StandardMaterial3D
		if base.emission_enabled:
			continue
		var surface := ShaderMaterial.new()
		var curb := base.resource_name in ["Aggregate", "DrainSteel"]
		surface.shader = CURB if curb else FINISH
		surface.set_shader_parameter("grain", grain)
		surface.set_shader_parameter("tint", base.albedo_color)
		if curb:
			surface.set_shader_parameter("drain", base.resource_name == "DrainSteel")
		else:
			surface.set_shader_parameter("bridge", bridge)
			surface.set_shader_parameter("metal", base.metallic)
			surface.set_shader_parameter("base_roughness", base.roughness)
			surface.set_shader_parameter("painted", base.resource_name in ["Ochre", "Stencil"])
		model.set_surface_override_material(i, surface)
