extends Control
class_name BettingManager

signal betting_finished(bets: Array) # each bet is { player_index, horse_index, bet_type, stake }

enum BetType { WIN, PLACE, SHOW }
enum UIState { SELECT_TYPE, SELECT_HORSE, SELECT_STAKE }

# Data
var players: Array = []  # Array[Dictionary]
var horses: Array = []   # Array[Dictionary]

# Internal state
var _current_player_index: int = -1
var _ui_state: UIState = UIState.SELECT_TYPE
var _selected_bet_type: BetType = BetType.WIN
var _selected_horse_index: int = 0
var _selected_stake: int = 1
var _bets_by_player: Dictionary = {}   # player_index -> bet dict
var _betting_active: bool = false

# UI refs
@onready var horses_panel: VBoxContainer    = $HorsesPanel
@onready var bet_panel: VBoxContainer       = $BetPanel
@onready var player_strip: HBoxContainer    = $PlayerStrip

@onready var player_name_label: Label       = $BetPanel/PlayerHeader/PlayerName
@onready var player_bankroll_label: Label   = $BetPanel/PlayerHeader/PlayerBankroll

@onready var bet_type_selector: HBoxContainer     = $BetPanel/BetTypeSelector
@onready var horse_selector: VBoxContainer        = $BetPanel/HorseSelector
@onready var selected_horse_label: Label          = $BetPanel/HorseSelector/SelectedHorseLabel
@onready var stake_label: Label                   = $BetPanel/StakeSelector/StakeLabel
@onready var confirm_hint_label: Label            = $BetPanel/ConfirmRow/ConfirmHintLabel

var _horse_rows: Array = []
var _player_chips: Array = []

func _ready() -> void:
	_horse_rows = horses_panel.get_children()
	_player_chips = player_strip.get_children()
	_betting_active = false
	confirm_hint_label.text = "Enter: Confirm | Esc: Skip | ←/→: Type/Stake | ↑/↓: Horse"

	start_betting_round(GameManager.player_list, [])


# ---- Public API --------------------------------------------------------------

func start_betting_round(players_data: Array, horses_data: Array) -> void:
	players = players_data
	horses = horses_data
	_bets_by_player.clear()
	_current_player_index = -1
	_betting_active = true

	_populate_horses_panel()
	_populate_player_strip()

	_advance_to_next_player()


# ---- Populate UI -------------------------------------------------------------

func _populate_horses_panel() -> void:
	for i in range(_horse_rows.size()):
		var row = _horse_rows[i]
		if i >= horses.size():
			row.visible = false
			continue

		row.visible = true
		var horse: Dictionary = horses[i]

		var p_name = horse.get("name", "Horse %d" % (i + 1))
		var win_odds: float = horse.get("win_odds", 1.0)
		var place_odds: float = horse.get("place_odds", 1.0)
		var show_odds: float = horse.get("show_odds", 1.0)

		var horse_label: Label = row.get_node("HorseLabel")
		var win_label: Label   = row.get_node("WinLabel")
		var place_label: Label = row.get_node("PlaceLabel")
		var show_label: Label  = row.get_node("ShowLabel")

		horse_label.text = "#%d – %s" % [i + 1, p_name]
		win_label.text   = "WIN  x%.1f" % win_odds
		place_label.text = "PLC  x%.1f" % place_odds
		show_label.text  = "SHW  x%.1f" % show_odds

		# Optional icon
		if horse.has("icon") and horse["icon"]:
			var icon_node: TextureRect = row.get_node("HorseIcon")
			icon_node.texture = horse["icon"]

		# Clear bet markers
		# var bet_markers: HBoxContainer = row.get_node("BetMarkers")
		# for c in bet_markers.get_children():
		# 	c.queue_free()


func _populate_player_strip() -> void:
	for i in range(_player_chips.size()):
		var chip = _player_chips[i]
		if i >= players.size():
			chip.visible = false
			continue

		chip.visible = true
		var p: Dictionary = players[i]

		var name_label: Label     = chip.get_node("PlayerName")
		var bankroll_label: Label = chip.get_node("PlayerBankroll")
		var status_label: Label   = chip.get_node("PlayerStatus")

		name_label.text = p.get("name", "P%d" % (i + 1))
		bankroll_label.text = "💧%d" % int(p.get("bankroll", 0))
		status_label.text = "⏳" # waiting
		chip.modulate = p.get("color", Color.WHITE)


