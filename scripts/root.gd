extends Node2D

var path := "res://player_data.txt"
var bottlescene = preload("res://scenes/bottle.tscn")

# Spawns
var leftspawn = []
var centerspawn = []
var rightspawn = []

var next_bottle_to_shoot = 1 # For the shooitng order system
var bonus_combo = 1

var num_bottles = 5 # How many bottles to spawn
var curr_bottles = 0 #How many bottles currently in the scene

# For stats and streaks
var clicks = float()
var round_number = 1
var hit_streak = 0
var max_streak = 0
var accuracy = float()
var misses = float()



func _ready():
	var custom_cursor = load("res://assets/target.png") # Variable for the mouse image
	var mouse = Vector2(32, 32)  # This centers the target, might wanna make it smaller.... I already shrunk it from 494x494 to 64x64 oop sorry Kate
	Input.set_custom_mouse_cursor(custom_cursor, Input.CURSOR_ARROW, mouse)
	
	
	# Organized for debugging purposes
	
	#left
	leftspawn.append($spawnpoints/left/markerL11)
	leftspawn.append($spawnpoints/left/markerL12)
	leftspawn.append($spawnpoints/left/markerL13)
	leftspawn.append($spawnpoints/left/markerL21)
	leftspawn.append($spawnpoints/left/markerL22)
	leftspawn.append($spawnpoints/left/markerL23)
	leftspawn.append($spawnpoints/left/markerL31)
	leftspawn.append($spawnpoints/left/markerL32)
	leftspawn.append($spawnpoints/left/markerL33)
	
	#centre
	centerspawn.append($spawnpoints/centre/markerC11)
	centerspawn.append($spawnpoints/centre/markerC12)
	centerspawn.append($spawnpoints/centre/markerC13)
	centerspawn.append($spawnpoints/centre/markerC14)
	centerspawn.append($spawnpoints/centre/markerC21)
	centerspawn.append($spawnpoints/centre/markerC22)
	centerspawn.append($spawnpoints/centre/markerC23)
	centerspawn.append($spawnpoints/centre/markerC24)
	centerspawn.append($spawnpoints/centre/markerC31)
	centerspawn.append($spawnpoints/centre/markerC32)
	centerspawn.append($spawnpoints/centre/markerC33)
	centerspawn.append($spawnpoints/centre/markerC34)
	
	#right
	rightspawn.append($spawnpoints/right/markerR11)
	rightspawn.append($spawnpoints/right/markerR12)
	rightspawn.append($spawnpoints/right/markerR13)
	rightspawn.append($spawnpoints/right/markerR21)
	rightspawn.append($spawnpoints/right/markerR22)
	rightspawn.append($spawnpoints/right/markerR23)
	rightspawn.append($spawnpoints/right/markerR31)
	rightspawn.append($spawnpoints/right/markerR32)
	rightspawn.append($spawnpoints/right/markerR33)
	
	spawn_bottles(num_bottles)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if hit_streak > max_streak:
		max_streak = hit_streak
	if clicks > 0: # I am scared of dividing 0 by 0 and do not want to test it
		accuracy = float((clicks-misses)/clicks)
	
	#print(clicks)
	#print(max_streak)
	#print(hit_streak)

