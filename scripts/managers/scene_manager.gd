extends Node

const MAIN_MENU_SCENE = "res://scenes/main_menu.tscn"
const HORSE_RACE_SCENE = "res://scenes/horse_race.tscn"
const RULETTE_WHEEL_SCENE = "res://scenes/rulette_wheel.tscn"


# @onready var GM := GameManager

# |====== VARIABLES ======|

var current_scene: Node


# =========================
# |       FUNCTIONS       |
# =========================

func _ready() -> void:
	GameManager.entering_game.connect(_on_entering_game)
	change_scene(MAIN_MENU_SCENE)


func change_scene(next_scene: String) -> void:
	if current_scene:
		current_scene.queue_free()
	
	if next_scene == "":
		return

	var scene = load(next_scene)
	var instance = scene.instantiate()
	current_scene = instance
	add_child(instance)


func _on_entering_game(game: GameManager.Games) -> void:
	match game:
		GameManager.Games.MENU:
			change_scene(MAIN_MENU_SCENE)

		GameManager.Games.HORSE_RACE:
			change_scene(HORSE_RACE_SCENE)
		
		GameManager.Games.RULETTE_WHEEL:
			change_scene(RULETTE_WHEEL_SCENE)