extends Node2D
class_name MainMenu

@onready var button_sound_player = $ButtonSound
@onready var name_field = $UI/NameField
@onready var leaderboard = $Leaderboard/Statistics
@onready var button_particles = $ButtonParticles


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	# Setup mouse cursor (if this is gonna be the case across multiple scenes, might want to create base scene that sets this up once...)
	var custom_cursor = load("res://assets/target.png") # ^ or a class might work
	var mouse = Vector2(32, 32)
	Input.set_custom_mouse_cursor(custom_cursor, Input.CURSOR_ARROW, mouse)
	
	# Populate all rich text bbcode
	_display_leaderboard("user://normal_leaderboard.json")
	_write_credits_text()
	_write_instructions_text()
	
	# Restore the last used player name and populate it in the name entry box if it was set
	if (Globals.player_name == name_field.placeholder_text):
		name_field.text = ""
	else:
		name_field.text = Globals.player_name
		
	Globals.game_mode = Globals.GameModes.NORMAL
	
	update_music_state()
	update_sound_state()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	update_music_state()
	update_sound_state()

# Go to credits
func _on_credits_button_pressed() -> void:
	# Hide mainscreen elements
	get_tree().current_scene.get_node("Graphics").hide()
	get_tree().current_scene.get_node("UI").hide()
	
	# Show credits elements
	get_tree().current_scene.get_node("Credits").show()
	get_tree().current_scene.get_node("BackBoard").show()
	
	button_sound_player.play()
	_emit_button_particles($UI/CreditsButton)
		
	
func update_music_state():
	if Globals.music_on:
		$AudioStreamPlayer2D.volume_db = 0
	else:
		$AudioStreamPlayer2D.volume_db = -80
			
	if Globals.music_on:
		$MusicOption/Label.visible = true
	else:
		$MusicOption/Label.visible = false
		
func update_sound_state():
	if Globals.sound_on:
		$SoundOption/Label.visible = true
	else:
		$SoundOption/Label.visible = false
	
# Go to main menu	
func _on_main_menu_return_pressed() -> void:
	# Show mainscreen elements
	get_tree().current_scene.get_node("Graphics").show()
	get_tree().current_scene.get_node("UI").show()
	
	# Hide credits elements (or instructions/leaderboard, since uses same return button)
	get_tree().current_scene.get_node("Credits").hide()
	get_tree().current_scene.get_node("BackBoard").hide()
	get_tree().current_scene.get_node("Instructions").hide()
	get_tree().current_scene.get_node("Leaderboard").hide()

	
	button_sound_player.play()
	_emit_button_particles($Credits/MainMenuReturn)
		
	
func _on_instructions_button_pressed() -> void:
	# Hide mainscreen elements
	get_tree().current_scene.get_node("Graphics").hide()
	get_tree().current_scene.get_node("UI").hide()
	
	# Show instruction elements
	get_tree().current_scene.get_node("Instructions").show()
	get_tree().current_scene.get_node("BackBoard").show()
	
	button_sound_player.play()
	_emit_button_particles($UI/InstructionsButton)
	

func _on_leaderboard_button_pressed() -> void:
	# Hide mainscreen elements
	get_tree().current_scene.get_node("Graphics").hide()
	get_tree().current_scene.get_node("UI").hide()
	
	# Show instruction elements
	get_tree().current_scene.get_node("Leaderboard").show()
	get_tree().current_scene.get_node("BackBoard").show()
		
	button_sound_player.play()
	_emit_button_particles($UI/LeaderboardButton)
	
	
func _on_play_button_pressed() -> void:
	# Set the player name to be passed to other scenes through Globals
	if (name_field.text == ""):
		Globals.set_player_name(name_field.placeholder_text)
	else:
		Globals.set_player_name(name_field.text)
		
	button_sound_player.play()


# On mouse hover style for label buttons
func _enter_label(lb: Label) -> void:
	lb.label_settings.font_color = Color("FFA000")
	
# On mouse exit style for label buttons
func _exit_label(lb: Label) -> void:
	lb.label_settings.font_color = Color.WHITE


func _on_credits_button_mouse_entered() -> void:
	_enter_label($UI/CreditsButton/Label)

func _on_credits_button_mouse_exited() -> void:
	_exit_label($UI/CreditsButton/Label)

func _on_main_menu_return_mouse_entered() -> void:
	_enter_label($Credits/MainMenuReturn/Label)

func _on_main_menu_return_mouse_exited() -> void:
	_exit_label($Credits/MainMenuReturn/Label)	

func _on_instructions_button_mouse_entered() -> void:
	_enter_label($UI/InstructionsButton/Label)

func _on_instructions_button_mouse_exited() -> void:
	_exit_label($UI/InstructionsButton/Label)
	
func _on_leaderboard_button_mouse_entered() -> void:
	_enter_label($UI/LeaderboardButton/Label)

func _on_leaderboard_button_mouse_exited() -> void:
	_exit_label($UI/LeaderboardButton/Label)
	
	
func _emit_button_particles(b: TextureButton) -> void:
		button_particles.global_position = Vector2(b.global_position.x + b.size.x / 2, b.global_position.y + b.size.y / 2)
		button_particles.restart()


