@tool
extends Node3D

const WELD := preload("res://arenas/industrial_waterfront/weld.gdshader")
const LAMP := preload("res://arenas/industrial_waterfront/bay_lamp.gdshader")
const CURB := preload("res://arenas/industrial_waterfront/curb.gdshader")
const FINISH := preload("res://arenas/industrial_waterfront/bay_finish.gdshader")

@export_node_path("MeshInstance3D") var mesh_path := NodePath("Structure/Backing")
@export var bridge := false


func _ready() -> void:
	var model: MeshInstance3D = get_node(mesh_path)
	var grain: NoiseTexture2D = preload("res://arenas/industrial_waterfront/grain.tres")
	for i in model.mesh.get_surface_count():
		var base := model.mesh.surface_get_material(i) as StandardMaterial3D
		var slot := base.resource_name
		if base.emission_enabled and (bridge or slot != "Frost"):
			continue
		var surface := ShaderMaterial.new()
		match slot:
			"WeldSteel":
				surface.shader = WELD
			"LampPolymer", "Frost":
				surface.shader = LAMP
				surface.set_shader_parameter("diffuser", slot == "Frost")
			"Aggregate", "DrainSteel":
				surface.shader = CURB
				surface.set_shader_parameter("drain", slot == "DrainSteel")
			_:
				surface.shader = FINISH
				surface.set_shader_parameter("bridge", bridge)
				surface.set_shader_parameter("metal", base.metallic)
				surface.set_shader_parameter("base_roughness", base.roughness)
				surface.set_shader_parameter("painted", slot in ["Ochre", "Stencil"])
		surface.set_shader_parameter("grain", grain)
		surface.set_shader_parameter("tint", base.albedo_color)
		model.set_surface_override_material(i, surface)
