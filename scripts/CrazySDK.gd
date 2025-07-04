extends Node

var SDK = null



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not OS.has_feature("crazygames"): return
	var window = JavaScriptBridge.get_interface("window")
	SDK = window.CrazyGames.SDK
	#var adStartedCallback = JavaScriptBridge.create_callback(adStarted)
	#var adErrorCallback = JavaScriptBridge.create_callback(adError)
	#var adFinishedCallback = JavaScriptBridge.create_callback(adFinished)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
