extends SceneTree

# Run with a graphical renderer and pass a new absolute output folder after --.
const WATERFRONT := preload("res://arenas/industrial_waterfront/waterfront.tscn")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if DisplayServer.get_name() == "headless" or args.size() != 1 or not args[0].is_absolute_path():
		push_error("Use a graphical build and specify -- /absolute/path/to/new_folder")
		quit(1)
		return
	var folder := args[0]
	if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder) != OK:
		push_error("Choose a new writable output folder")
		quit(1)
		return
	var scene := WATERFRONT.instantiate()
	root.add_child(scene)
	current_scene = scene
	for item in scene.get_children():
		if item is CanvasLayer or item is Control:
			item.visible = false
	var lens := CameraAttributesPractical.new()
	lens.dof_blur_amount = 0.18
	var camera := Camera3D.new()
	camera.attributes = lens
	camera.fov = 52
	scene.add_child(camera)
	camera.current = true
	for i in 45:
		await process_frame
	for shot: String in ["curb", "bay"]:
		var close := shot == "curb"
		var eye := Vector3(-48.4, 1.48, 233) if close else Vector3(-43, 6, 236)
		var target := Vector3(-50.35, 1.13, 230) if close else Vector3(-50.2, 5, 224)
		camera.look_at_from_position(eye, target)
		lens.dof_blur_far_distance = eye.distance_to(target) + (0.4 if close else 1.5)
		lens.dof_blur_far_transition = 4.0 if close else 12.0
		for mode: String in ["sharp", "focus"]:
			lens.dof_blur_far_enabled = mode == "focus"
			for i in 6:
				await RenderingServer.frame_post_draw
			var path := folder.path_join(shot + "_" + mode + ".png")
			if root.get_texture().get_image().save_png(path) != OK:
				push_error("Could not save " + path)
				quit(1)
				return
			print(path)
	quit()
