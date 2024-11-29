extends AudioStreamPlayer2D

var bottle_break_sound = preload("res://assets/bottlepop.wav")
var gunshot_sound = preload("res://assets/gunshot.mp3")
var combo_bottle = preload("res://assets/bonus_bottle.mp3")
var game_over = preload("res://assets/game_over.mp3")
var bonus_time = preload("res://assets/bonus_time.mp3")
var mouse_click = preload("res://assets/button_click.ogg")

var sounds_playing = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func play_sound(sound_name) -> void:
	if sound_name == "gunshot":
		self.stream = gunshot_sound
		self.pitch_scale = randf_range(0.9, 1.1)
		self.play()
	elif sound_name == "break_bottle":
		self.stream = bottle_break_sound
		self.pitch_scale = randf_range(0.9, 1.1)
		self.play()
	elif sound_name == "combo_bottle":
		self.stream = combo_bottle
		self.pitch_scale = randf_range(0.9, 1.1)
		self.play()
	elif sound_name == "bonus_time":
		self.stream = bonus_time
		self.play()
	elif sound_name == "game_over":
		self.stream = game_over
		self.play()
	elif sound_name == "click":
		self.stream = mouse_click
		self.play()
