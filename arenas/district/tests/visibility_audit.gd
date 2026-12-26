extends "res://arenas/district/tests/circuit_run.gd"

# Run graphically at --fixed-fps 60. The rendering counters describe the
# whole running project, including the HUD and render targets.
var inspected := false
var textures: Array[int] = []
var buffers: Array[int] = []
var draws: Array[int] = []
var primitives: Array[int] = []


func fly(lane: int, view: int, warming: bool) -> void:
	if not inspected:
		inspected = true
		print("Viewport ", root.size, " LOD threshold ", root.mesh_lod_threshold,
			" occlusion ", root.use_occlusion_culling,
			" occluders ", duel.find_children("*", "OccluderInstance3D", true, false).size())
		inspect_geometry(duel.get_node("District"))
		inspect_geometry(duel.craft)
		inspect_geometry(duel.drone)
	RenderingServer.frame_post_draw.connect(sample_frame)
	await super.fly(lane, view, warming)
	RenderingServer.frame_post_draw.disconnect(sample_frame)
	if not textures.is_empty():
		print("Render lane=", lane, " view=", view, " frames=", textures.size(),
			" texture MiB=", span(textures, 1048576.0), " buffer MiB=", span(buffers, 1048576.0),
			" calls=", span(draws), " primitives=", span(primitives))
	for samples: Array in [textures, buffers, draws, primitives]:
		samples.clear()


func inspect_geometry(branch: Node) -> void:
	var meshes: Dictionary[Mesh, bool] = {}
	var ranged := 0
	var batches := 0
	var boxes := 0
	var largest := 0
	var geometry := branch.find_children("*", "GeometryInstance3D", true, false)
	for item: GeometryInstance3D in geometry:
		if item.visibility_range_begin > 0 or item.visibility_range_end > 0:
			ranged += 1
		if item is MultiMeshInstance3D and item.multimesh:
			batches += 1
			var count: int = item.multimesh.instance_count
			largest = maxi(largest, count)
			boxes += count
			meshes[item.multimesh.mesh] = true
		elif item is MeshInstance3D and item.mesh:
			meshes[item.mesh] = true
	var surfaces := 0
	var simplified := 0
	var max_levels := 0
	for mesh: Mesh in meshes:
		for index in mesh.get_surface_count():
			surfaces += 1
			var data := RenderingServer.mesh_get_surface(mesh.get_rid(), index)
			var levels: int = data.get("lods", []).size()
			if levels > 0:
				simplified += 1
				max_levels = maxi(max_levels, levels)
	print(branch.name, " geometry=", geometry.size(), " ranged=", ranged,
		" batches=", batches, " instances=", boxes, " largest=", largest,
		" meshes=", meshes.size(), " LOD surfaces=", simplified, "/", surfaces,
		" max extra levels=", max_levels)


func sample_frame() -> void:
	textures.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED))
	buffers.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED))
	draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	primitives.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))


func span(values: Array[int], scale := 1.0) -> String:
	return "%.2f..%.2f" % [values.min() / scale, values.max() / scale]
