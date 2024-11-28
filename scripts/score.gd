extends Node2D
var multiplier_divisor = 5 #how many to shoot until next score multiplier increase
var current_score := 0
var score_value := 10 #how many points you get per bottle
@onready var label := $Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	label.text = str(current_score)

func update_score(streak, bonus: bool) -> int:
	var score_to_add = score_value
	if bonus == true:
		score_to_add *= 2
	if streak >= 10: # This conditional is kinda useless rn, but later on I assume we will want to control the streak point combination further
		score_to_add = score_value*(floor(streak/multiplier_divisor))
	current_score += score_to_add
	return score_to_add
