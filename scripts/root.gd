extends Node2D

var path := "user://game-stats.json"

var bottlescene = preload("res://scenes/bottle.tscn")

var scorescene = preload("res://scenes/score.tscn")
var announcementscene = preload("res://scenes/bottle_announcement.tscn")
@export var gameStatsScene : PackedScene

#var bonusTimer = bonusTimer.new()

var bullet_hole_scene = preload("res://scenes/bullethole.tscn")
@onready var sound_controller = $SoundEffects
@onready var shoot_particles = $ShootParticles

@onready var on_click_score = $on_click_score

# Spawns
var leftspawn = []
var centerspawn = []
var rightspawn = []
var seatspawn = []
var topspawn = []

var alivebottles = []
var bonusbottles = []

var next_bottle_to_shoot = 1 # For the shooitng order system
var bonus_combo = false
var multiplier_divisor = 10 #how many to shoot until next score multiplier increase
var score_time_on_screen = 15
var score_current_time_on_screen = score_time_on_screen
var num_bottles = 5 # How many bottles to spawn
var curr_bottles = 0 #How many bottles currently in the scene
var round_transition = false
var shrink = false

# For stats and streaks
var clicks = float()
var round_number = 1
var hit_streak = 0
var max_streak = 0
var accuracy = float()
var misses = float()

var game_start_time : float = 0.0
var game_end_time : float = 0.0

var game_paused = false
var game_mode = Globals.game_mode

func _ready():
	var custom_cursor = load("res://assets/target.png") # Variable for the mouse image
	var mouse = Vector2(32, 32)  # This centers the target, might wanna make it smaller.... I already shrunk it from 494x494 to 64x64 oop sorry Kate
	Input.set_custom_mouse_cursor(custom_cursor, Input.CURSOR_ARROW, mouse)
	initialize_spawn_points()
	spawn_bottles(num_bottles)
	
	# Must reload the scene in case it was previously unloaded (in which it would have no children)
	gameStatsScene = load("res://scenes/gameStats.tscn")
	
	# Test playername set
	print("Player Name: " + Globals.player_name)
	game_start_time = Time.get_ticks_msec()
	
	update_music_state()

# Organize spawn points!
func initialize_spawn_points():
	leftspawn = get_spawn_markers("left", ["markerL11", "markerL12", "markerL13", "markerL21", "markerL22", "markerL23", "markerL31", "markerL32", "markerL33"])
	centerspawn = get_spawn_markers("centre", ["markerC11", "markerC12", "markerC13", "markerC14", "markerC21", "markerC22", "markerC23", "markerC24", "markerC31", "markerC32", "markerC33", "markerC34"])
	rightspawn = get_spawn_markers("right", ["markerR11", "markerR12", "markerR13", "markerR21", "markerR22", "markerR23", "markerR31", "markerR32", "markerR33"])
	seatspawn = get_spawn_markers("seats", ["markerS", "markerS1", "markerS2", "markerS3"])
	topspawn = get_spawn_markers("top", ["markerT1", "markerT2", "markerT3", "markerT4", "markerT5", "markerT6", "markerT7", "markerT8", "markerT9", "markerT10"])

func get_spawn_markers(group: String, marker_names: Array) -> Array:
	var markers = []
	for marker in marker_names:
		markers.append($spawnpoints.get_node(group + "/" + marker))
	return markers

func update_music_state():
	if Globals.music_on:
		$BGMusic.volume_db = -2
	else:
		$BGMusic.volume_db = -80
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if hit_streak > max_streak:
		max_streak = hit_streak
	if clicks > 0: # I am scared of dividing 0 by 0 and do not want to test it
		accuracy = float((clicks-misses)/clicks)
		
	if score_current_time_on_screen >= 0 and score_current_time_on_screen < score_time_on_screen:
		on_click_score.visible = true
		score_current_time_on_screen += 1
	else:
		on_click_score.visible = false
		
	_update_streak_on_screen()
	_update_multiplier_on_screen()
	update_music_state()
	#print(clicks)
	#print(max_streak)
	#print(hit_streak)

