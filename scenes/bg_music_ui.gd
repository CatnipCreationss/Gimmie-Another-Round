extends AnimatedSprite2D

var playing = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func _on_texture_button_button_down() -> void:
	if playing:
		$BGMusic.stop() # Replace with function body.
		play("off")
		playing = false
	else:
		if !$BGMusic.playing:
			play("on")
			$BGMusic.play() # Replace with function body.
			playing = true
