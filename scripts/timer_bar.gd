extends Line2D
class_name  TimeBar

@export var miss_value := 100 #how much "time" we take off when player misses
@export var default_decrease_time_value := 20 #how much "time" we take off by default 
var min_time := points[0].x 
var full_time := points[1].x #represents the amount for the timer to be full
var current_time := full_time
var time_bottle_time_value := 150
var time_bar_color = default_color
signal game_over

#NOTE: how this works is the the Timer node is just a count of how often we take "time" off the Time Bar.
#The Time Bar represents how much time the player has left and the round ends when the line reaches 0 length. (start point == end point)

func _ready() -> void:
	pass
	
func _process(_delta: float) -> void:
	points[1].x = current_time
	default_color = time_bar_color
	#check if we are running out of time
	if current_time < ((full_time-min_time) / 3): 
		default_color = Color.BROWN
		$Timer.wait_time = 0.8
		
func _on_timer_timeout() -> void: #called every timer_wait_time seconds
	if current_time > min_time:
		if current_time - default_decrease_time_value > 0: #checking we won't go off limits
			current_time -= default_decrease_time_value
		else:
			current_time = min_time
	else: 
		$Timer.stop() #stop timer so the TimeBar doesn't keep going down
		emit_signal("game_over")

func decrease_missed_bottle_time() -> void:
	if current_time - miss_value < 0:
		current_time = min_time
		$Timer.stop()
		emit_signal("game_over")
	else:
		current_time -= miss_value

#gotcha!!
func increase_time_time_bottle() -> void:
	if current_time + time_bottle_time_value >= full_time:
		current_time = full_time
		$Timer.start()
	else:
		current_time += time_bottle_time_value

func restart_timer() -> void:
	current_time = full_time
