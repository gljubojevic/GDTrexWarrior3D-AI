extends Node

# Remember the last launch for this run. Direct F6 sessions keep their own input.
var pilot := "Rook"
var arena := ""
var in_duel := false


func _input(event: InputEvent) -> void:
	if not in_duel or not event.is_action_pressed("ui_cancel"):
		return
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return # Flight releases the pointer first.
	get_viewport().set_input_as_handled()
	in_duel = false
	get_tree().change_scene_to_file("res://ui/title/title.tscn")
