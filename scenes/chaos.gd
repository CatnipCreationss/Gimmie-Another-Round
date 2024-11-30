extends "res://scripts/root.gd"

#var bottlescene = preload("res://scenes/chaos_bottle.tscn")

func _ready():
	var chaos = true
	print(1)
	bottlescene = preload("res://scenes/chaos_bottle.tscn")
	#super() # I just want one change, this calls the rest of the function from the inherited script
	super._ready()
# Override the spawn_bottles method to spawn only bonus bottles.
func spawn_bottles(count):
	var totalspawn = leftspawn + centerspawn + rightspawn
	if round_number >= 16:
		totalspawn += topspawn
	if round_number >= 21:
		totalspawn += seatspawn

	# Iterate and spawn only bonus bottles
	for i in range(count):
		if totalspawn.size() == 0:
			return -1  # Stop if no more spawn points
		
		# Select a random bonus bottle type
		var bottle_type = Bottle.bottle_type.shrink
		match randi_range(1, 4): # if 4 nothing happens so the default is shrink to make it harder haha
			1:
				bottle_type = Bottle.bottle_type.time_inc
			2:
				bottle_type = Bottle.bottle_type.combo
			3:
				bottle_type = Bottle.bottle_type.random
		
		# Create a bottle instance with the selected type
		var bottle_instance = create_bottle_instance(totalspawn, bottle_type)
		$Bottles.add_child(bottle_instance)
		alivebottles.append(bottle_instance)
		var label = bottle_instance.get_node("Label")
		label.text = str(i + 1)
		bottle_instance.set("order", i + 1)
	# Log that only bonus bottles were spawned
	print("Spawned", count, "bonus bottles")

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
		alivebottles.append(bottle_instance)
	elif bottle_type == Bottle.bottle_type.combo:
		bottle_instance.connect("combo", _on_combo_bottle_hit.bind(bottle_instance))
		alivebottles.append(bottle_instance)
	elif bottle_type == Bottle.bottle_type.random:
		bottle_instance.connect("random", _on_random_bottle_hit.bind(bottle_instance))
		alivebottles.append(bottle_instance)
	elif bottle_type == Bottle.bottle_type.shrink:
		bottle_instance.connect("shrink", _on_shrink_bottle_hit.bind(bottle_instance))
		alivebottles.append(bottle_instance)
	
	return bottle_instance
func _on_bottle_bottle_hit(bottle_obj: Bottle) -> void:
	var score_to_add = $Score.update_score(hit_streak, multiplier_divisor, bonus_combo) # Score Update :0
	var score_instance = scorescene.instantiate()
	score_instance.position = get_global_mouse_position()
	$Tweens.add_child(score_instance)

	if bottle_obj.type == Bottle.bottle_type.combo:
		sound_controller.play_sound("combo_bottle")
	elif bottle_obj.type == Bottle.bottle_type.time_inc:
		sound_controller.play_sound("bonus_time")
	else:
		sound_controller.play_sound("break_bottle")
		
	score_current_time_on_screen = 0
	score_instance.text = "+" + str(score_to_add)
	
	# Handle bottle state updates
	curr_bottles -= 1
	clicks += 1
	hit_streak += 1
	alivebottles.remove_at(0)
