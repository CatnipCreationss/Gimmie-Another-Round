extends "res://scripts/bottle.gd"

func _ready() -> void:
	super._ready()

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if !Globals.game_paused:
		if event is InputEventMouseButton and event.pressed:
			# Check if this is the correct bottle to shoot\
			if order == get_parent().get_parent().get("next_bottle_to_shoot"):
				$HealthBar.value -= 1
			else:
				emit_signal("bottle_miss")
			#$HealthBar
			#print(get_parent().get_parent().get("next_bottle_to_shoot"))
			if $HealthBar.value <= 0:
				if type == bottle_type.normal and order == get_parent().get_parent().get("next_bottle_to_shoot"): # Goes to the parent node, the root/main scene. Checks if the bottle "order" is the scene "order" so ensure the right bottle is deleted and the others aren't
					#print("Correct bottle: " + str(order)) # Debugging
					get_parent().get_parent().set("next_bottle_to_shoot", order + 1)  # Increment the next bottle number pn the root node
					queue_free()  # Despawn the bottle
					
					emit_signal("bottle_hit") # This needs to be emitted at the end, so next round is correctly set up if this is the last bottle
				elif type == bottle_type.time_inc and order == get_parent().get_parent().get("next_bottle_to_shoot"):
					bottle_sprite.play("time", 15)
					emit_signal("time_inc")
					get_parent().get_parent().set("next_bottle_to_shoot", order + 1)
					#queue_free()  # Despawn the bottle
				elif type == bottle_type.combo and order == get_parent().get_parent().get("next_bottle_to_shoot"):
					bottle_sprite.play("combo", 15)
					emit_signal("combo")
					get_parent().get_parent().set("next_bottle_to_shoot", order + 1)
					#$BonusTimer.start()
					#queue_free()  # Despawn the bottle
				elif type == bottle_type.random and order == get_parent().get_parent().get("next_bottle_to_shoot"):
					bottle_sprite.play("random", 15)
					emit_signal("random")
					get_parent().get_parent().set("next_bottle_to_shoot", order + 1)
					#queue_free()
				elif type == bottle_type.shrink and order == get_parent().get_parent().get("next_bottle_to_shoot"):
					bottle_sprite.play("shrink", 15)
					emit_signal("shrink")
					get_parent().get_parent().set("next_bottle_to_shoot", order + 1)
					#queue_free()
				else:
					emit_signal("bottle_miss")
					#print("Wrong bottle: " + str(order)) # Debugging