func spawn_bottles(count):
	var totalspawn = leftspawn + centerspawn + rightspawn
	if round_number >= 16:
		totalspawn += topspawn
	if round_number >= 21:
		totalspawn += seatspawn
	if round_number % 5 == 0:
		num_bottles += 1
		Globals.update_number_of_bottles(num_bottles)
		count += 1 
	
	#if round_number % 3 == 0:
	$TimerBar.increase_difficulty(round_number) 
		
	var bonus = randi_range(0,4)
	if round_number >= 5:
		if bonus == 1: # SPAWN RANDOM BOTTLES
			var bottle_instance = create_bottle_instance(totalspawn, Bottle.bottle_type.random)
			$Bottles.add_child(bottle_instance)
			
			var label = bottle_instance.get_node("Label")
			#label.text = str("Random")
			label.text = str("?")
		elif bonus == 2: # SPAWN TIME BOTTLE
			var bottle_instance = create_bottle_instance(totalspawn, Bottle.bottle_type.time_inc)
			$Bottles.add_child(bottle_instance)
			var label = bottle_instance.get_node("Label")
			#label.text = str("Time")
			label.text = str("?")
		elif bonus == 3: # SPAWN COMBO BOTTLE
			var bottle_instance = create_bottle_instance(totalspawn, Bottle.bottle_type.combo)
			$Bottles.add_child(bottle_instance)
			var label = bottle_instance.get_node("Label")
			#label.text = str("combo")
			label.text = str("?")
		elif bonus == 4: # SPAWN COMBO BOTTLE
			var bottle_instance = create_bottle_instance(totalspawn, Bottle.bottle_type.shrink)
			$Bottles.add_child(bottle_instance)
			var label = bottle_instance.get_node("Label")
			#label.text = str("combo")
			label.text = str("?")
	
	for i in range(count):
		if totalspawn.size() == 0:
			return -1  # Stop if no more spawn points
		
		var bottle_type = Bottle.bottle_type.normal
		var bottle_instance = create_bottle_instance(totalspawn, bottle_type)
		if round_number >= 7 and randi_range(0, 4) == 0:
			bottle_instance.is_moving = true
		if round_number >= 10 and randi_range(0, 4) == 0:
			bottle_instance.has_health = true
		if round_number >= 13 and randi_range(0, 4) == 0:
			bottle_instance.is_math = true

		
		var label = bottle_instance.get_node("Label")
		label.text = str(i + 1)
		bottle_instance.set("order", i + 1)
		
		if bottle_instance.is_math:
			var curr_num = int(label.text)
			var random_num = randi_range(1, int(label.text))
			label.text = (str(curr_num-random_num) + " + " + str(random_num))
		
		$Bottles.add_child(bottle_instance)
		#$Tweens.add_child(bottle_instance)
		curr_bottles += 1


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
		bonusbottles.append(bottle_instance)
	elif bottle_type == Bottle.bottle_type.combo:
		bottle_instance.connect("combo", _on_combo_bottle_hit.bind(bottle_instance))
		bonusbottles.append(bottle_instance)
	elif bottle_type == Bottle.bottle_type.random:
		bottle_instance.connect("random", _on_random_bottle_hit.bind(bottle_instance))
		bonusbottles.append(bottle_instance)
	elif bottle_type == Bottle.bottle_type.shrink:
		bottle_instance.connect("shrink", _on_shrink_bottle_hit.bind(bottle_instance))
		bonusbottles.append(bottle_instance)
	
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
	
	
	# If no bottles left, start new round
	if curr_bottles == 0 and bottle_obj.chaos == false:
		for bottle in bonusbottles:
			bonusbottles.erase(bottle)
			bottle.queue_free()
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
	curr_bottles += 1 # neutralizes the extra bottleness
	bonusbottles.remove_at(0)
	_on_bottle_bottle_hit(bottle)

func _on_combo_bottle_hit(bottle):
	var announcement_instance = announcementscene.instantiate()
	announcement_instance.position = get_global_mouse_position()
	$Tweens.add_child(announcement_instance)
	announcement_instance.text = str("+Combo")
	
	curr_bottles += 1 # neutralizes the extra bottleness
	$BonusTimer.start()
	$ScoreMultiplier/Label.set("theme_override_colors/font_color", Color.AQUA)
	bonusbottles.remove_at(0)
	_on_bottle_bottle_hit(bottle)
	bonus_combo = true
	
func _on_bonus_timer_timeout() -> void:
	bonus_combo = false # Replace with function body.
	$ScoreMultiplier/Label.set("theme_override_colors/font_color", Color.WHITE)
#func _combo_over():
	#bonus_combo = false

