extends Node3D

const CABIN := preload("res://vehicles/cockpit.glb")
const CABIN_LAYER := 1 << 9

var windshield := MeshInstance3D.new()


func _ready() -> void:
	var cockpit := CABIN.instantiate()
	add_child(cockpit)
	var grain := NoiseTexture2D.new()
	var noise := FastNoiseLite.new()
	noise.frequency = 0.21
	grain.noise = noise
	grain.seamless = true
	for shell: MeshInstance3D in cockpit.find_children("*", "MeshInstance3D", true, false):
		shell.layers = CABIN_LAYER
		shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in shell.mesh.get_surface_count():
			var base := shell.mesh.surface_get_material(i) as StandardMaterial3D
			if base.emission_enabled:
				continue
			var skin := ShaderMaterial.new()
			skin.shader = preload("res://ui/coaming.gdshader")
			skin.set_shader_parameter("grain", grain)
			skin.set_shader_parameter("paint", base.albedo_color)
			skin.set_shader_parameter("metal", base.metallic)
			skin.set_shader_parameter("finish", base.roughness)
			skin.set_shader_parameter("weave", base.resource_name.begins_with("Carbon"))
			shell.set_surface_override_material(i, skin)
	for side in [-1, 1]:
		var light := OmniLight3D.new()
		light.position = Vector3(side * 0.28, -0.085, -0.47)
		light.light_cull_mask = CABIN_LAYER
		light.light_color = Color("ffe1bb") if side > 0 else Color("cceaff")
		light.omni_range = 0.83
		light.light_energy = 0.09
		add_child(light)
	windshield.visible = false
	windshield.name = "Windscreen"
	windshield.mesh = QuadMesh.new()
	windshield.mesh.size = Vector2(2.1, 1.2)
	windshield.position.z = -0.79
	windshield.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var drops := ShaderMaterial.new()
	drops.shader = preload("res://ui/windscreen.gdshader")
	drops.render_priority = -2
	windshield.material_override = drops
	add_child(windshield)


func curved_glass() -> ArrayMesh:
	# A curved combiner floats just above the projector. Its sides wrap
	# toward the pilot, while the central sight line stays unobstructed.
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Equal arc lengths receive equal texture widths. Perspective now
	# foreshortens the dials as the glass wraps around the pilot.
	const ROWS := 28
	const COLUMNS := 96
	for i in COLUMNS + 1:
		var u := float(i) / COLUMNS
		var theta := (u - 0.5) * 1.78
		for row in ROWS + 1:
			var v := float(row) / ROWS
			var phi := (v - 0.32) * 0.54
			var radius := 0.98 * cos(phi)
			var x := radius * sin(theta)
			var depth := radius * cos(theta) - 0.13 - v * 0.048
			mesh.set_uv(Vector2(u, v))
			mesh.add_vertex(Vector3(x, -0.98 * sin(phi), -depth))
			if i > 0 and row > 0:
				var base := (i - 1) * (ROWS + 1) + row - 1
				for corner in [0, 1, ROWS + 1, ROWS + 1, 1, ROWS + 2]:
					mesh.add_index(base + corner)
	mesh.generate_normals()
	return mesh.commit()