func _write_credits_text() -> void:
	var credit_text_dest = $Credits/CreditsText/RichTextLabel
	var credit_text = ""
	
	# Build up the string
	credit_text += "This game is proudly created and brought to you by:\n\n"
	credit_text += "[font_size=39][color=black]CATNIP CREATIONS[/color][/font_size]\n"
	credit_text += "[font_size=18][color=black]Dawson Epp\nMariana Hans\nElaine Nguyen\nKate Wright\n\n[/color][/font_size]"
	credit_text += "[font_size=12][color=black]Created as part of CMPT 306 at the University of Saskatchewan.[/color][/font_size]"
	
	credit_text = "[center]" + credit_text + "[/center]"
	credit_text_dest.parse_bbcode(credit_text)


func _write_instructions_text() -> void:
	var credit_text_dest = $Instructions/InstructionText/RichTextLabel
	var credit_text = ""
	
	# Build up the string
	credit_text += "[font_size=15][color=#ffa000]STEP 1:[/color] Shoot bottles onscreen in INCREASING numerical order.[/font_size]\n"
	credit_text += "[font_size=12][color=black]Drag and click the mouse to aim and shoot. Each bottle is labeled with a number.[/color][/font_size]\n\n\n"
	credit_text += "[font_size=15][color=#ffa000]STEP 2:[/color] Shoot ALL the numbered bottles on screen to complete a round.[/font_size]\n"
	credit_text += "[font_size=12][color=black]You have unlimited ammo, but be careful - you're running on the clock and missed shots deduct from your remaining time![/color][/font_size]\n\n\n"
	credit_text += "[font_size=15][color=#ffa000]STEP 3:[/color] Complete as many rounds as possible to rack up the highest score![/font_size]\n"
	credit_text += "[font_size=12][color=black]The difficuty gets harder the further you go. Oh, and be on the look out for special bottles![/color][/font_size]\n\n\n"
	
	credit_text_dest.parse_bbcode(credit_text)
	
	
# Formats the text for each player line in leaderboard from a player dictionary
func _construct_player_string(data_dict : Dictionary) -> String:
	var accuracy = data_dict["Accuracy %"]
	accuracy = round(accuracy * 100)
	
	var plr_name = data_dict["Name"]
	var score = data_dict["Score"]
	var rounds = data_dict["Total Rounds"]
	
	var r_txt = str(rounds)
	var s_txt = str(score)
	var a_txt = str(accuracy) + "%"
	
	# Calculate space offset between Player Name, Score, and Round Number, so these columns are aligned
	# Must do this manually because bbcode doesn't have easy align support
	
	# Player name (calculate offset to align with all other player names in the table)
	var space_offset = 15 - plr_name.length() + 1
	var space_add = ""
	for i in range (space_offset):
		space_add += " "
		
	var player_substring = plr_name + space_add
		
	# Score, Round, and Accuracy stats of player (calculate offset to align them with other stats in table)	
	var stats_string = "[color=#ffa000]" + s_txt + "[/color]" + "  RND: " + r_txt + " A: " + a_txt
	
	space_offset = 49 - stats_string.length()
	space_add = ""
	for i in range (space_offset):
		space_add += " "
		
	return player_substring + "[color=black]" + space_add + stats_string + "[/color]"
	
	
func _display_leaderboard(leaderboard_path : String) -> void:
	#var leaderboard_path := ""
	#
	#if Globals.game_mode == Globals.GameModes.NORMAL:
		#leaderboard_path = "user://normal_leaderboard.json"
	#elif Globals.game_mode == Globals.GameModes.CHAOS:
		#leaderboard_path = "user://chaos_leaderboard.json"
		
	var leaderboard_text = ""
		
	# Read stored data from JSON file
	var file_string = FileAccess.get_file_as_string(leaderboard_path)
	
	if  file_string != null and file_string != "":
		var data_list = JSON.parse_string(file_string)
		
		if data_list != null:
			for i in range(min(data_list.size(), 10)):
				leaderboard_text += str(i+1) + ".  " + _construct_player_string(data_list[i]) + "\n"
			
			# Display missing entries if there are less than 10 entries in the dictionary
			if (data_list.size() < 10):
				var missing = 10 - data_list.size()
				for i in range(missing):
					leaderboard_text += str(11 - missing + i) + ".  " + "---" + "\n"
	else:
		leaderboard_text += "[center][color=black]Looks like no one has played a game yet...[/color][center]"
	
	leaderboard.parse_bbcode(leaderboard_text)

func _on_options_menu_button_button_down() -> void:
	$ButtonSound.play()
	Globals.music_on = not Globals.music_on

func _on_classic_button_mouse_entered() -> void:
	_enter_label($UI/ClassicButton/ClassicModeLabel)


func _on_classic_button_mouse_exited() -> void:
	_exit_label($UI/ClassicButton/ClassicModeLabel)


