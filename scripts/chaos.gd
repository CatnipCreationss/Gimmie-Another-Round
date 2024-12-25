extends "res://scripts/root.gd"

#var bottlescene = preload("res://scenes/chaos_bottle.tscn")

func _ready():
	var chaos = true
	#print(1)
	bottlescene = preload("res://scenes/chaos_bottle.tscn")
	super._ready() # I just want one change, this calls the rest of the function from the inherited script
# Override the spawn_bottles method to spawn only bonus bottles.
func spawn_bottles(count):
	shrink = false
	var totalspawn = leftspawn + centerspawn + rightspawn
	if round_number >= 16:
		totalspawn += topspawn
	if round_number >= 21:
		totalspawn += seatspawn
	if round_number % 5 == 0:
		num_bottles += 1
		Globals.update_number_of_bottles(num_bottles)
		count += 1 
	$TimerBar.increase_difficulty(round_number) 
	# Iterate and spawn only bonus bottles
	for i in range(count):
		if totalspawn.size() == 0:
			return -1  # Stop if no more spawn points
		
		# Select a random bonus bottle type
		var bottle_type = Bottle.bottle_type.random
		var type = randi_range(1, 4) # if 4 nothing happens so the default is shrink to make it harder haha
		if type == 1:
				bottle_type = Bottle.bottle_type.time_inc
		elif type == 2:
				bottle_type = Bottle.bottle_type.combo
		elif type == 3:
				bottle_type = Bottle.bottle_type.shrink
		elif type == 4:
			bottle_type = Bottle.bottle_type.random
		
		# Create a bottle instance with the selected type
		var bottle_instance = create_bottle_instance(totalspawn, bottle_type)
		if round_number >= 1 and randi_range(0, 4) == 0:
			bottle_instance.is_moving = true
		if round_number >= 10 and randi_range(0, 4) == 0:
			bottle_instance.has_health = true
		if round_number >= 15 and randi_range(0, 4) == 0:
			bottle_instance.is_math = true
		$Bottles.add_child(bottle_instance)
		#alivebottles.append(bottle_instance)
		var label = bottle_instance.get_node("Label")
		label.text = str(i + 1)
		if bottle_instance.is_math:
			var curr_num = int(label.text)
			var random_num = randi_range(1, int(label.text))
			label.text = (str(curr_num-random_num) + " + " + str(random_num))
		bottle_instance.set("order", i + 1)
		curr_bottles += 1
	# Log that only bonus bottles were spawned
	# print("Spawned", count, "bonus bottles")

func create_bottle_instance(totalspawn: Array, bottle_type: Bottle.bottle_type) -> Node2D:
	var bottle_instance = bottlescene.instantiate()
	var random_index = randi_range(0, totalspawn.size() - 1)
	var spawn_position = totalspawn[random_index].global_position
	totalspawn.remove_at(random_index)
	
	bottle_instance.position = spawn_position
	bottle_instance.set("type", bottle_type)
	
	if bottle_type == Bottle.bottle_type.normal:
		bottle_instance.connect("bottle_hit", _on_bottle_bottle_hit.bind(bottle_instance))
		bottle_instance.connect("bottle_miss", _on_bottle_bottle_miss)
		alivebottles.append(bottle_instance)
	elif bottle_type == Bottle.bottle_type.time_inc:
		bottle_instance.connect("time_inc", _on_time_bottle_hit.bind(bottle_instance))
		bottle_instance.connect("bottle_miss", _on_bottle_bottle_miss)
		alivebottles.append(bottle_instance)
	elif bottle_type == Bottle.bottle_type.combo:
		bottle_instance.connect("combo", _on_combo_bottle_hit.bind(bottle_instance))
		bottle_instance.connect("bottle_miss", _on_bottle_bottle_miss)
		alivebottles.append(bottle_instance)
	elif bottle_type == Bottle.bottle_type.random:
		bottle_instance.connect("random", _on_random_bottle_hit.bind(bottle_instance))
		bottle_instance.connect("bottle_miss", _on_bottle_bottle_miss)
		alivebottles.append(bottle_instance)
	elif bottle_type == Bottle.bottle_type.shrink:
		bottle_instance.connect("shrink", _on_shrink_bottle_hit.bind(bottle_instance))
		bottle_instance.connect("bottle_miss", _on_bottle_bottle_miss)
		alivebottles.append(bottle_instance)
	
	return bottle_instance

