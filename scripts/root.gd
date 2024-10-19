extends Node2D
var bottlescene = preload("res://scenes/bottle.tscn")

var leftspawn = []
var centerspawn = []
var rightspawn = []

var num_bottles = 10


func _ready():
	var custom_cursor = load("res://assets/target.PNG") # Variable for the mouse image
	var hotspot = Vector2(32, 32)  # This centers the target, might wanna make it smaller....
	Input.set_custom_mouse_cursor(custom_cursor, Input.CURSOR_ARROW, hotspot)
	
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
	pass

func spawn_bottles(count):
	var totalspawn = leftspawn + centerspawn + rightspawn  # Combine all areas

	for i in range(count):
		if totalspawn.size() == 0:
			return  -1 # Stop if there are no more spawn points available
		
		var bottle_instance = bottlescene.instantiate()  # Create a bottle instance
		var random_index = randi_range(0, totalspawn.size()-1)  # Get a random spawn point
		#print(totalspawn.size())
		var spawn_position = totalspawn[random_index].global_position  # Get position of the random marker
		bottle_instance.position = spawn_position  # Set the bottle's position
		#print(bottle_instance.position)
		add_child(bottle_instance)  # Add the bottle to the scene
		
		totalspawn.remove_at(random_index) #Apparently they use erase and not remove in Godot
		#print(random_index)
		#print(totalspawn)
