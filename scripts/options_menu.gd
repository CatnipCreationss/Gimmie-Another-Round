extends Node2D

@export var dest_scene : PackedScene
@onready var button_sound_player = $ButtonSound

signal check_music
signal check_sound
signal resume_game

var sounds_playing = true

func _ready() -> void:
	self.visible = false
	$ButtonSound.bus = "Sound"
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Globals.music_on:
		$MusicButton/MusicOn.visible = true
	else:
		$MusicButton/MusicOn.visible = false
		
	if Globals.sound_on:
		$SoundButton/SoundOn.visible = true
	else:
		$SoundButton/SoundOn.visible = false
	emit_signal("check_sound")


func _on_music_button_button_down() -> void:
	button_sound_player.play()
	
	Globals.music_on = not Globals.music_on
	if Globals.music_on:
		$MusicButton/MusicOn.visible = true
	else:
		$MusicButton/MusicOn.visible = false
	emit_signal("check_music")
	
	
func _on_resume_button_button_down() -> void:
	button_sound_player.play()
	emit_signal("resume_game")

func _on_sound_button_button_down() -> void:
	button_sound_player.play()
	
	Globals.sound_on = not Globals.sound_on
	if Globals.sound_on:
		$SoundButton/SoundOn.visible = true
	else:
		$SoundButton/SoundOn.visible = false
	emit_signal("check_sound")


func _on_main_menu_button_button_down() -> void:
	button_sound_player.play()
	$ResumeButton.visible = false
	$MusicButton.visible = false
	$Music.visible = false
	$MainMenuButton.visible = false
	$Pause.visible = false
	$Sound.visible = false
	$SoundButton.visible = false
	
	$Warning.visible= true
	$Warning/Label.visible = true
	$Yes.visible = true
	$No.visible = true
	

func _on_yes_button_down() -> void:
	button_sound_player.play()
	$ResumeButton.visible = true
	$MusicButton.visible = true
	$Music.visible = true
	$MainMenuButton.visible = true
	$Pause.visible = true
	$Sound.visible = true
	$SoundButton.visible = true
	
	$Warning.visible= false
	$Warning/Label.visible = false
	$Yes.visible = false
	$No.visible = false


func _on_no_button_down() -> void:
	button_sound_player.play()
	Globals.game_paused = false
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_packed(dest_scene)
