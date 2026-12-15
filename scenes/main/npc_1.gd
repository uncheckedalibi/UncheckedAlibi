extends AnimatableBody3D

signal dialogue_started
signal dialogue_ended

@export var npc_name: String = "Guard"
var dialogue_font: Font = preload("res://Fira_Code/FiraCode-VariableFont_wght.ttf")
@export var dialogue_font_size: int = 16

# Footstep settings
@export var step_distance: float = 1.5
@onready var footstep_player: AudioStreamPlayer3D = get_node_or_null("AudioStreamPlayer3D")
var distance_walked: float = 0.0
var last_position: Vector3

# Conversation tree: "step_id": { "text": "NPC line", "choices": { "Button Text": "next_step_id" } }
var dialogue_tree: Dictionary = {
	"start": {
		"text": "Hey there! Need something while I'm on patrol?",
		"choices": {
			"Who are you?": "who",
			"Any tips for surviving out here?": "tips",
			"Nothing, carry on.": "end"
		}
	},
	"who": {
		"text": "Just the town guard keeping an eye on this route.",
		"choices": {
			"Got it. What else?": "start",
			"See you around.": "end"
		}
	},
	"tips": {
		"text": "Stay on the main path at night. Monsters roam off-trail.",
		"choices": {
			"Thanks for the advice!": "end"
		}
	}
}

@onready var prompt_label: Label3D = $TalkPrompt
@onready var dialogue_box: PanelContainer = $CanvasLayer/DialogueBox
@onready var name_label: Label = $CanvasLayer/DialogueBox/MarginContainer/VBoxContainer/NameLabel
@onready var dialogue_text: Label = $CanvasLayer/DialogueBox/MarginContainer/VBoxContainer/DialogueText
@onready var choices_container: VBoxContainer = $CanvasLayer/DialogueBox/MarginContainer/VBoxContainer/ChoicesContainer

var player_in_range: bool = false
var is_talking: bool = false

func _ready() -> void:
	last_position = global_position

func _physics_process(_delta: float) -> void:
	# Track distance moved while patrolling (and not talking)
	if not is_talking:
		var moved = global_position.distance_to(last_position)
		if moved > 0.001:
			distance_walked += moved
			if distance_walked >= step_distance:
				play_footstep()
				distance_walked = 0.0
	last_position = global_position

func play_footstep() -> void:
	if footstep_player:
		footstep_player.pitch_scale = randf_range(0.9, 1.1)
		footstep_player.play()

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		if not is_talking:
			prompt_label.text = "Press E to talk"
			prompt_label.show()

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		end_dialogue()

func _unhandled_input(event: InputEvent) -> void:
	# Pressing E starts the conversation (buttons handle advancing it)
	if player_in_range and not is_talking and event.is_action_pressed("interact"):
		start_dialogue()

func start_dialogue() -> void:
	is_talking = true
	prompt_label.hide()
	name_label.text = npc_name
	dialogue_box.show()
	
	# Unlock mouse cursor so player can click buttons (important for 3D games!)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	dialogue_started.emit()
	show_node("start")

func show_node(node_id: String) -> void:
	if node_id == "end" or not dialogue_tree.has(node_id):
		end_dialogue()
		return

	var current_data = dialogue_tree[node_id]
	dialogue_text.text = current_data["text"]

	# Clear out old buttons from previous step
	for child in choices_container.get_children():
		child.queue_free()

	# Spawn a fresh Button for each choice
	var choices: Dictionary = current_data.get("choices", {})
	for button_text in choices.keys():
		var btn = Button.new()
		btn.text = button_text
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if dialogue_font:
			btn.add_theme_font_override("font", dialogue_font)
		btn.add_theme_font_size_override("font_size", dialogue_font_size)
		var next_id = choices[button_text]
		btn.pressed.connect(func(): show_node(next_id))
		choices_container.add_child(btn)
		

func end_dialogue() -> void:
	if is_talking:
		is_talking = false
		dialogue_box.hide()
		
		# Re-lock mouse cursor for 3D camera movement (remove this line if your game doesn't lock the mouse)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
		dialogue_ended.emit()

	if player_in_range:
		prompt_label.text = "Press E to talk"
		prompt_label.show()
	else:
		prompt_label.hide()
