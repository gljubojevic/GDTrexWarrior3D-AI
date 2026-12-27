extends AudioStreamPlayer


func _ready() -> void:
	# Fast headless tests exit before the dummy mixer releases looping streams.
	if DisplayServer.get_name() == "headless" and AudioServer.get_driver_name() == "Dummy" \
			and Engine.get_write_movie_path().is_empty():
		return
	if stream:
		play()
