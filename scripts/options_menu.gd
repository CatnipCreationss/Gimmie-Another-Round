extends Node2D

@export var dest_scene : PackedScene
signal check_sound
signal check_music
signal resume_game

var music_playing = true
var sounds_playing = true

func _ready() -> void:
	self.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_music_button_button_down() -> void:
	music_playing = not music_playing
	if music_playing:
		$MusicButton/MusicOn.visible = true
	else:
		$MusicButton/MusicOn.visible = false
	emit_signal("check_music")
	
func _on_resume_button_button_down() -> void:
	emit_signal("resume_game")

func _on_sound_button_button_down() -> void:
	sounds_playing = not sounds_playing
	if sounds_playing:
		$SoundButton/SoundOn.visible = true
	else:
		$SoundButton/SoundOn.visible = false