func _on_classic_button_pressed() -> void:
	button_sound_player.play()
	Globals.game_mode = Globals.GameModes.NORMAL
	
	_enter_label($UI/ClassicButton/ClassicModeLabel)
	$UI/ClassicButton/ClassicSelect.show()
	
	_exit_label($UI/ChaosButton/ChaosModeLabel)
	$UI/ChaosButton/ChaosSelect.hide()
	_exit_label($UI/ZenButton/ZenModeLabel)
	$UI/ZenButton/ZenSelect.hide()

func _on_chaos_button_mouse_entered() -> void:
	_enter_label($UI/ChaosButton/ChaosModeLabel)


func _on_chaos_button_mouse_exited() -> void:
	_exit_label($UI/ChaosButton/ChaosModeLabel)


func _on_chaos_button_pressed() -> void:
	button_sound_player.play()
	Globals.game_mode = Globals.GameModes.CHAOS
	
	_enter_label($UI/ChaosButton/ChaosModeLabel)
	$UI/ChaosButton/ChaosSelect.show()

	_exit_label($UI/ClassicButton/ClassicModeLabel)
	$UI/ClassicButton/ClassicSelect.hide()
	_exit_label($UI/ZenButton/ZenModeLabel)
	$UI/ZenButton/ZenSelect.hide()


func _on_leaderboard_chaos_button_mouse_entered() -> void:
	_enter_label($Leaderboard/LeaderboardChaosButton/ChaosModeLabel)


func _on_leaderboard_chaos_button_mouse_exited() -> void:
	_exit_label($Leaderboard/LeaderboardChaosButton/ChaosModeLabel)


func _on_leaderboard_chaos_button_pressed() -> void:
	button_sound_player.play()
	_display_leaderboard("user://chaos_leaderboard.json")
	
	_enter_label($Leaderboard/LeaderboardChaosButton/ChaosModeLabel)
	$Leaderboard/LeaderboardChaosButton/ChaosSelect.show()

	_exit_label($Leaderboard/LeaderboardClassicButton/ClassicModeLabel)
	$Leaderboard/LeaderboardClassicButton/ClassicSelect.hide()
	_exit_label($Leaderboard/LeaderboardZenButton/ZenModeLabel)
	$Leaderboard/LeaderboardZenButton/ZenSelect.hide()


func _on_leaderboard_classic_button_mouse_entered() -> void:
	_enter_label($Leaderboard/LeaderboardClassicButton/ClassicModeLabel)


func _on_leaderboard_classic_button_mouse_exited() -> void:
	_exit_label($Leaderboard/LeaderboardClassicButton/ClassicModeLabel)


func _on_leaderboard_classic_button_pressed() -> void:
	button_sound_player.play()
	_display_leaderboard("user://normal_leaderboard.json")
	
	_enter_label($Leaderboard/LeaderboardClassicButton/ClassicModeLabel)
	$Leaderboard/LeaderboardClassicButton/ClassicSelect.show()
	
	_exit_label($Leaderboard/LeaderboardChaosButton/ChaosModeLabel)
	$Leaderboard/LeaderboardChaosButton/ChaosSelect.hide()
	_exit_label($Leaderboard/LeaderboardZenButton/ZenModeLabel)
	$Leaderboard/LeaderboardZenButton/ZenSelect.hide()

func _on_sound_option_button_down() -> void:
	$ButtonSound.play()
	Globals.sound_on = not Globals.sound_on
	AudioServer.set_bus_mute(Globals.sound_bus, not AudioServer.is_bus_mute(Globals.sound_bus)) 
	

func _on_zen_button_pressed() -> void:
	button_sound_player.play()
	Globals.game_mode = Globals.GameModes.ZEN
	
	_enter_label($UI/ZenButton/ZenModeLabel)
	$UI/ZenButton/ZenSelect.show()

	_exit_label($UI/ChaosButton/ChaosModeLabel)
	$UI/ChaosButton/ChaosSelect.hide()
	_exit_label($UI/ClassicButton/ClassicModeLabel)
	$UI/ClassicButton/ClassicSelect.hide()

func _on_zen_button_mouse_entered() -> void:
	_enter_label($UI/ZenButton/ZenModeLabel)

func _on_zen_button_mouse_exited() -> void:
	_exit_label($UI/ZenButton/ZenModeLabel)

func _on_leaderboard_zen_button_pressed() -> void:
	button_sound_player.play()
	_display_leaderboard("user://zen_leaderboard.json")
	
	_enter_label($Leaderboard/LeaderboardZenButton/ZenModeLabel)
	$Leaderboard/LeaderboardZenButton/ZenSelect.show()
	
	_exit_label($Leaderboard/LeaderboardChaosButton/ChaosModeLabel)
	$Leaderboard/LeaderboardChaosButton/ChaosSelect.hide()
	_exit_label($Leaderboard/LeaderboardClassicButton/ClassicModeLabel)
	$Leaderboard/LeaderboardClassicButton/ClassicSelect.hide()


func _on_leaderboard_zen_button_mouse_entered() -> void:
	_enter_label($Leaderboard/LeaderboardZenButton/ZenModeLabel)

func _on_leaderboard_zen_button_mouse_exited() -> void:
	_exit_label($Leaderboard/LeaderboardZenButton/ZenModeLabel)
