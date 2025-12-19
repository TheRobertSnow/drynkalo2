extends Node

@export var player_list: VBoxContainer
@export var horse_list: VBoxContainer

func update_lists(player_drinks_out: Dictionary, player_drinks_take: Dictionary, finish_order: Array[int]) -> void:
	# clear lists
	var h_children = horse_list.get_children()
	for c in h_children:
		c.queue_free()
	var p_children = player_list.get_children()
	for p in p_children:
		p.queue_free()

	var players: Array = GameManager.player_list

	var horses = get_tree().get_nodes_in_group("HORSES")
	var place = 1
	for i in finish_order:
		for horse in horses:
			if horse.horse_id == i:
				var label = Label.new()
				label.text = str(place) + ". " + horse.horse_name
				horse_list.add_child(label)
		place += 1

	for i in range(players.size()):
		var p_name = GameManager.player_list[i]["name"]
		var drinks_out
		var drinks_take
		if player_drinks_out.has(p_name):
			drinks_out = player_drinks_out[p_name]
			print(drinks_out)
		if player_drinks_take.has(p_name):
			drinks_take= player_drinks_take[p_name]
			print(drinks_take)
		
		var label = Label.new()
		label.text = players[i]["name"]

		if drinks_out != null:
			label.text += " | "
			label.text += "Give out: " + str(drinks_out) + " sips"
		if drinks_take != null:
			label.text += " | "
			label.text += "Take: " + str(drinks_take) + " sips"
			
		player_list.add_child(label)
