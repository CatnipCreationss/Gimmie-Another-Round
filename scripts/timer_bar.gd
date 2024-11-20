extends Line2D
class_name  TimeBar

@export var miss_value := 5000
@export var time_decrease_constant := 30
var red_time_decrease_constant := time_decrease_constant * 0.75
var min_time := points[0].x 
var full_time := points[1].x 
var current_time := full_time
var time_bottle_time_value := 10000
var game_on = true
var time_bar_color = Color("#ffa000")
var stop_time := false

signal game_over

#NOTE: how this works is the the Timer node is just a count of how often we take "time" off the Time Bar.
#The Time Bar represents how much time the player has left and the round ends when the line reaches 0 length. (start point == end point)

func _ready() -> void:
	pass
	
func _process(_delta: float) -> void:
	points[1].x = current_time
	default_color = time_bar_color
	
	if game_on:
		if stop_time:
			current_time = current_time
		elif current_time <= min_time:
			game_on = false
			emit_signal("game_over")
		else:		
			#check if we are running out of time
			if current_time < ((full_time-min_time) / 3): 
				default_color = Color.ORANGE_RED
				current_time  -= _delta * red_time_decrease_constant 
			else:
				current_time -= _delta * time_decrease_constant
		
	
func decrease_missed_bottle_time() -> void:
	var time_to_decrease = get_process_delta_time() * miss_value
	
	if current_time - time_to_decrease < min_time:
		current_time = min_time
		game_on = false
		emit_signal("game_over")
	else:
		current_time -= time_to_decrease

func increase_difficulty() -> void:
	time_decrease_constant *= 1.25
	red_time_decrease_constant = time_decrease_constant * 0.75

func increase_time_time_bottle() -> void:
	var time_to_increase = get_process_delta_time() * time_bottle_time_value
	if current_time + time_to_increase >= full_time:
		current_time = full_time
	else:
		current_time += time_to_increase 
		
func stop_timer() -> void:
	stop_time = true
	
func restart_timer() -> void:
	stop_time = false
	var game_on = true
	var red_time_decrease_constant := time_decrease_constant * 0.75 #have to recalculate bc time_decrease_constant changes in root.gd as rounds go up
	current_time = full_time
