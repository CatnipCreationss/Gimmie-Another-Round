extends Timer
#class_name bonusTimer

#get_node("..")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_timeout(bonus_combo: int) -> void:
	bonus_combo = 1 # Replace with function body.
