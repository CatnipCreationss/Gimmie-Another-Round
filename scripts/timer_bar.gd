extends Line2D
var miss_value := 100 #how much "time" we take off when player misses
var default_time_value = 20 #how much "time" we take off by default 

var full_time = points[1].x #represents the amount for the timer to be full

#NOTE: how this works is the the Timer node is just a count of how often we take "time" off the Time Bar.
#The Time Bar represents how much time the player has left and the round ends when the line reaches 0 length. (start point == end point)

func _ready() -> void:
	pass # Replace with function body.
	
func _process(delta: float) -> void:
	pass

func _on_timer_timeout() -> void: #Time bar goes down every 0.5 seconds
	if points[1].x > points[0].x: #Check if time bar length is greater than 0 by comparing start and end point and that we won't go into neg time
		if points[1].x - default_time_value > 0:
			decrease_time()
		else:
			points[1].x = points[0].x
	else: #if time bar length is 0 time's up!!!
		$Timer.stop() #stop timer so the TimeBar doesn't keep going down
		print("time's up")

func decrease_time() -> void:
	points[1].x -= default_time_value
	
func decrease_missed_bottle_time() -> void:
	#This checks that time bar won't go below 0 
	if points[1].x - miss_value < 0:
		points[1].x = points[0].x
		$Timer.stop()
	else:
		points[1].x -= miss_value
		

func increase_missed_bottle_time() -> void:
	# NOTE: At some point when you have time working better we should make sure it doesnt go above a max time
	# At least Visually?
		points[1].x += miss_value


		
func restart_timer() -> void:
	points[1].x = full_time
