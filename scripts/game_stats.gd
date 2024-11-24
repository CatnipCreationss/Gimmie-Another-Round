extends Control

@onready var game_stats = $GameOver/BackBoardText/Stats/Statistics
@onready var best_game_stats = $GameOver/BackBoardText/Stats/BestStatistics
@onready var button_sound_player = $ButtonSound
var game_data := "user://game-stats.json"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_display_stats()
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	
func _display_stats() -> void:
	# Read stored data from JSON file
	var file_string = FileAccess.get_file_as_string(game_data)
	var data_dict = JSON.parse_string(file_string)
	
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
	
# Executes when any button on this page is pressed
func _on_button_pressed() -> void:
	button_sound_player.play()


func _on_leaderboard_button_mouse_entered() -> void:
	_enter_label($GameOver/LeaderboardButton/Label)


func _on_leaderboard_button_mouse_exited() -> void:
		_exit_label($GameOver/LeaderboardButton/Label)
	
	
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

func _on_return_game_stats_mouse_entered() -> void:
		_enter_label($Leaderboard/ReturnGameStats/Label)


func _on_return_game_stats_mouse_exited() -> void:
	_exit_label($Leaderboard/ReturnGameStats/Label)


func _on_return_game_stats_pressed() -> void:
	# Hide leaderboard elements
	get_tree().current_scene.get_node("Leaderboard").hide()
	
	# Show Game Over page elements
	get_tree().current_scene.get_node("GameOver").show()
	
