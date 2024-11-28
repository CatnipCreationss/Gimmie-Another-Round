extends Node2D

var settings = preload("res://assets/title_label.tres")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$ColorRect/Label.label_settings = settings # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