func _on_random_bottle_hit(bottle_obj):
	
	var announcement_instance = announcementscene.instantiate()
	announcement_instance.position = get_global_mouse_position()
	$Tweens.add_child(announcement_instance)
	announcement_instance.text = str("Randomized!")
	
	# Shuffle the alivebottles list to create a new shooting order
	alivebottles.shuffle()
	
	# Reassign the order numbers
	for i in range(alivebottles.size()):
		var bottle = alivebottles[i]
		var new_order = next_bottle_to_shoot + i  # Start numbering from next_bottle_to_shoot so it doesnt start from one
		bottle.set("order", new_order)  # Set the new order for each bottle
		var label = bottle.get_node("Label")
		label.text = str(new_order)  # Update the displayed order on the bottle's label
	
	curr_bottles += 1
	bonusbottles.remove_at(0)
	_on_bottle_bottle_hit(bottle_obj)

func _on_shrink_bottle_hit(bottle) -> void:
	var announcement_instance = announcementscene.instantiate()
	announcement_instance.position = get_global_mouse_position()
	$Tweens.add_child(announcement_instance)
	announcement_instance.text = str("Shrink!")
	
	for bot in alivebottles:
		bot.scale *= .5
		bot.position -= Vector2(0,-19)
	for bot in bonusbottles:
		bot.scale *= .5
		bot.position -= Vector2(0,-19)
	
	
	curr_bottles += 1 # neutralizes the extra bottleness
	bonusbottles.remove_at(0)
	_on_bottle_bottle_hit(bottle)

func _on_bottle_bottle_miss() -> void:
	
	if !Globals.game_paused:
		score_current_time_on_screen = 0
		var score_instance = scorescene.instantiate()
		score_instance.position = get_global_mouse_position()
		$Tweens.add_child(score_instance)
		score_instance.text = str("-time") 
		#on_click_score.position = get_global_mouse_position()
		
		$TimerBar.decrease_missed_bottle_time() 
		hit_streak = 0
		clicks += 1
		misses += 1
		
		_spawn_bullet_hole()
		sound_controller.play_sound("gunshot")
		_emit_shoot_particles()
	
var stop_pos := 0.0
func _spawn_new_round() -> void:
	shrink = false
	#Round Transition!!
	
	$BonusTimer.stop()
	$BonusTimer.wait_time = 5
	_on_bonus_timer_timeout()
	
	
	
	$GimmeAnotherRoundDisplay/RoundFX.play_sound() 
	$GimmeAnotherRoundDisplay.visible = true
	$TimerBar.stop_timer()
	await get_tree().create_timer(0.8).timeout
	$GimmeAnotherRoundDisplay.visible = false
	
	round_number += 1 # This being before makes the variables make more sense
	# Reset round variables
	next_bottle_to_shoot = 1
	#round_number += 1
	$Round/Label.text = "Round " + str(round_number)
	spawn_bottles(num_bottles)
	$TimerBar.restart_timer()
	# Restart timer
	_clear_bullet_holes()
	
	if round_number % 2 == 0:
		$BGMusic.pitch_scale += 0.025

func miss_bottle(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and Input.is_action_pressed("MOUSE_BUTTON_LEFT"):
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
	
	#Saves current game stats and checks if we beat our prev score. If we did it updates our best game stats.
	#File is saved in user folder. To find it follow Project->Open user data folder
	var game_mode = Globals.GameModes.keys()[Globals.game_mode]
	
	var current_game_stats = {
		"Score" : int($Score/Label.text),
		"Total Clicks" : clicks,
		"Total Rounds" : round_number,
		"Highest Streak" : hit_streak,
		"Accuracy %" : accuracy,
		"Total Misses" : misses
	} 
	
	var game_mode_stats = {
		"Last Game" : current_game_stats,
		"Best Game" : current_game_stats
	}
	
	var game_stats = {}
	
	if Globals.game_mode == Globals.GameModes.NORMAL:
		game_stats["NORMAL"] = game_mode_stats
	else:
		game_stats["CHAOS"] = game_mode_stats
	
	
	var file = FileAccess.open(path, FileAccess.READ)
	#if file exists and has data in it, read existing stats and store them in game_stats
	print( game_stats[game_mode].size())
	if file != null and file.get_as_text() != "":
		game_stats = JSON.parse_string(file.get_as_text())
		if game_mode not in game_stats.keys():
			game_stats[game_mode] = game_mode_stats
		else:
			#update Best Game stats if the score is higher
			if game_stats[game_mode]["Best Game"]["Score"] < current_game_stats["Score"]:
				game_stats[game_mode]["Best Game"] = current_game_stats
			game_stats[game_mode]["Last Game"] = current_game_stats

	#We open the file in WRITE mode (we will overwrite)
	file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(game_stats))
	file.close()
	
