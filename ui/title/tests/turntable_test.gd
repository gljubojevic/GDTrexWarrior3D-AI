extends SceneTree

const TITLE := "res://ui/title/title.tscn"


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	change_scene_to_file(TITLE)
	await scene_changed
	var bay = current_scene.get_node("ServiceBay")
	var ship: Node3D = bay.manta
	var camera: Camera3D = bay.camera
	bay.set_process(false)
	var initial := ship.rotation.y
	var camera_start := camera.transform
	var menu_start: Rect2 = current_scene.launch.get_global_rect()
	var edge: float = current_scene.launch.get_global_rect().end.x
	var viewport := root.get_visible_rect().size
	var bounds := Rect2()
	var vertices := PackedVector3Array()
	for item: MeshInstance3D in ship.find_children("*", "MeshInstance3D", true, false):
		var local := ship.global_transform.affine_inverse() * item.global_transform
		for surface in item.mesh.get_surface_count():
			var points: PackedVector3Array = item.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
			vertices.append_array(local * points)
	var capture := OS.get_cmdline_user_args().has("--capture")
	var period: float = 360.0 / absf(bay.rotation_degrees_per_second)
	for i in 72:
		if current_scene.launch.get_global_rect() != menu_start:
			push_error("Camera motion displaced the launch control")
			quit(1)
			return
		if i == 6 and not is_equal_approx(camera.position.x - camera_start.origin.x, bay.camera_drift_metres):
			push_error("Camera did not reach the expected lateral offset")
			quit(1)
			return
		if capture and i in [0, 6, 18, 30]:
			for frame in 32:
				await RenderingServer.frame_post_draw
			var path := OS.get_temp_dir().path_join("turn_%02d.png" % i)
			if root.get_texture().get_image().save_png(path) != OK:
				quit(1)
				return
		var pose := ship.global_transform
		for vertex in vertices:
			var pixel := camera.unproject_position(pose * vertex)
			bounds = bounds.expand(pixel) if bounds.position != Vector2.ZERO else Rect2(pixel, Vector2.ZERO)
		bay._process(period / 72.0)
		if i == 35 and absf(wrapf(ship.rotation.y - initial, -PI, PI)) < 3.13:
			push_error("Expected a half turn")
			quit(1)
			return
	print("Manta at ", viewport, " in ", period, " seconds: ", bounds, " menu edge ", edge)
	if not camera.transform.is_equal_approx(camera_start) or vertices.is_empty() \
			or not is_zero_approx(wrapf(ship.rotation.y - initial, -PI, PI)) \
			or bounds.position.x <= edge or bounds.end.x >= viewport.x \
			or bounds.position.y < 0 or bounds.end.y >= current_scene.guide.position.y:
		push_error("Turn or framing failed")
		quit(1)
		return
	quit()
