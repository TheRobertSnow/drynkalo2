extends Node

@onready var horse_race_btn: Button = $MenuButtonContainer/HorseRaceBtn
@onready var quit_btn: Button = $MenuButtonContainer/QuitBtn
@onready var add_player_btn: Button = $PlayerForm/AddPlayerBtn
@onready var text_input: TextEdit = $PlayerForm/TextEdit
@onready var spin_the_wheel_btn: Button = $MenuButtonContainer/SpinTheWheelBtn


func _ready() -> void:
	quit_btn.pressed.connect(_on_quit_btn_pressed)
	add_player_btn.pressed.connect(_on_add_player_btn_pressed)
	horse_race_btn.pressed.connect(_on_horse_race_btn_pressed)
	spin_the_wheel_btn.pressed.connect(_on_spin_the_wheel_btn_pressed)


func _on_quit_btn_pressed() -> void:
	get_tree().quit()


func _on_add_player_btn_pressed() -> void:
	var player_name = text_input.text
	GameManager.add_player(player_name)
	text_input.clear()


func _on_horse_race_btn_pressed() -> void:
	GameManager.load_game(GameManager.Games.HORSE_RACE)


func _on_spin_the_wheel_btn_pressed() -> void:
	GameManager.load_game(GameManager.Games.RULETTE_WHEEL)