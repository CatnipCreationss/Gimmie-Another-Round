extends TextureButton
class_name PlayButton

var destination_scene : PackedScene

func _ready() -> void:
		# Must reload the scene in case it was previously unloaded (in which it would have no children)
		destination_scene = load("res://scenes/root.tscn")

# Load main game scene on press
func _on_pressed() -> void:
	
	get_tree().change_scene_to_packed(destination_scene)
