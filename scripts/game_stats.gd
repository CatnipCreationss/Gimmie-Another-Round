extends Control

@onready var game_stats = $GameOver/BackBoardText/Stats/Statistics
@onready var best_game_stats = $GameOver/BackBoardText/Stats/BestStatistics
@onready var leaderboard = $Leaderboard/Statistics
@onready var gametips_label = $Leaderboard/GameTip
@onready var button_sound_player = $ButtonSound
@onready var button_particles = $ButtonParticles
@onready var shoot_particles = $ShootParticles
@onready var gunshot_audio = $ShootSound

var game_data := "user://game-stats.json"
var bullet_hole_scene = preload("res://scenes/bullethole.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_display_stats()
	_display_leaderboard()
	_display_gametip()
	
	update_music_state()
	
func update_music_state():
	if Globals.music_on:
		$BGMusicEND.volume_db = 0
	else:
		$BGMusicEND.volume_db = -80
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	update_music_state()
	
func _display_stats() -> void:
	# Read stored data from JSON file
	var file_string = FileAccess.get_file_as_string(game_data)
	var game_data =  JSON.parse_string(file_string)
	var data_dict = game_data[Globals.GameModes.keys()[Globals.game_mode]]
	
	# Output last game stats
	var game_stat_str = _construct_dict_string(data_dict["Last Game"])
	game_stats.append_text("YOUR GAME STATS: \n" + game_stat_str)
	
	# Output best game stats
	var best_game_stat_str = _construct_dict_string(data_dict["Best Game"])
	best_game_stats.append_text("[color=#ffa000]HIGHEST SCORED GAME:[/color] \n" + best_game_stat_str)
	
# Formats the text given either the "Best Game" or "Last Game" dictionaries	
func _construct_dict_string(data_dict : Dictionary) -> String:
	var accuracy = data_dict["Accuracy %"]
	accuracy = round((accuracy * 100 * pow(10, 2))) / pow(10, 2) # '2' here is the number of decimal places
	
	var streak = data_dict["Highest Streak"]
	var score = data_dict["Score"]
	var clicks = data_dict["Total Clicks"]
	var misses = data_dict["Total Misses"]
	var rounds = data_dict["Total Rounds"]
	
	# Create string to be displayed
	var r_txt = "FINAL ROUND NUMBER REACHED: " + str(rounds) + "\n"
	var s_txt = "Your Score: " + str(score) + "\t"
	var a_txt = "Accuracy: " + str(accuracy) + "%" + "\n"
	var m_txt = "Total Misses: " + str(misses) + "\t"
	var c_txt = "Total Clicks: " + str(clicks)
	
	return "[color=black]" + r_txt + s_txt + a_txt + m_txt + c_txt + "[/color]"
	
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
	
	
func _display_leaderboard() -> void:
	var leaderboard_path := ""
	
	if Globals.game_mode == Globals.GameModes.NORMAL:
		leaderboard_path = "user://normal_leaderboard.json"
	elif Globals.game_mode == Globals.GameModes.ZEN:
		leaderboard_path = "user://zen_leaderboard.json"
	elif Globals.game_mode == Globals.GameModes.CHAOS:
		leaderboard_path = "user://chaos_leaderboard.json"
		
	# Read stored data from JSON file
	var file_string = FileAccess.get_file_as_string(leaderboard_path)
	var data_list = JSON.parse_string(file_string)
				
	for i in range(min(data_list.size(), 10)):
		leaderboard.append_text(str(i+1) + ".  " + _construct_player_string(data_list[i]) + "\n")
	
	# Display missing entries if there are less than 10 entries in the dictionary
	if (data_list.size() < 10):
		var missing = 10 - data_list.size()
		for i in range(missing):
			leaderboard.append_text(str(11 - missing + i) + ".  " + "---" + "\n")
			
			
func _display_gametip() -> void:
	
	var gametips = [
		"Not good at math? Shoot a RANDOMIZE bonus bottle to get rid of those icky equations!",
		"Shooting a bonus bottle will score you points just like any regular numbered bottle.",
		"In a time crunch? Shoot a TIME bonus bottle to gain some extra seconds!",
		"Have a high streak? Shoot a COMBO bonus bottle to really rack up the points!",
		"Bonus bottles can be shot at any time, but will disappear once there are no more regular bottles."
	]
	
	var tip_string_i = randi_range(0, gametips.size() - 1)
	gametips_label.bbcode_text = "[center][color=#ffa000]! GAMETIP: [/color]" + gametips[tip_string_i] + "[/center]"

	
# Executes when any button on this page is pressed
func _on_button_pressed() -> void:
	button_sound_player.play()
	_clear_bullet_holes()

# Colour changing of label buttons
func _on_leaderboard_button_mouse_entered() -> void:
	_enter_label($GameOver/LeaderboardButton/Label)

func _on_leaderboard_button_mouse_exited() -> void:
	_exit_label($GameOver/LeaderboardButton/Label)
	
func _on_return_game_stats_mouse_entered() -> void:
		_enter_label($Leaderboard/ReturnGameStats/Label)

func _on_return_game_stats_mouse_exited() -> void:
	_exit_label($Leaderboard/ReturnGameStats/Label)
	
	
func _emit_button_particles(b: TextureButton) -> void:
		button_particles.global_position = Vector2(b.global_position.x + b.size.x / 2, b.global_position.y + b.size.y / 2)
		button_particles.restart()
	
# On mouse hover style for label buttons
func _enter_label(lb: Label) -> void:
	lb.label_settings.font_color = Color("FFA000")
	
# On mouse exit style for label buttons
func _exit_label(lb: Label) -> void:
	lb.label_settings.font_color = Color.WHITE


func _on_leaderboard_button_pressed() -> void:
	# Hide gamestats elements
	get_tree().current_scene.get_node("GameOver").hide()
	
	# Show leaderboard elements
	get_tree().current_scene.get_node("Leaderboard").show()
	
	_emit_button_particles($GameOver/LeaderboardButton)


func _on_return_game_stats_pressed() -> void:
	# Hide leaderboard elements
	get_tree().current_scene.get_node("Leaderboard").hide()
	
	# Show gamestats page elements
	get_tree().current_scene.get_node("GameOver").show()
	
	_emit_button_particles($Leaderboard/ReturnGameStats)
	

func _on_main_menu_return_pressed() -> void:
	_emit_button_particles($MainMenuReturn)


# Deal wih spawning bullets on background for this scene

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if _is_hit_on_background(event):
			_spawn_bullet_hole()
			_emit_shoot_particles()
			
			gunshot_audio.pitch_scale = randf_range(0.9, 1.1)
			gunshot_audio.play()
		
func _spawn_bullet_hole() -> void: 
	var bullethole = bullet_hole_scene.instantiate()
	bullethole.position = get_global_mouse_position()
	$BulletHoles.add_child(bullethole)
	
func _clear_bullet_holes() -> void:
	for bullethole in $BulletHoles.get_children():
		bullethole.queue_free()
		
func _emit_shoot_particles() -> void:
		shoot_particles.global_position = get_global_mouse_position()
		shoot_particles.restart()
		
# Ensure hit is not on a button in the UI		
func _is_hit_on_background(event: InputEventMouse) -> bool:
	var check_buttons
	if $GameOver.is_visible_in_tree():
		check_buttons = [$GameOver/PlayButton, $GameOver/LeaderboardButton, $MainMenuReturn]
	else:
		check_buttons = [$Leaderboard/ReturnGameStats, $MainMenuReturn]
		
	for b in check_buttons:
		var ex = event.global_position.x
		var ey = event.global_position.y
		
		var bx = b.global_position.x
		var by = b.global_position.y
		var bw = b.size.x
		var bh = b.size.y
		
		if ex >= bx and ex <= bx + bw and ey >= by and ey <= by + by:
			return false

	return true
		
		
