extends ItemList


func _ready() -> void:
	GameManager.playerlist_changed.connect(_on_player_list_changed)
	refresh_player_list()


func refresh_player_list() -> void:
	clear()
	for player in GameManager.player_list:
		add_item(player["name"])


func _on_player_list_changed() -> void:
	refresh_player_list()
	