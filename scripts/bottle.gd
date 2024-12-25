extends Area2D

class_name Bottle

enum bottle_type { normal, time_inc, shrink, random, combo } # bottle types, add more later on
@export var type := bottle_type.normal # Default type
@onready var bottle_sprite: AnimatedSprite2D = $AnimatedSprite2D

var SPEED = 50
var tmp = 0 # Debugging spawn locations
var order = 0  # Sets the order on which it has to get shot

@export var is_moving = false
var is_math = false
var has_health = false
var chaos = false



signal bottle_hit #Bottle hit signal
signal bottle_miss #Bottle hit signal

signal time_inc

signal combo
#signal combo_over

signal random

signal shrink

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if has_health == true:
		$HealthBar.value = 3
		$HealthBar.visible = true
		#$HealthBar.show_percentage = true
	else:
		$HealthBar.value = 1
		$HealthBar.visible = false
	match type:
		bottle_type.normal:
			bottle_sprite.play("default", 0)
			bottle_sprite.scale = Vector2(2,2)
		bottle_type.time_inc:
			bottle_sprite.play("time", 0) # 230 495 <- important
			#bottle_sprite.scale = Vector2(2,2)
		bottle_type.shrink:
			bottle_sprite.play("shrink", 0)
		bottle_type.combo:
			bottle_sprite.play("combo", 0)
			self.position.y += 5
		bottle_type.random:
			bottle_sprite.play("random", 0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_moving == true:
		var rand_speed = randf_range(0.8,1.2)
		global_position.x += SPEED*rand_speed*delta
	if bottle_sprite.is_playing() == false:
		queue_free()  # Despawn the bottle

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if !Globals.game_paused:
		if event is InputEventMouseButton and event.pressed and Input.is_action_pressed("MOUSE_BUTTON_LEFT"):
			# Check if this is the correct bottle to shoot\
			if order == get_parent().get_parent().get("next_bottle_to_shoot") or type != bottle_type.normal:
				$HealthBar.value -= 1
			else:
				emit_signal("bottle_miss")
			#$HealthBar
			#print(get_parent().get_parent().get("next_bottle_to_shoot"))
			if $HealthBar.value <= 0:
				if type == bottle_type.normal and order == get_parent().get_parent().get("next_bottle_to_shoot"): # Goes to the parent node, the root/main scene. Checks if the bottle "order" is the scene "order" so ensure the right bottle is deleted and the others aren't
					print("Correct bottle: " + str(order)) # Debugging
					get_parent().get_parent().set("next_bottle_to_shoot", order + 1)  # Increment the next bottle number pn the root node
					bottle_sprite.play("default", 15)
					#queue_free()  # Despawn the bottle
					
					emit_signal("bottle_hit") # This needs to be emitted at the end, so next round is correctly set up if this is the last bottle
				elif type == bottle_type.time_inc:
					#emit_signal("time_inc")
					bottle_sprite.play("time", 15)
					
					emit_signal("time_inc")
					
				elif type == bottle_type.combo:
					bottle_sprite.play("combo", 15)
					emit_signal("combo")
					
					
				elif type == bottle_type.random:
					bottle_sprite.play("random", 15)
					emit_signal("random")
					
				elif type == bottle_type.shrink:
					bottle_sprite.play("shrink", 15)
					emit_signal("shrink")
					
				else:
					emit_signal("bottle_miss")
					print("Wrong bottle: " + str(order)) # Debugging


func _on_area_entered(area: Area2D) -> void:
	if is_moving == true:
		#print(99)
		
		if area is Bottle_wall:
			SPEED = SPEED*-1
		
		if area is Bottle:
			SPEED = SPEED*-1


#func _on_bonus_timer_timeout() -> void:
	#emit_signal("combo_over")


func _on_area_exited(area: Area2D) -> void:
	pass # Replace with function body.