func spawn_bottles(count):
	var totalspawn = leftspawn + centerspawn + rightspawn  # Combine all areas
	var bottle_instance = bottlescene.instantiate()
	
	print(clicks)
	print(max_streak) # Debugging accuracy and longest streak
	print(hit_streak)
	print(accuracy)
	
	if round_number%5 == 0: # Every 5 rounds, an extra bottle spawns
		num_bottles += 1
	
	if round_number%3 == 0: # Every 3 rounds the timer gets faster
		$TimerBar/Timer.wait_time -= .025
	
	var rand_bottle = randi_range(0,4)
	if round_number >= 5:
		if rand_bottle == 1: # after round 5 time bottles start randomly spawn
			bottle_instance = bottlescene.instantiate()
			var random_index = randi_range(0, totalspawn.size()-1)
			var spawn_position = totalspawn[random_index].global_position  # Get position of the random marker
			bottle_instance.position = spawn_position  # Set the bottle's position
			bottle_instance.set("type", Bottle.bottle_type.time_inc) # Sets it to time bottle type
			bottle_instance.connect("time_inc", _on_time_bottle_hit)
			$Bottles.add_child(bottle_instance)
			totalspawn.remove_at(random_index)
			
		if rand_bottle == 2:
			bottle_instance = bottlescene.instantiate()
			var random_index = randi_range(0, totalspawn.size()-1)
			var spawn_position = totalspawn[random_index].global_position  # Get position of the random marker
			bottle_instance.position = spawn_position  # Set the bottle's position
			bottle_instance.set("type", Bottle.bottle_type.combo) # Sets it to time bottle type
			bottle_instance.connect("combo", _on_combo_bottle_hit)
			bottle_instance.connect("combo_over", _on_combo_bottle_hit)
			$Bottles.add_child(bottle_instance)
			totalspawn.remove_at(random_index)
	
	for i in range(count):
		if totalspawn.size() == 0:
			return  -1 # Stop if there are no more spawn points available somehow lmao
		
		var random_slider = randi_range(0,10)
		bottle_instance = bottlescene.instantiate()  # Create a bottle instance
		bottle_instance.set("type", Bottle.bottle_type.normal)
		if random_slider % 5 == 0 and round_number >= 7: # About one in 5 bottles will slide after round 7
			bottle_instance.set("type", Bottle.bottle_type.moving)
		var random_index = randi_range(0, totalspawn.size()-1)  # Get a random spawn point
		var spawn_position = totalspawn[random_index].global_position  # Get position of the random marker
		bottle_instance.position = spawn_position  # Set the bottle's position
		
		# Set the order number for the bottle
		bottle_instance.set("order", i + 1)
		bottle_instance.connect("bottle_hit", _on_bottle_bottle_hit) #Connecting each bottle to the hit signal 
		bottle_instance.connect("bottle_miss", _on_bottle_bottle_miss) #Connecting each bottle to the miss signal 
		
		# Sets the label node text to display the bottle's order number so the player knows which one to shoot
		var label = bottle_instance.get_node("Label") # Goes to the label node of the bottle
		label.text = str(i + 1)
		
		$Bottles.add_child(bottle_instance)  # Add the bottle to the scene
		curr_bottles += 1
		
		totalspawn.remove_at(random_index) #Apparently they use erase and not remove in Godot
		# Apparently erased is for ID, and remove_at is for indexes oops
		#print(random_index)
		#print(totalspawn)


func _on_bottle_bottle_hit() -> void:
	$Score.update_score(hit_streak*bonus_combo) #Update score :0
	curr_bottles -= 1
	clicks += 1
	hit_streak += 1
	
	if curr_bottles == 0:
		_spawn_new_round()

func _on_time_bottle_hit() -> void:
	$TimerBar.increase_time_time_bottle()
	curr_bottles += 1 # neutralizes the extra bottleness
	_on_bottle_bottle_hit()

func _on_bottle_bottle_miss() -> void:
	$TimerBar.decrease_missed_bottle_time() 
	hit_streak = 0
	clicks += 1
	misses += 1
	
func _spawn_new_round() -> void:
	round_number += 1 # This being before makes the variables make more sense
	spawn_bottles(num_bottles)
	
	# Reset round variables
	next_bottle_to_shoot = 1
	#round_number += 1
	
	# Restart timer
	$TimerBar.restart_timer()
	save_to_file()


func miss_bottle(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		#clicks += 1
		var bottle_clicked = false
		
		# Loop through all the bottles to check if one was clicked
		for bottle in $Bottles.get_children():
			var collision_shape = bottle.get_node("CollisionShape2D")
			if collision_shape.shape is RectangleShape2D:
				var local_mouse_pos = bottle.to_local(event.position)
				
				# Get the "area" of the rectangle
				var area = collision_shape.shape.extents
				#print(area)
				
				# Check if the local mouse position is inside the rectangle's extents
				if abs(local_mouse_pos.x) <= area.x and abs(local_mouse_pos.y) <= area.y:
					bottle_clicked = true
					break
		
		# If no bottle was clicked, trigger a miss
		if not bottle_clicked:
			_on_bottle_bottle_miss()  # Trigger miss event

func save_to_file():
	var player_data = str(clicks)+" "+str(round_number)+" "+str(hit_streak)+" "+str(max_streak)+" "+str(accuracy)+" "+str(misses) 
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(player_data)

func load_from_file():
	var file = FileAccess.open(path, FileAccess.READ)
	var content = file.get_as_text()
	return content
	
func _on_combo_bottle_hit():
	bonus_combo = 2
	curr_bottles += 1 # neutralizes the extra bottleness
	_on_bottle_bottle_hit()

func _combo_over():
	bonus_combo = 1
