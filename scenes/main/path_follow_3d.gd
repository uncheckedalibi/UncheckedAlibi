extends PathFollow3D

@export var speed: float = 2.5
@export var ping_pong: bool = true
@export var wait_time: float = 1.0

var direction: int = 1
var is_waiting: bool = false
var is_talking: bool = false

func _physics_process(delta: float) -> void:
	if is_waiting or is_talking:
		return

	progress += speed * direction * delta

	if ping_pong:
		if progress_ratio >= 1.0:
			progress_ratio = 1.0
			_turn_around(-1)
		elif progress_ratio <= 0.0:
			progress_ratio = 0.0
			_turn_around(1)

func _turn_around(new_dir: int) -> void:
	is_waiting = true
	await get_tree().create_timer(wait_time).timeout
	direction = new_dir
	$AnimatableBody3D.rotate_y(PI)
	is_waiting = false
	
func _on_npc_1_dialogue_ended() -> void:
	is_talking = false

func _on_npc_1_dialogue_started() -> void:
	is_talking = true
