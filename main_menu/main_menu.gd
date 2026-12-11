extends Control

class_name MainMenu

@export var join_game_button: Button


func _ready() -> void:
	if not join_game_button:
		push_error("Porco dio")
	join_game_button.pressed.connect(_on_join_game_pressed)


func _on_join_game_pressed():
	if NetworkManager.join_game() != OK:
		print("Can't joing game")
	else:
		hide()
