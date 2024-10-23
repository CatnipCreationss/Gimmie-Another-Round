extends Node2D
var bottle_amount = 5
var current_score := 0
var score_value := 10 #how many points you get per bottle
@onready var label := $Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	label.text = str(current_score)

func update_score(streak) -> void:
	if streak >= bottle_amount: # This conditional is kinda useless rn, but later on I assume we will want to control the streak point combination further
		current_score += score_value*(floor(streak/bottle_amount)) # Rounds down to the nearest int
	else:
		current_score += score_value
