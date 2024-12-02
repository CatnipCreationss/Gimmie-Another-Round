extends TextureButton

@export var dest_scene : PackedScene
#var dest_scene := preload("res://scenes/mainMenu.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	assert(dest_scene)
	# Must reload the scene in case it was previously unloaded (in which it would have no children)
	dest_scene = ResourceLoader.load(dest_scene.resource_path)
	#var dest_scene = load("res://scenes/mainMenu.tscn")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_mouse_entered() -> void:
	$Label.label_settings.font_color = Color("FFA000")


func _on_mouse_exited() -> void:
	$Label.label_settings.font_color = Color.WHITE


func _on_pressed() -> void:
	# Wait so the button sound can finish playing before switching to a new scene!
	await get_tree().create_timer(0.3).timeout
	get_tree().change_scene_to_packed(dest_scene)
