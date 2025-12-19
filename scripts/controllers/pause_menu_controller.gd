extends Control


@onready var main_menu_btn: Button = $ButonContainer/MainMenuBtn


func _ready() -> void:
	main_menu_btn.pressed.connect(_on_main_menu_btn_pressed)

	visible = false


func _process(delta: float) -> void:
	if Input.is_action_just_released("pause"):
		_toggle_menu()


func _toggle_menu() -> void:
	if visible:
		visible = false
	else:
		visible = true


func _on_main_menu_btn_pressed() -> void:
	GameManager.load_game(GameManager.Games.MENU)