extends Control
class_name DrinkDistributer

@export var result_list: Control

var max_drinks_per_round_per_player: int = 8
var last_place_penalty: int = 4

var player_drinks_out: Dictionary = {}
var player_drinks_take: Dictionary = {}

func _ready() -> void:
	visible = false

func distribute_drinks(bets: Array[Bet], finish_order: Array[int], implied_odds: Dictionary) -> void:
	player_drinks_out.clear()
	player_drinks_take.clear()
	visible = true

	player_drinks_out.clear()
	player_drinks_take.clear()

	var first = finish_order[0]
	var top2 = finish_order.slice(0, 2)
	var top3 = finish_order.slice(0, 3)
	var last = finish_order.back()

	for bet in bets:
		var p_name = GameManager.player_list[bet.player_id]["name"]
		match bet.bet_type:
			"WIN":
				if bet.horse == first:
					var pay = ceil(2.0 / max(implied_odds[first], 0.05))
					_give_out(p_name, min(pay, 5))
				else:
					_take(p_name, bet.stake_sips)
			"PLACE":
				pass
			"SHOW":
				pass
			"EXACTA":
				pass
			"TRIFECTA":
				pass
			_:
				_take(p_name, 1)
	
		if bet.bet_type in ["WIN", "PLACE", "SHOW"] and bet.horse == last:
			_take(p_name, last_place_penalty)
	
	for p_name in player_drinks_out.keys():
		player_drinks_out[p_name] = min(player_drinks_out[p_name], max_drinks_per_round_per_player)
	for p_name in player_drinks_take.keys():
		player_drinks_take[p_name] = min(player_drinks_take[p_name], max_drinks_per_round_per_player)
	
	result_list.update_lists(player_drinks_out, player_drinks_take, finish_order)


func _give_out(p_name: String, n: int) -> void:
	player_drinks_out[p_name] = (player_drinks_out.get(p_name, 0) + n)

func _take(p_name: String, n: int) -> void:
	player_drinks_take[p_name] = (player_drinks_take.get(p_name, 0) + n)