func _on_bottle_bottle_hit(bottle_obj: Bottle) -> void:
	if bottle_obj in alivebottles:
		alivebottles.erase(bottle_obj)  # Remove the bottle from the list
	var score_to_add = $Score.update_score(hit_streak, multiplier_divisor, bonus_combo)
	var score_instance = scorescene.instantiate()
	score_instance.position = get_global_mouse_position()
	$Tweens.add_child(score_instance)
	
	if bottle_obj.type == Bottle.bottle_type.combo:
		sound_controller.play_sound("combo_bottle")
	elif bottle_obj.type == Bottle.bottle_type.time_inc:
		sound_controller.play_sound("bonus_time")
	else:
		sound_controller.play_sound("break_bottle")
		
	score_instance.text = "+" + str(score_to_add)
	
	# Handle bottle state updates
	curr_bottles -= 1
	clicks += 1
	hit_streak += 1
	
	# Safely remove the bottle from alivebottles
	if bottle_obj in alivebottles:
		alivebottles.erase(bottle_obj)
		
	if curr_bottles == 0:
		if $BonusTimer.is_stopped() == false:
				$BonusTimer.stop() # Makes it so the timer inc doesnt go between rounds
				$BonusTimer.wait_time = 5
		_spawn_new_round()



func _on_time_bottle_hit(bottle) -> void:
	#var tween_instance = scorescene.instantiate()
	#tween_instance.position = get_global_mouse_position()
	#$Tweens.add_child(tween_instance)
	#tween_instance.text = str("+time")
	
	var announcement_instance = announcementscene.instantiate()
	announcement_instance.position = get_global_mouse_position()
	$Tweens.add_child(announcement_instance)
	announcement_instance.text = str("+time")
	
	$TimerBar.increase_time_time_bottle()
	#curr_bottles += 1 # neutralizes the extra bottleness
	_on_bottle_bottle_hit(bottle)

func _on_combo_bottle_hit(bottle):
	var announcement_instance = announcementscene.instantiate()
	announcement_instance.position = get_global_mouse_position()
	$Tweens.add_child(announcement_instance)
	announcement_instance.text = str("+Combo")
	
	#curr_bottles += 1 # neutralizes the extra bottleness
	$BonusTimer.start()
	$ScoreMultiplier/Label.set("theme_override_colors/font_color", Color.AQUA)
	_on_bottle_bottle_hit(bottle)
	bonus_combo = true
	
func _on_bonus_timer_timeout() -> void:
	bonus_combo = false # Replace with function body.
	$ScoreMultiplier/Label.set("theme_override_colors/font_color", Color.WHITE)
func _combo_over():
	bonus_combo = false

func _on_random_bottle_hit(bottle_obj):
	
	#for i in alivebottles:
		##print(i.order)
		#print(888)
	var announcement_instance = announcementscene.instantiate()
	announcement_instance.position = get_global_mouse_position()
	$Tweens.add_child(announcement_instance)
	announcement_instance.text = str("Randomized!")
	
	# Shuffle the alivebottles list to create a new shooting order
	
	_on_bottle_bottle_hit(bottle_obj)
	
	# Filter alivebottles to include only valid, active bottles
	alivebottles.shuffle()
	
	# Reassign the order numbers
	for i in range(alivebottles.size()):
		#print(i)
		var bottle = alivebottles[i]
		var new_order = next_bottle_to_shoot + i+1  # Start numbering from next_bottle_to_shoot so it doesnt start from one
		bottle.set("order", new_order)  # Set the new order for each bottle
		var label = bottle.get_node("Label")
		label.text = str(new_order)  # Update the displayed order on the bottle's label
	
	#curr_bottles += 1
	

func _on_shrink_bottle_hit(bottle) -> void:
	var announcement_instance = announcementscene.instantiate()
	announcement_instance.position = get_global_mouse_position()
	$Tweens.add_child(announcement_instance)
	announcement_instance.text = str("Shrink!")
	
	_on_bottle_bottle_hit(bottle)
	
	if shrink == false:
		shrink = true
		for i in range(alivebottles.size()):
			var bot = alivebottles[i]
			if bot and bot.is_inside_tree(): # Ensure the bottle is valid and still in the scene
				bot.scale *= .5
				bot.position += Vector2(0, 15)
	else:
		shrink = false
		for i in range(alivebottles.size()):
			var bot = alivebottles[i]
			if bot and bot.is_inside_tree():
				bot.scale /= .5
				bot.position += Vector2(0, -15)
