extends AudioStreamPlayer2D

var round1 = preload("res://assets/round1.mp3")
var round2 = preload("res://assets/round2.mp3")
var round3 = preload("res://assets/round3.mp3")
var round4 = preload("res://assets/round4.mp3")

var list_of_sounds = [round1, round2, round3, round4]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func play_sound() -> void:
	var idx = randi_range(0,3)
	self.stream = list_of_sounds[idx]
	self.pitch_scale = randf_range(0.8, 1.2)
	self.play()
	
