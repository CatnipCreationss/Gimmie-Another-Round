extends Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Create the tween instance
	var tween = get_tree().create_tween()

	# Animate the position to move up
	tween.tween_property(self, "position", Vector2(position.x, position.y-100), .75).set_trans(Tween.TRANS_BACK)

	# Animate the modulate property to fade out (assuming modulate is fully opaque initially)
	tween.tween_property(self, "modulate", Color(1, 1, 1, 0), 1.0)

	# Queue free after the tween completes
	#tween.tween_callback(Callable(self, "queue_free"))
	
