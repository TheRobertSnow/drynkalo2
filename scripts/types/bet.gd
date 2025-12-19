class_name Bet
var player_id: int
var bet_type: String # "WIN" | "PLACE" | "SHOW" | "EXACTA" | "TRIFECTA"
var selection: Array[int] # [horse_id] or [h1, h2] or [h1, h2, h3]
var horse: int
var stake_sips: int = 1
