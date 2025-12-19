extends Node

enum Games {
	MENU,
	HORSE_RACE,
	RULETTE_WHEEL,
}

# |====== VARIABLES ======|

var player_list = []
var current_game: Games


# |====== SIGNALS ======|
signal playerlist_changed
signal entering_game(game: Games)


# =======================
# |      FUNCTIONS      |
# =======================

func _ready() -> void:
	pass


func add_player(display_name: String) -> void:
	player_list.append({
		"name": display_name,
		"color": Color(randf(), randf(), randf()),
		"bankroll": 10
	})
	playerlist_changed.emit()


func load_game(game: Games) -> void:
	current_game = game
	entering_game.emit(game)