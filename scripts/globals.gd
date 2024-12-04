extends Node

var player_name = ""
var number_of_bottles := 5
var game_paused = false

var music_on := true
var sound_on := true
var sound_bus := AudioServer.get_bus_index("Sound")

enum GameModes {NORMAL, CHAOS, ZEN}
var game_mode := GameModes.NORMAL

func set_player_name(name: String):
	player_name = name

func update_number_of_bottles(n: int):
	number_of_bottles = n
	
