extends Node2D
class_name MainMenu

@onready var button_sound_player = $ButtonSound
@onready var name_field = $UI/NameField

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	# Setup mouse cursor (if this is gonna be the case across multiple scenes, might want to create base scene that sets this up once...)
	var custom_cursor = load("res://assets/target.png") # ^ or a class might work
	var mouse = Vector2(32, 32)
	Input.set_custom_mouse_cursor(custom_cursor, Input.CURSOR_ARROW, mouse)
	
	
	# Restore the last used player name and populate it in the name entry box if it was set
	if (Globals.player_name == name_field.placeholder_text):
		name_field.text = ""
	else:
		name_field.text = Globals.player_name
		


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

# Go to credits
func _on_credits_button_pressed() -> void:
	# Hide mainscreen elements
	get_tree().current_scene.get_node("Graphics").hide()
	get_tree().current_scene.get_node("UI").hide()
	
	# Show credits elements
	get_tree().current_scene.get_node("Credits").show()
	get_tree().current_scene.get_node("BackBoard").show()
	
	# Fill the rich text label for the credits
	_write_credits_text()
	
	button_sound_player.play()
	

func _on_credits_button_mouse_entered() -> void:
	_enter_label($UI/CreditsButton/Label)


func _on_credits_button_mouse_exited() -> void:
	_exit_label($UI/CreditsButton/Label)
	
	
# Go to main menu	
func _on_main_menu_return_pressed() -> void:
	# Show mainscreen elements
	get_tree().current_scene.get_node("Graphics").show()
	get_tree().current_scene.get_node("UI").show()
	
	# Hide credits elements (or instructions)
	get_tree().current_scene.get_node("Credits").hide()
	get_tree().current_scene.get_node("BackBoard").hide()
	get_tree().current_scene.get_node("Instructions").hide()
	get_tree().current_scene.get_node("BackBoard").hide()
	
	button_sound_player.play()
	
	
func _on_main_menu_return_mouse_entered() -> void:
	_enter_label($Credits/MainMenuReturn/Label)


func _on_main_menu_return_mouse_exited() -> void:
	_exit_label($Credits/MainMenuReturn/Label)
	
	
func _on_instructions_button_pressed() -> void:
	# Hide mainscreen elements
	get_tree().current_scene.get_node("Graphics").hide()
	get_tree().current_scene.get_node("UI").hide()
	
	# Show instruction elements
	get_tree().current_scene.get_node("Instructions").show()
	get_tree().current_scene.get_node("BackBoard").show()
	
	# Fill the rich text label for the instructions
	_write_instructions_text()
	
	button_sound_player.play()
	
	
func _on_instructions_button_mouse_entered() -> void:
	_enter_label($UI/InstructionsButton/Label)


func _on_instructions_button_mouse_exited() -> void:
	_exit_label($UI/InstructionsButton/Label)


# On mouse hover style for label buttons
func _enter_label(lb: Label) -> void:
	lb.label_settings.font_color = Color("FFA000")
	
# On mouse exit style for label buttons
func _exit_label(lb: Label) -> void:
	lb.label_settings.font_color = Color.WHITE
	
	
func _write_credits_text() -> void:
	var credit_text_dest = $Credits/CreditsText/RichTextLabel
	var credit_text = ""
	
	# Build up the string
	credit_text += "This game is proudly created and brought to you by:\n\n"
	credit_text += "[font_size=39][color=black]CATNIP CREATIONS[/color][/font_size]\n"
	credit_text += "[font_size=18][color=black]Dawson Epp\nMariana Hans\nElaine Nguyen\nKate Wright\n\n[/color][/font_size]"
	credit_text += "[font_size=12][color=black]Created as part of CMPT 306 at the University of Saskatchewan.[/color][/font_size]"
	
	credit_text = "[center]" + credit_text + "[/center]"
	credit_text_dest.parse_bbcode(credit_text)


func _write_instructions_text() -> void:
	var credit_text_dest = $Instructions/InstructionText/RichTextLabel
	var credit_text = ""
	
	# Build up the string
	credit_text += "[font_size=15][color=#ffa000]STEP 1:[/color] Shoot bottles onscreen in INCREASING numerical order.[/font_size]\n"
	credit_text += "[font_size=12][color=black]Drag and click the mouse to aim and shoot. Each bottle is labeled with a number.[/color][/font_size]\n\n\n"
	credit_text += "[font_size=15][color=#ffa000]STEP 2:[/color] Shoot ALL the numbered bottles on screen to complete a round.[/font_size]\n"
	credit_text += "[font_size=12][color=black]You have unlimited ammo, but be careful - you're running on the clock and missed shots deduct from your remaining time![/color][/font_size]\n\n\n"
	credit_text += "[font_size=15][color=#ffa000]STEP 3:[/color] Complete as many rounds as possible to rack up the highest score![/font_size]\n"
	credit_text += "[font_size=12][color=black]The difficuty gets harder the further you go. Oh, and be on the look out for special bottles![/color][/font_size]\n\n\n"
	
	credit_text_dest.parse_bbcode(credit_text)


func _on_play_button_pressed() -> void:
	# Set the player name to be passed to other scenes through Globals
	if (name_field.text == ""):
		Globals.set_player_name(name_field.placeholder_text)
	else:
		Globals.set_player_name(name_field.text)
		
	button_sound_player.play()
