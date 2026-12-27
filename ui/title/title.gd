extends Node3D

const ARENAS := {
	"district/duel": "B / 01 District",
	"terminal/terminal": "Terminal",
	"industrial_waterfront/waterfront": "Industrial Waterfront",
	"clear_skies/duel": "Clear skies",
}
const CYAN := Color("78f5ff")
const ORANGE := Color("ff873b")
const INK := Color("061221")
const PANEL := Color("0b203596")

@onready var session := get_node("/root/FlightSession")
var levels: Array[String] = []
var index := 0
var pilot := LineEdit.new()
var preview := TextureRect.new()
var arena_name := Label.new()
var counter := Label.new()
var launch := Button.new()
var column := Control.new()
var guide := Label.new()


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for id: String in ARENAS:
		if ResourceLoader.exists(scene_path(id)):
			levels.append(id)
	index = maxi(0, levels.find(session.arena))
	build_menu()
	get_viewport().size_changed.connect(layout)
	layout()
	select(0)
	if not launch.disabled:
		launch.grab_focus()


func scene_path(id: String) -> String:
	return "res://arenas/%s.tscn" % id


func layout() -> void:
	var size := get_viewport().get_visible_rect().size
	column.position = Vector2(size.x * 0.055, size.y * 0.5 - 385)
	guide.position = Vector2(0, size.y - 100)
	guide.size = Vector2(size.x, 100)


func place(control: Control, rect: Rect2, font_size: int, color: Color) -> void:
	column.add_child(control)
	control.position = rect.position
	control.size = rect.size
	control.add_theme_font_size_override("font_size", font_size)
	control.add_theme_color_override("font_color", color)


func label_at(value: String, y: int, height: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	place(label, Rect2(0, y, 520, height), height, color)
	return label


func style(color: Color, edge: Color) -> StyleBoxFlat:
	var panel := StyleBoxFlat.new()
	panel.bg_color = color
	panel.border_color = edge
	panel.set_border_width_all(2)
	return panel


func button(node: Button, value: String, rect: Rect2, action: Callable) -> void:
	var primary := node == launch
	if not primary:
		node.name = "Next" if value == "›" else "Previous"
	var bg := Color(ORANGE, 0.9) if primary else PANEL
	node.text = value
	place(node, rect, 32, INK if primary else CYAN)
	node.add_theme_stylebox_override("normal", style(bg, bg))
	node.add_theme_stylebox_override("hover", style(bg.lightened(0.2), CYAN))
	node.add_theme_stylebox_override("pressed", style(CYAN, CYAN))
	node.add_theme_stylebox_override("focus", style(Color.TRANSPARENT, Color.WHITE))
	node.add_theme_color_override("font_focus_color", INK if primary else Color.WHITE)
	node.add_theme_color_override("font_hover_color", INK if primary else Color.WHITE)
	node.add_theme_color_override("font_pressed_color", INK)
	node.pressed.connect(action)


func build_menu() -> void:
	var gradient := GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = PackedColorArray([Color("030b17b8"), Color("030b178c"), Color("030b1700")])
	gradient.gradient.offsets = PackedFloat32Array([0, 0.26, 0.43])
	var veil := TextureRect.new()
	veil.texture = gradient
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$Menu.add_child(veil)
	$Menu.add_child(column)
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = 1.1
	font.variation_transform = Transform2D(Vector2(1, 0.2), Vector2.DOWN, Vector2.ZERO)
	label_at("GDTREX", 0, 112, ORANGE).add_theme_font_override("font", font)
	label_at("WARRIOR", 114, 94, Color.WHITE).add_theme_font_override("font", font)
	label_at("3D-AI     /     SERVICE BAY", 246, 21, CYAN)
	label_at("P I L O T   N A M E", 326, 18, CYAN)
	pilot.name = "Pilot"
	pilot.max_length = 18
	pilot.text = session.pilot
	pilot.placeholder_text = "Rook"
	pilot.select_all_on_focus = true
	pilot.text_submitted.connect(func(_value: String) -> void: launch.grab_focus())
	place(pilot, Rect2(0, 360, 500, 66), 28, Color.WHITE)
	var field := style(PANEL, Color("446882"))
	field.content_margin_left = 18
	pilot.add_theme_stylebox_override("normal", field)
	pilot.add_theme_stylebox_override("focus", style(Color.TRANSPARENT, CYAN))
	label_at("A R E N A", 462, 18, CYAN)
	var panel := ColorRect.new()
	panel.color = PANEL
	place(panel, Rect2(0, 496, 500, 112), 20, CYAN)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	place(preview, Rect2(60, 510, 142, 84), 20, CYAN)
	place(counter, Rect2(218, 520, 200, 22), 17, CYAN)
	place(arena_name, Rect2(218, 550, 227, 32), 21, Color.WHITE)
	button(Button.new(), "‹", Rect2(0, 496, 54, 112), select.bind(-1))
	button(Button.new(), "›", Rect2(446, 496, 54, 112), select.bind(1))
	button(launch, "L A U N C H                         › › ›", Rect2(0, 650, 500, 78), start)
	label_at("TAB   Focus      ←  →   Arena      ENTER   Confirm", 750, 19, Color("bacee0"))
	$Menu.add_child(guide)
	guide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guide.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	guide.add_theme_color_override("font_shadow_color", INK)
	guide.add_theme_font_size_override("font_size", 22)
	guide.add_theme_stylebox_override("normal", style(Color("030c199c"), INK))
	guide.text = "W S   Thrust       A D   Strafe       Q E   Turn       SHIFT   Jump       SPACE   Brake       F   Fire       V   View       R   Reset       ESC   Menu"


func select(step: int) -> void:
	if levels.is_empty():
		launch.disabled = true
		arena_name.text = "No arenas installed"
		return
	index = wrapi(index + step, 0, levels.size())
	var id := levels[index]
	arena_name.text = ARENAS[id]
	counter.text = "%02d   /   %02d" % [index + 1, levels.size()]
	preview.texture = load("res://arenas/%s/preview.png" % id.get_slice("/", 0))


func _input(event: InputEvent) -> void:
	if pilot.has_focus():
		return
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		select(-1 if event.is_action_pressed("ui_left") else 1)
		get_viewport().set_input_as_handled()


func start() -> void:
	session.pilot = pilot.text.strip_edges() if not pilot.text.strip_edges().is_empty() else "Rook"
	session.arena = levels[index]
	session.in_duel = true
	if get_tree().change_scene_to_file(scene_path(session.arena)) != OK:
		session.in_duel = false
		counter.text = "Launch failed"
