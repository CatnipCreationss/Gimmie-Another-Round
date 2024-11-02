extends Control

@onready var game_stats = $BackBoardText/Statistics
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
	
	# Get variables of interest
	var accuracy = data_dict["Last Game"]["Accuracy %"]
	accuracy = round(accuracy * pow(10, 2) / pow(10, 2)) # '2' here is the number of decimal places
	
	var streak = data_dict["Last Game"]["Highest Streak"]
	var score = data_dict["Last Game"]["Score"]
	var clicks = data_dict["Last Game"]["Total Clicks"]
	var misses = data_dict["Last Game"]["Total Misses"]
	var rounds = data_dict["Last Game"]["Total Rounds"]
	
	# Create string to be displayed
	var r_txt = "Rounds Completed: " + str(rounds) + "\n"
	var s_txt = "Your Score: " + str(score) + "\n"
	var a_txt = "Accuracy: " + str(accuracy) + "%" + "\n"
	var m_txt = "Total Misses: " + str(misses) + "\n"
	var c_txt = "Total Clicks: " + str(clicks)
	
	var text = r_txt + s_txt + a_txt + m_txt + c_txt
	
	game_stats.append_text(text)
	
