extends TextureButton
class_name PlayButton

@export var destination_scene : PackedScene

# Load main game scene on press
func _on_pressed() -> void:
	get_tree().change_scene_to_packed(destination_scene)
