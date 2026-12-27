extends SceneTree

const TITLE := "res://ui/title/title.tscn"
var failed := false


func _initialize() -> void:
	run.call_deferred()


func _timeout() -> void:
	push_error("Timed out waiting for menu or arena transition")
	quit(1)


func check(ok: bool, detail: String) -> void:
	if not ok:
		push_error(detail)
		failed = true


func key(code: Key, unicode: int = 0) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.unicode = unicode
		event.pressed = down
		root.push_input(event, true)


func click(control: Control) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = control.get_global_rect().get_center()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)


func capture(label: String) -> void:
	if not OS.get_cmdline_user_args().has("--capture"):
		return
	for i in 12:
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	print(label, image.get_size())
	image.save_png(OS.get_temp_dir().path_join(label + ".png"))


func run() -> void:
	create_timer(45).timeout.connect(_timeout)
	change_scene_to_file(TITLE)
	await scene_changed
	await process_frame
	var menu = current_scene
	check(menu.launch.has_focus(), "Launch focus")
	await capture("bay31")
	key(KEY_TAB)
	check(menu.pilot.has_focus(), "Tab to name")
	menu.pilot.clear()
	for code in [KEY_W, KEY_A, KEY_R, KEY_F, KEY_V]:
		key(code, code + 32)
	key(KEY_LEFT)
	check(menu.pilot.text == "warfv" and menu.index == 0, "Typing and caret motion")
	menu.pilot.text = "Skylark"
	key(KEY_ENTER)
	await process_frame
	check(menu.launch.has_focus(), "Enter to finish name")
	key(KEY_LEFT)
	check(menu.index == menu.levels.size() - 1, "Previous wraps")
	await capture("selection31")
	key(KEY_RIGHT)
	click(menu.column.get_node("Previous"))
	check(menu.index == menu.levels.size() - 1, "Previous button")
	click(menu.column.get_node("Next"))
	menu.launch.grab_focus()
	var count: int = menu.levels.size()
	for i in count:
		menu = current_scene
		if i > 0:
			click(menu.column.get_node("Next"))
		check(menu.index == i and menu.preview.texture != null, "Preview %d" % i)
		var path: String = menu.scene_path(menu.levels[i])
		if i == 0:
			key(KEY_ENTER)
		else:
			click(menu.launch)
		await scene_changed
		await physics_frame
		check(current_scene.scene_file_path == path, "Launch " + path)
		check(current_scene.shields == 100 and current_scene.bolts.is_empty(), "Fresh duel")
		if i == 0:
			await capture("pilot31")
		if DisplayServer.get_name() != "headless":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			key(KEY_ESCAPE)
			check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and current_scene != null, "Release")
		key(KEY_ESCAPE)
		await scene_changed
		await process_frame
		check(current_scene.scene_file_path == TITLE and current_scene.index == i, "Return")
		check(current_scene.pilot.text == "Skylark", "Remember name")
		print("Returned from ", path)
	quit(1 if failed else 0)
