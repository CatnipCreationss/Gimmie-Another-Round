extends Label
var time = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	self.scale += Vector2(delta, delta)*10
	time += delta
	#print(time)
	if time >= 0.5:
		self.queue_free()
