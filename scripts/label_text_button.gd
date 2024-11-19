extends TextureButton

@export var dest_scene : PackedScene


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	assert(dest_scene)
	
	# Must reload the scene in case it was previously unloaded (in which it would have no children)
	dest_scene = ResourceLoader.load(dest_scene.resource_path)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_mouse_entered() -> void:
	$Label.label_settings.font_color = Color("FFA000")


func _on_mouse_exited() -> void:
	$Label.label_settings.font_color = Color.WHITE


func _on_pressed() -> void:
	get_tree().change_scene_to_packed(dest_scene)
