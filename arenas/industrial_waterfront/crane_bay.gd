@tool
extends Node3D

const WELD := preload("res://arenas/industrial_waterfront/weld.gdshader")
const LAMP := preload("res://arenas/industrial_waterfront/bay_lamp.gdshader")
const CURB := preload("res://arenas/industrial_waterfront/curb.gdshader")
const FINISH := preload("res://arenas/industrial_waterfront/bay_finish.gdshader")

@export_node_path("MeshInstance3D") var mesh_path := NodePath("Structure/Backing")
@export_range(1, 4) var bay_number := 1
@export var bridge := false
@export var diffuser: ShaderMaterial = preload("res://arenas/industrial_waterfront/materials/cyan_diffuser.tres")
@export var sign: ShaderMaterial = preload("res://arenas/industrial_waterfront/materials/bay_number.tres")
@export var concrete: ShaderMaterial = preload("res://arenas/industrial_waterfront/materials/concrete.tres")
@export var painted_steel: ShaderMaterial = preload("res://arenas/industrial_waterfront/materials/painted_steel.tres")


func _ready() -> void:
	var model: MeshInstance3D = get_node(mesh_path)
	if not bridge:
		model.set_instance_shader_parameter("bay_bit", 1 << (bay_number - 1))
	var grain: NoiseTexture2D = preload("res://arenas/industrial_waterfront/grain.tres")
	for i in model.mesh.get_surface_count():
		var base := model.mesh.surface_get_material(i) as StandardMaterial3D
		var slot := base.resource_name
		if not bridge and slot in ["Frost", "Stencil"]:
			model.set_surface_override_material(i, diffuser if slot == "Frost" else sign)
			continue
		if base.emission_enabled:
			continue
		# Clearing either preset in the Inspector restores its procedural finish.
		var preset: ShaderMaterial
		if slot == "Aggregate":
			preset = concrete
		elif slot == "Ochre":
			preset = painted_steel
		if preset:
			var mapped := preset.duplicate() as ShaderMaterial
			mapped.set_shader_parameter("bay_details", true)
			if slot == "Ochre":
				mapped.set_shader_parameter("bridge", bridge)
				if not bridge and bay_number == 4:
					mapped.set_shader_parameter("tint", Color("40babc"))
			model.set_surface_override_material(i, mapped)
			continue
		var surface := ShaderMaterial.new()
		match slot:
			"WeldSteel":
				surface.shader = WELD
			"LampPolymer":
				surface.shader = LAMP
			"Aggregate", "DrainSteel":
				surface.shader = CURB
				surface.set_shader_parameter("drain", slot == "DrainSteel")
			_:
				surface.shader = FINISH
				surface.set_shader_parameter("bridge", bridge)
				surface.set_shader_parameter("metal", base.metallic)
				surface.set_shader_parameter("base_roughness", base.roughness)
				surface.set_shader_parameter("painted", slot == "Ochre")
		surface.set_shader_parameter("grain", grain)
		surface.set_shader_parameter("tint", base.albedo_color)
		model.set_surface_override_material(i, surface)
