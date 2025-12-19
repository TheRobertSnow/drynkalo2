extends Node
class_name RaceManager

@export var race_length: float = 850.0
@export var tick_hz: float = 60.0
@export var start_btn: Button
@export var betting_manager: NewBettingManager
@export var drink_distributer: DrinkDistributer


var horses: Array[Node] = []
var weights: Dictionary = {} # id -> weight
var implied_odds: Dictionary = {} # id -> probability

enum State {
	BETTING_OPEN,
	LOCKED_IN,
	RACING,
	RESULTS,
}

var current_state: State = State.BETTING_OPEN
var order: Array[int] = []
var _tick_accum: float = 0.0

func _ready() -> void:
	start_btn.pressed.connect(_on_start_pressed)
	betting_manager.betting_finished.connect(_on_betting_finished)
	randomize()
	horses = get_tree().get_nodes_in_group("HORSES")
	for h in horses:
		h.roll_race_stats()
		weights[h.horse_id] = h.race_weight
	_compute_implied_odds()

	var odds_list: Array[Dictionary] = get_horses_for_betting()
	betting_manager.start_betting_round(horses, odds_list)


func lock_in_and_start() -> void:
	current_state = State.LOCKED_IN
	# TODO: Update UI with odds
	betting_manager.visible = false
	for horse in horses:
		horse.reset_to_start()
	await get_tree().create_timer(1.0).timeout
	current_state = State.RACING


func _process(delta: float) -> void:
	if current_state != State.RACING:
		return
	_tick_accum += delta
	var step = 1.0 / tick_hz
	while _tick_accum >= step:
		_tick_accum -= step
		_race_step(step)


func _race_step(step) -> void:
	for h in horses:
		if not h.finished:
			# Fatigue
			h.fatigue += (step / max(h.stamina, 0.2)) * 0.15
			h.fatigue = clamp(h.fatigue, 0.0, 0.9)

			# Random burst / stumble
			if h.status_time_left > 0.0:
				h.status_time_left -= step
				if h.status_time_left <= 0.0:
					h.status = HorseController.Status.NORMAL
			else:
				var event_rate: float = h.variance * 0.6 # TODO: tune
				var p_event: float = event_rate * step

				if randf() < p_event:
					if randf() < h.bad_luck:
						# Stumble: slows or stops
						h.status = HorseController.Status.STUMBLE
						h.status_time_left = randf_range(0.4, 0.9)
					else:
						# Burst: short sprint
						h.status = HorseController.Status.BURST
						h.status_time_left = randf_range(0.5, 1.2)
			
			var status_mult: float = 1.0
			match h.status:
				HorseController.Status.BURST:
					status_mult = 1.4
				HorseController.Status.STUMBLE:
					status_mult = 0.15

			var lead = _get_current_leader_x()
			var bias = clamp((lead-h.position.x) / race_length, -0.05, 0.05)

			var fatigue_mult: float = 1.0 - h.fatigue

			var base_speed: float = h.race_speed * fatigue_mult
			var speed = h.race_speed * (1.0 + bias)

			var rand_push = randf() * (1.0 + bias)
			var weight_boost = (weights[h.horse_id] / _sum_weights())

			var dx: float = speed
			dx *= rand_push
			dx *= (0.8 + 0.6 * weight_boost)
			dx *= status_mult
			dx *= step

			h.position.x += dx

			if h.position.x >= race_length and not h.finished:
				h.finished = true
				h.position.x = race_length
				order.append(h.horse_id)
	
	if order.size() == horses.size():
		current_state = State.RESULTS
		# FINISH RACE
		drink_distributer.distribute_drinks(betting_manager.bets_by_player, order, implied_odds)


func _unhandled_input(event: InputEvent) -> void:
	if current_state == State.RESULTS:
		pass
		if event.is_action_pressed("ui_accept"):
			for h in horses:
				h.roll_race_stats()
				weights[h.horse_id] = h.race_weight
			_compute_implied_odds()
			var odds_list: Array[Dictionary] = get_horses_for_betting()
			drink_distributer.visible = false
			current_state = State.BETTING_OPEN
			order.clear()
			betting_manager.visible = true
			betting_manager.start_betting_round(horses, odds_list)



func _get_current_leader_x() -> float:
	var max_x: float = 0.0
	for h in horses:
		if h.position.x > max_x:
			max_x = h.position.x
	return max_x


func _sum_weights() -> float:
	var s: float = 0.0
	for k in weights.keys():
		s += weights[k]
	return max(s, 0.0001)


func _compute_implied_odds() -> void:
	implied_odds.clear()
	var s := _sum_weights()
	var n = max(horses.size(), 1)
	var uniform_p = 1.0 / n
	var chaos := 0.2  # 0 = pure weights, 1 = all equal

	for k in weights.keys():
		var p = weights[k] / s
		var mixed_p = lerp(p, uniform_p, chaos)
		implied_odds[k] = mixed_p



func get_horses_for_betting() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	
	# Safety: if implied_odds hasn't been computed yet, do it.
	if implied_odds.is_empty():
		_compute_implied_odds()
	
	for h in horses:
		var id = h.horse_id
		var p: float = implied_odds.get(id, 1.0 / max(horses.size(), 1))
		
		# p = probability of win based on weights
		# Convert that to simple "multipliers" for the UI.
		# You can tweak these formulas to taste.
		var win_mult: float = 1.0 / max(p, 0.01)      # e.g. p = 0.25 → x4.0
		var place_mult: float = lerp(1.2, win_mult, 0.5)
		var show_mult: float  = lerp(1.0, win_mult, 0.25)
		
		var horse_dict := {
			"id": id,
			"name": h.horse_name if h.has_method("get") == false and "horse_name" in h else str(id),
			"win_odds": win_mult,
			"place_odds": place_mult,
			"show_odds": show_mult,
			"implied_prob": p,
			# Optional if you have them on the node:
			"icon": h.icon if "icon" in h else null,
		}
		
		result.append(horse_dict)
	
	return result


func print_myes():
	print("myes")


# |====== SIGNALS ======|

func _on_start_pressed() -> void:
	lock_in_and_start()


func _on_betting_finished() -> void:
	lock_in_and_start()