func save_to_leaderboard():
	var leaderboard_path := ""
	
	if game_mode == Globals.GameModes.NORMAL:
		leaderboard_path = "user://normal_leaderboard.json"
	elif game_mode == Globals.GameModes.CHAOS:
		leaderboard_path = "user://chaos_leaderboard.json"
		
	var final_score := int($Score/Label.text)
	var player_info= {
		"Name" : Globals.player_name,
		"Score" : final_score,
		"Time" : (game_end_time - game_start_time)/1000, #in seconds
		"Accuracy %" : accuracy,
		"Total Rounds" : round_number
	} 
	
	var leaderboard = []
	var file = FileAccess.open(leaderboard_path, FileAccess.READ)

	#if file exists and has data in it, read existing leaderboard
	if file != null:
		if file.get_as_text() != "":
			leaderboard = JSON.parse_string(file.get_as_text())
	
	# Use below code chunk instead of line 380 if want leaderboard to use UNIQUE players
	#######################################################################
	##if player already exists, check if we have to update their info
	#var updated := false
	#for i in range(len(leaderboard)):
		#if leaderboard[i]["Name"] == Globals.player_name:
			#if leaderboard[i]["Score"] < final_score:
				#leaderboard.remove_at(i)
				#leaderboard.insert(i,player_info)
			#updated = true
			#break
	##if this is a new player we add it to the end of leaderboard
	#if not updated:
		#leaderboard.append(player_info)
	#######################################################################
		
	leaderboard.append(player_info)
	
	#sort the leaderboard by score
	leaderboard.sort_custom(_compare_scores)
	
	# Only store the top 10 names to save on memory!
	if leaderboard.size() > 10:
		leaderboard.remove_at(10) # remove the 11th item
	
	print("\nLEADERBOARD\n",leaderboard)
	print("Leaderboard size: " + str(leaderboard.size()))
	
	file = FileAccess.open(leaderboard_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(leaderboard))
	file.close()

#helper function to compare scores (tbt to cmpt280 <3)
func _compare_scores(player1, player2):
	return player1["Score"] > player2["Score"]
	
func _on_timer_bar_game_over() -> void:
	$BGMusic.volume_db *= 1.5
	sound_controller.play_sound("game_over")
	game_end_time = Time.get_ticks_msec()
	save_to_file()
	save_to_leaderboard()
	print("game_over")
	print()
	
	# Display Time's Up before transition to stats page
	$TimeUpDisplay.visible = true
	await get_tree().create_timer(2.5).timeout
	
	get_tree().change_scene_to_packed(gameStatsScene)
	

func _spawn_bullet_hole() -> void: 
	var bullethole = bullet_hole_scene.instantiate()
	bullethole.position = get_global_mouse_position()
	$BulletHoles.add_child(bullethole)
	
func _clear_bullet_holes() -> void:
	for bullethole in $BulletHoles.get_children():
		bullethole.queue_free()

func _update_streak_on_screen() -> void:
	$Streak/Label.text = "Streak: "+str(hit_streak)
	
func _update_multiplier_on_screen() -> void:
	var multiplier = floor(hit_streak/multiplier_divisor) + 1
	
	if bonus_combo:
		multiplier = multiplier * 2
	$ScoreMultiplier/Label.text = "x"+str(multiplier)

#menu things

func _on_options_menu_button_button_down() -> void:
	$SoundEffects.play_sound("click")
	$OptionsMenu.visible = true
	$TimerBar.stop_time = true
	Globals.game_paused = true

func _on_options_menu_resume_game() -> void:
	$OptionsMenu.visible = false
	$TimerBar.stop_time = false
	Globals.game_paused = false

func _on_options_menu_check_music() -> void:
	update_music_state()
			
func _emit_shoot_particles() -> void:
		shoot_particles.global_position = get_global_mouse_position()
		shoot_particles.restart()

func _on_options_menu_check_sound() -> void:
	AudioServer.set_bus_mute(Globals.sound_bus, not AudioServer.is_bus_mute(Globals.sound_bus)) 
	
func _unhandled_input(event: InputEvent):
	if event is InputEventMouseButton:  # Ensure it's a button event
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			return
	# Process other inputs here

	# Process other inputs here



func _on_area_2d_area_exited(area: Area2D) -> void:
	if area is Bottle and (area.position.x < 90 or area.position.x > 1200):
			_on_bottle_bottle_hit(area)