# ---- Player flow -------------------------------------------------------------

func _advance_to_next_player() -> void:
	# clear highlight on previous player
	if _current_player_index >= 0 and _current_player_index < _player_chips.size():
		var prev_chip = _player_chips[_current_player_index]
		var prev_status: Label = prev_chip.get_node("PlayerStatus")
		if _bets_by_player.has(_current_player_index):
			prev_status.text = "✅"
		else:
			prev_status.text = "⏳"
		prev_chip.self_modulate = Color.WHITE

	# find next player who can bet (bankroll > 0)
	var next_index := _current_player_index + 1
	while next_index < players.size():
		var p: Dictionary = players[next_index]
		if int(p.get("bankroll", 0)) > 0:
			_current_player_index = next_index
			_begin_player_bet()
			return
		next_index += 1

	# no more players
	_finish_betting_round()


func _begin_player_bet() -> void:
	_ui_state = UIState.SELECT_TYPE
	_selected_bet_type = BetType.WIN
	_selected_horse_index = 0
	_selected_stake = 1

	var chip = _player_chips[_current_player_index]
	var status: Label = chip.get_node("PlayerStatus")
	status.text = "🎯"
	chip.self_modulate = Color(1.2, 1.2, 1.0) # slight highlight

	_refresh_bet_panel()
	_update_bet_type_highlight()
	_update_horse_label()
	_update_stake_label()


func _finish_betting_round() -> void:
	_betting_active = false

	var bets: Array = []
	for i in range(players.size()):
		if _bets_by_player.has(i):
			bets.append(_bets_by_player[i])

	emit_signal("betting_finished", bets)


# ---- Bet panel updates -------------------------------------------------------

func _refresh_bet_panel() -> void:
	if _current_player_index < 0 or _current_player_index >= players.size():
		return

	var p: Dictionary = players[_current_player_index]
	var bank: int = int(p.get("bankroll", 0))

	player_name_label.text = p.get("name", "P%d" % (_current_player_index + 1))
	player_bankroll_label.text = "Bank: %d sips" % bank


func _update_bet_type_highlight() -> void:
	print("Left")
	for i in range(bet_type_selector.get_child_count()):
		var node: CanvasItem = bet_type_selector.get_child(i)
		if i == int(_selected_bet_type):
			node.self_modulate = Color(1.3, 1.3, 1.0) # highlighted
		else:
			node.self_modulate = Color(1, 1, 1)


func _update_horse_label() -> void:
	if horses.is_empty():
		selected_horse_label.text = "No horses"
		return

	var idx = clamp(_selected_horse_index, 0, horses.size() - 1)
	var horse: Dictionary = horses[idx]
	selected_horse_label.text = "Horse: #%d – %s" % [idx + 1, horse.get("name", "Horse %d" % (idx + 1))]


func _update_stake_label() -> void:
	var p: Dictionary = players[_current_player_index]
	var bank: int = int(p.get("bankroll", 0))
	_selected_stake = clamp(_selected_stake, 1, max(1, bank))

	stake_label.text = "Stake: %d sip(s)" % _selected_stake


func _update_bet_markers() -> void:
	# Clear all markers
	for row in _horse_rows:
		var bet_markers: HBoxContainer = row.get_node("BetMarkers")
		for c in bet_markers.get_children():
			c.queue_free()

	# Add markers from bets
	for player_index in _bets_by_player.keys():
		var bet: Dictionary = _bets_by_player[player_index]
		var horse_index: int = bet["horse_index"]
		if horse_index < 0 or horse_index >= _horse_rows.size():
			continue

		var chip_name = players[player_index].get("name", "P%d" % (player_index + 1))
		var chip_color: Color = players[player_index].get("color", Color.WHITE)

		var row: HBoxContainer = _horse_rows[horse_index]
		var bet_markers: HBoxContainer = row.get_node("BetMarkers")

		var label := Label.new()
		label.text = chip_name.substr(0, 2) # initials
		label.self_modulate = chip_color
		bet_markers.add_child(label)


