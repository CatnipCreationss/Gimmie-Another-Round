extends Node2D

func _ready():
	var custom_cursor = load("res://assets/tempCursor.PNG") # Variable for the mouse image
	Input.set_custom_mouse_cursor(custom_cursor) # Sets the mouse to the image




# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
