extends CanvasLayer

func _ready():
	visible = false

func _input(event):
	if event.is_action_pressed("toggle_journal"):
		visible = !visible
		
		GameManager.is_UI_open = visible
		
		if visible == true:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
