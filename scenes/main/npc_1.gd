extends AnimatableBody3D

signal dialogue_started
signal dialogue_ended

@export_multiline var dialogue_lines: Array[String] = [
	"Hey there, person!",
	"Just doing my daily patrol around here.",
	"Stay safe out there!"
]

@onready var label_3d: Label3D = $TalkPrompt

var player_in_range: bool = false
var is_talking: bool = false
var current_line: int = 0

#small thing: when you click e while you're in both
#item (the stationary sphere) and npc's hitbox
#you trigger both so might want to fix that.
#idk how yet
func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		if not is_talking:
			label_3d.text = "Press E to talk"
			label_3d.show()

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		end_dialogue()

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		if not is_talking:
			start_dialogue()
		else:
			advance_dialogue()

func start_dialogue() -> void:
	is_talking = true
	current_line = 0
	label_3d.show()
	label_3d.text = dialogue_lines[current_line]
	dialogue_started.emit() # Tells PathFollow3D to pause

func advance_dialogue() -> void:
	current_line += 1
	if current_line < dialogue_lines.size():
		label_3d.text = dialogue_lines[current_line]
	else:
		end_dialogue()

func end_dialogue() -> void:
	if is_talking:
		is_talking = false
		dialogue_ended.emit() # Tells PathFollow3D to resume
		
	if player_in_range:
		label_3d.text = "Press E to talk"
		label_3d.show()
	else:
		label_3d.hide()
