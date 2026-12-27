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
		event.physical_keycode = code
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


func check_title_music() -> void:
	var player: AudioStreamPlayer = current_scene.get_node("TitleMusic")
	check(player.stream.resource_path == "res://music/Squelching_Acid_Drive.mp3", "Title track")
	check(player.stream.loop, "Looping title music")
	if DisplayServer.get_name() != "headless":
		check(player.playing, "Title music playing")


func run() -> void:
	create_timer(45).timeout.connect(_timeout)
	change_scene_to_file(TITLE)
	await scene_changed
	await process_frame
	var menu = current_scene
	check_title_music()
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
		var title_music: AudioStreamPlayer = menu.get_node("TitleMusic")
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
		check(not is_instance_valid(title_music), "Title music released")
		var music: AudioStreamPlayer = current_scene.get_node("ArenaMusic")
		check(music.stream.resource_path == "res://music/Squelching_Acid.mp3", "Arena track")
		check(music.stream.loop, "Looping arena music")
		if DisplayServer.get_name() != "headless":
			check(music.playing, "Music starts on launch")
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
		check_title_music()
		check(not is_instance_valid(music), "Arena music released")
		check(current_scene.pilot.text == "Skylark", "Remember name")
		print("Returned from ", path)
	await check_defeat()
	current_scene.queue_free()
	await create_timer(.3).timeout
	quit(1 if failed else 0)


func check_defeat() -> void:
	var selected: int = current_scene.index
	key(KEY_ENTER)
	await scene_changed
	await physics_frame
	var duel = current_scene
	duel.damage_player(99)
	check(duel.shields == 1 and duel.state != duel.State.LOST, "Survive at one shield")
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	duel.damage_player(25)
	check(duel.shields == 0 and duel.state == duel.State.LOST, "Lethal hit")
	var repeat := InputEventKey.new()
	repeat.keycode = KEY_F
	repeat.pressed = true
	repeat.echo = true
	root.push_input(repeat, true)
	var release := InputEventKey.new()
	release.keycode = KEY_F
	root.push_input(release, true)
	root.push_input(InputEventMouseMotion.new(), true)
	await create_timer(2.0).timeout
	check(current_scene == duel and duel.get_node("DuelHUD").outcome == "GAME OVER", "Wait for a new press")
	await capture("game_over33")
	key(KEY_R)
	await scene_changed
	await process_frame
	check(current_scene.scene_file_path == TITLE, "R confirms defeat")
	check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Free pointer after defeat")
	check(current_scene.pilot.text == "Skylark" and current_scene.index == selected, "Retain setup")
	await capture("return33")
	key(KEY_ENTER)
	await scene_changed
	await physics_frame
	duel = current_scene
	check(duel.shields == 100 and duel.bolts.is_empty(), "Clean relaunch after defeat")
	for enemy in duel.drones:
		check(duel.state != duel.State.WON, "Surviving drone keeps round open")
		duel.damage_drone(enemy, enemy.max_shield)
	await create_timer(1.8).timeout
	check(current_scene == duel and duel.state == duel.State.WON, "Victory stays in arena")
	key(KEY_R)
	check(duel.shields == 100 and duel.drone.shield == 100, "Victory restart")
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	var command := InputEventAction.new()
	command.action = "ui_accept"
	for event: InputEvent in [mouse, pad, command]:
		duel.damage_player(100)
		event.pressed = true
		root.push_input(event, true)
		await scene_changed
		await process_frame
		check(current_scene.scene_file_path == TITLE, "Return with " + event.get_class())
		key(KEY_ENTER)
		await scene_changed
		await physics_frame
		duel = current_scene
	print("Game over, input confirmation, relaunch and victory checked")
