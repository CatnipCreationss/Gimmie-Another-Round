extends Node2D
class_name MainMenu

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	# Setup mouse cursor (if this is gonna be the case across multiple scenes, might want to create base scene that sets this up once...)
	var custom_cursor = load("res://assets/target.png") # ^ or a class might work
	var mouse = Vector2(32, 32)
	Input.set_custom_mouse_cursor(custom_cursor, Input.CURSOR_ARROW, mouse)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
