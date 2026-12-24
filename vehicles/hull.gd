extends Node3D

@onready var pilot: CharacterBody3D = get_parent()
var wash := OmniLight3D.new()


func _ready() -> void:
	wash.position = Vector3(0, -0.75, 2.45)
	wash.light_color = Color("20caff")
	wash.omni_range = 5.0
	add_child(wash)


func _process(_delta: float) -> void:
	wash.light_energy = 1.0 + 0.045 * pilot.velocity.length()
