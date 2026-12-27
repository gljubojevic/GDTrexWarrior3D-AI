extends Node

const Duel = preload("res://combat/duel.gd")

# Remember the last launch for this run. Direct F6 duels also return on defeat.
var pilot := "Rook"
var arena := ""
var in_duel := false


func _input(event: InputEvent) -> void:
	var duel := get_tree().current_scene as Duel
	if not duel:
		return
	if duel.state == Duel.State.LOST:
		# Swallow held controls and pointer movement while the result is visible.
		get_viewport().set_input_as_handled()
		if is_confirmation(event):
			return_to_menu()
		return
	if not in_duel or not event.is_action_pressed("ui_cancel"):
		return
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return # Flight releases the pointer first.
	get_viewport().set_input_as_handled()
	return_to_menu()


func is_confirmation(event: InputEvent) -> bool:
	if not event.is_pressed() or event.is_echo():
		return false
	if event is InputEventMouseButton:
		return event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]
	return event is InputEventKey or event is InputEventJoypadButton or event is InputEventAction


func return_to_menu() -> void:
	in_duel = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://ui/title/title.tscn")
