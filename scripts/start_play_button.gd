extends TextureButton
class_name PlayButton

var destination_scene : PackedScene

func _ready() -> void:
		# Must reload the scene in case it was previously unloaded (in which it would have no children)
		#destination_scene = load("res://scenes/chaos.tscn") #"res://scenes/root.tscn"
	pass

# Load main game scene on press
func _on_pressed() -> void:	
	# Wait so the button sound can finish playing before switching to a new scene!
	await get_tree().create_timer(0.3).timeout
	
	# Must reload the scene in case it was previously unloaded (in which it would have no children)
	if (Globals.game_mode == Globals.GameModes.CHAOS):
		destination_scene = load("res://scenes/chaos.tscn")
	elif (Globals.game_mode == Globals.GameModes.ZEN):
		destination_scene = load("res://scenes/zen.tscn")
	else:
		destination_scene = load("res://scenes/root.tscn")
	
	get_tree().change_scene_to_packed(destination_scene)
	
