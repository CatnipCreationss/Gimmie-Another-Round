extends Line2D
class_name  TimeBar


@export var miss_value := 5000
@export var time_decrease_constant := 80
@export var max_time_decrease_constant := 160

var red_time_decrease_constant := time_decrease_constant * 0.70

var min_time := points[0].x 
var full_time := points[1].x 
var current_time := full_time

#var time_bottle_time_value := 300
var time = 0


#var time_bottle_time_value := 10000
var num_bottles = Globals.number_of_bottles
var flip_timer := false

var game_on = true
var time_bar_color = Color("#ffa000")
var stop_time := false

signal game_over

func _ready() -> void:
	var time = 0
	
func _process(_delta: float) -> void:
	time += _delta
	#print(time)
	points[1].x = current_time
	#default_color = time_bar_color
	play_ticking_sound()
	if game_on:
		if stop_time: #so it freezes during round transitions
			current_time = current_time
		elif current_time <= min_time: # if you run out of time, game over
			current_time = min_time
			game_on = false
			emit_signal("game_over")
		else:		
			#check if we have less than 1/3 of time left, slow down timer
			if current_time < ((full_time-min_time) / 3): 
				default_color = Color.ORANGE_RED
				if flip_timer:
					add_time(_delta)
				else:
					current_time  -= (_delta * red_time_decrease_constant)
			else: 
				if flip_timer:
					add_time(_delta)
				else:
					default_color = time_bar_color
					current_time  -= (_delta * time_decrease_constant)

func add_time(_delta: float):
	default_color = Color.BLUE
	if (current_time  + (_delta * red_time_decrease_constant) <= full_time):
		current_time  += (_delta * red_time_decrease_constant)
		
func decrease_missed_bottle_time() -> void:
	var time_to_decrease = get_process_delta_time() * miss_value
	
	if current_time - time_to_decrease < min_time:
		current_time = min_time
		game_on = false
		emit_signal("game_over")
	else:
		current_time -= time_to_decrease

func increase_difficulty(round: int) -> void:
	time_decrease_constant = 80 + (max_time_decrease_constant - 80) * (1 - exp(-0.1 * round))
	red_time_decrease_constant = time_decrease_constant * 0.70


func increase_time_time_bottle() -> void:

	#var time_to_increase = get_process_delta_time() * time_bottle_time_value * time_decrease_constant
	#if current_time + time_to_increase >= full_time:
	#	current_time = full_time
	#else:
	#	current_time += time_to_increase 

	flip_timer = true
	await get_tree().create_timer(2).timeout
	flip_timer = false

		
func stop_timer() -> void:
	stop_time = true
	
func restart_timer() -> void:
	stop_time = false
	var game_on = true
	var red_time_decrease_constant := time_decrease_constant * 0.70 #have to recalculate bc time_decrease_constant changes in root.gd as rounds go up
	current_time = full_time

func play_ticking_sound():
	if (default_color == Color.ORANGE_RED or default_color == Color.BLUE) and !$AudioStreamPlayer2D.playing:
		$AudioStreamPlayer2D.play()
	elif default_color != Color.ORANGE_RED:
		$AudioStreamPlayer2D.stop()
	
