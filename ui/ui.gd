extends CanvasLayer

@export var main_menu: PackedScene

var main_menu_instance: MainMenu = null


func _ready() -> void:
	main_menu_instance = main_menu.instantiate() as MainMenu
	add_child(main_menu_instance)


func open_main_menu():
	if main_menu_instance:
		main_menu_instance.show()
