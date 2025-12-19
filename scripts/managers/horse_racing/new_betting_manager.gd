extends Control
class_name NewBettingManager

signal betting_finished

@export var horse_list_container: VBoxContainer
@export var player_list_container: HBoxContainer
@export var bet_panel_name_label: Label
@export var bet_panel_horse_label: Label
@export var bet_panel_stake_label: Label

var horses: Array[Node] = []
var odds: Array[Dictionary] = []
var bets_by_player: Array[Bet] = []

var current_player_index: int = 0
var current_player_horse: int = 1
var current_player_stake: int = 1

var betting_active: bool = false

func _ready() -> void:
	_populate_player_list()

func _populate_player_list() -> void:
	for player in GameManager.player_list:
		var label = Label.new()
		label.text = player["name"]
		player_list_container.add_child(label)

func _populate_horse_list() -> void:
	var children = horse_list_container.get_children()
	for child in children:
		child.queue_free()
	
	for horse in horses:
		var box = HBoxContainer.new()
		box.set("theme_override_constants/separation", 10)
		var icon = TextureRect.new()
		icon.size = Vector2(32, 32)
		icon.texture = horse.horse_texture
		var label = Label.new()
		var win_odds: float
		for i in odds:
			if i["id"] == horse.horse_id:
				win_odds = i["implied_prob"]
		label.text = horse.horse_name + " | " + str(win_odds)
		horse_list_container.add_child(box)
		box.add_child(icon)
		box.add_child(label)


# |====== BET PANEL ======|

func _update_horse_label() -> void:
	for horse in horses:
		if horse.horse_id == current_player_horse:
			bet_panel_horse_label.text = horse.horse_name
			return

func _update_stake_label() -> void:
	bet_panel_stake_label.text = str(current_player_stake) + " sips"

func _advance_to_next_player() -> void:
	if current_player_index == (GameManager.player_list.size() - 1):
		betting_active = false
		betting_finished.emit()
	else:
		current_player_index += 1
		_begin_player_bet()

func _confirm_current_bet() -> void:
	var bet: Bet = Bet.new()
	bet.player_id = current_player_index
	bet.horse = current_player_horse
	bet.stake_sips = current_player_stake
	bet.bet_type = "WIN"
	
	bets_by_player.append(bet)

	_advance_to_next_player()

func _begin_player_bet() -> void:
	bet_panel_name_label.text = GameManager.player_list[current_player_index]["name"] + ", make your bet!"
	current_player_horse = 1
	_update_horse_label()



# |====== INPUT ======|

func _unhandled_input(event: InputEvent) -> void:
	if not betting_active:
		return
	if current_player_index < 0:
		return
	if event.is_action_pressed("ui_accept"):
		_confirm_current_bet()
	elif event.is_action_pressed("ui_cancel"):
		pass
	elif event.is_action_pressed("ui_left"):
		_change_stake(-1)
	elif event.is_action_pressed("ui_right"):
		_change_stake(1)
	elif event.is_action_pressed("ui_up"):
		_change_horse(1)
	elif event.is_action_pressed("ui_down"):
		_change_horse(-1)

func _change_horse(dir: int) -> void:
	current_player_horse += dir
	if current_player_horse < 1:
		current_player_horse = 5
	elif current_player_horse > 5:
		current_player_horse = 1
	_update_horse_label()

func _change_stake(dir: int) -> void:
	current_player_stake += dir
	if current_player_stake < 1:
		current_player_stake = 3
	elif current_player_stake > 3:
		current_player_stake = 1
	_update_stake_label()

# |====== PUBLIC ======|

func start_betting_round(horse_list: Array[Node], odds_list: Array[Dictionary]) -> void:
	horses = horse_list
	odds = odds_list
	betting_active = true
	visible = true
	bet_panel_name_label.text = GameManager.player_list[0]["name"] + ", make your bet!"
	_update_horse_label()
	_update_stake_label()
	_populate_horse_list()
