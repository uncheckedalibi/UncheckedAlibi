extends Control

# Drag your main 3D level scene (.tscn) from the FileSystem into this slot in the Inspector!
@export_file("*.tscn") var first_level_scene: String

func _ready() -> void:
	# Make sure the mouse cursor is visible when returning from a 3D level
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_play_button_pressed() -> void:
	if first_level_scene != "":
		get_tree().change_scene_to_file(first_level_scene)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