# ---- Input handling ----------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not _betting_active:
		return
	if _current_player_index < 0:
		return

	if event.is_action_pressed("ui_accept"):
		_on_accept()
	elif event.is_action_pressed("ui_cancel"):
		_on_cancel()
	elif event.is_action_pressed("ui_left"):
		_on_left()
	elif event.is_action_pressed("ui_right"):
		_on_right()
	elif event.is_action_pressed("ui_up"):
		_on_up()
	elif event.is_action_pressed("ui_down"):
		_on_down()


func _on_accept() -> void:
	match _ui_state:
		UIState.SELECT_TYPE:
			_ui_state = UIState.SELECT_HORSE
		UIState.SELECT_HORSE:
			_ui_state = UIState.SELECT_STAKE
		UIState.SELECT_STAKE:
			_confirm_current_bet()

	_update_bet_type_highlight()
	_update_horse_label()
	_update_stake_label()


func _on_cancel() -> void:
	# Step back through states; if at root, skip player
	match _ui_state:
		UIState.SELECT_TYPE:
			# skip this player, no bet
			_advance_to_next_player()
		UIState.SELECT_HORSE:
			_ui_state = UIState.SELECT_TYPE
		UIState.SELECT_STAKE:
			_ui_state = UIState.SELECT_HORSE

	_update_bet_type_highlight()
	_update_horse_label()
	_update_stake_label()


func _on_left() -> void:
	match _ui_state:
		UIState.SELECT_TYPE:
			_cycle_bet_type(-1)
		UIState.SELECT_STAKE:
			_change_stake(-1)


func _on_right() -> void:
	match _ui_state:
		UIState.SELECT_TYPE:
			_cycle_bet_type(1)
		UIState.SELECT_STAKE:
			_change_stake(1)


func _on_up() -> void:
	if _ui_state == UIState.SELECT_HORSE:
		_change_horse(-1)


func _on_down() -> void:
	if _ui_state == UIState.SELECT_HORSE:
		_change_horse(1)


# ---- Helpers for changing selection -----------------------------------------

func _cycle_bet_type(dir: int) -> void:
	var bt := int(_selected_bet_type) + dir
	var count := 3 # WIN/PLACE/SHOW only here
	bt = (bt % count + count) % count
	_selected_bet_type = bt as BetType
	_update_bet_type_highlight()


func _change_horse(dir: int) -> void:
	if horses.is_empty():
		return
	_selected_horse_index += dir
	if _selected_horse_index < 0:
		_selected_horse_index = horses.size() - 1
	elif _selected_horse_index >= horses.size():
		_selected_horse_index = 0
	_update_horse_label()


func _change_stake(dir: int) -> void:
	var p: Dictionary = players[_current_player_index]
	var bank: int = int(p.get("bankroll", 0))
	_selected_stake = clamp(_selected_stake + dir, 1, max(1, bank))
	_update_stake_label()


# ---- Confirm bet -------------------------------------------------------------

func _confirm_current_bet() -> void:
	var p: Dictionary = players[_current_player_index]
	var bank: int = int(p.get("bankroll", 0))
	if bank <= 0:
		# no bankroll, skip
		_advance_to_next_player()
		return

	var stake = min(_selected_stake, bank)

	var bet := {
		"player_index": _current_player_index,
		"horse_index": _selected_horse_index,
		"bet_type": _selected_bet_type,
		"stake": stake,
	}

	_bets_by_player[_current_player_index] = bet

	# deduct bankroll and store last bet on player dict
	p["bankroll"] = bank - stake
	p["last_bet"] = bet
	players[_current_player_index] = p

	# update UI
	var chip = _player_chips[_current_player_index]
	var bankroll_label: Label = chip.get_node("PlayerBankroll")
	bankroll_label.text = "💧%d" % int(p["bankroll"])

	_update_bet_markers()

	_advance_to_next_player()
