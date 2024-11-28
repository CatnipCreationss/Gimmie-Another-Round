extends Node2D

@export var dest_scene : PackedScene
signal stop_sounds
signal stop_music
signal resume_game

func _ready() -> void:
	
	self.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_options_menu_button_button_down() -> void:
	self.visible = true
