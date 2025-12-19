extends Control
class_name SpinWheelManager

signal spin_finished(segment: Dictionary)

@onready var wheel: ProceduralWheel = $WheelArea/Wheel
@onready var spin_button: Button = $UI/SpinBtn
@onready var result_label: Label = $UI/ResultLabel

# Wheel segments: label, weight (odds), optional payload (like sips / action)
@export var segments: Array[Dictionary] = [
	# index 0
	{"label": "Skip",                "weight": 1.0, "color": Color(0.7, 0.7, 0.7), "type": "skip"},
	# index 1
	{"label": "Spin again",          "weight": 1.0, "color": Color(0.4, 0.7, 1.0), "type": "spin_again"},
	# index 2
	{"label": "Take 2 sips",         "weight": 1.0, "color": Color(0.9, 0.4, 0.4), "type": "take", "sips": 2},
	# index 3
	{"label": "Take 4 sips",         "weight": 0.9, "color": Color(0.8, 0.2, 0.2), "type": "take", "sips": 4},
	# index 4
	{"label": "Take 6 sips",         "weight": 0.8, "color": Color(0.7, 0.0, 0.0), "type": "take", "sips": 6},
	# index 5
	{"label": "Take 1 shot",         "weight": 0.6, "color": Color(0.6, 0.0, 0.4), "type": "take_shot", "shots": 1},

	# index 6 (opposite 0)
	{"label": "Skip",                "weight": 1.0, "color": Color(0.7, 0.7, 0.7), "type": "skip"},
	# index 7 (opposite 1)
	{"label": "Everyone take 4 sips","weight": 0.8, "color": Color(1.0, 0.6, 0.2), "type": "everyone_take", "sips": 4},
	# index 8 (opposite 2)
	{"label": "Give 2 sips",         "weight": 1.0, "color": Color(0.4, 0.9, 0.4), "type": "give", "sips": 2},
	# index 9 (opposite 3)
	{"label": "Give 4 sips",         "weight": 0.9, "color": Color(0.2, 0.8, 0.2), "type": "give", "sips": 4},
	# index 10 (opposite 4)
	{"label": "Give 6 sips",         "weight": 0.8, "color": Color(0.0, 0.7, 0.0), "type": "give", "sips": 6},
	# index 11 (opposite 5)
	{"label": "Give 1 shot",         "weight": 0.6, "color": Color(0.0, 0.5, 0.7), "type": "give_shot", "shots": 1},
]

# How many full rotations before stopping
@export_range(1, 10, 1) var min_spins: int = 3
@export_range(1, 10, 1) var max_spins: int = 5

# Spin duration in seconds
@export var spin_duration: float = 5

# Offset if your pointer is not at "0 degrees"
# 0 rad in Godot is rightwards (east). If your pointer is at the top, use -PI/2.
@export var pointer_angle_offset: float = -PI / 2.0

var _rng := RandomNumberGenerator.new()
var _is_spinning: bool = false


func _ready() -> void:
	_rng.randomize()
	spin_button.pressed.connect(_on_spin_button_pressed)
	result_label.text = "Press SPIN"
	
	var wheel_segs: Array[Dictionary] = []
	for s in segments:
		wheel_segs.append({
			"label": s.get("label", ""),
			"color": s.get("color", Color.WHITE),
		})
	wheel.set_segments(wheel_segs)
	wheel.rotation = 0.0


func _unhandled_input(event: InputEvent) -> void:
	# Space to spin as well
	if _is_spinning:
		return

	if event.is_action_pressed("ui_accept"): # or define "spin" action
		_on_spin_button_pressed()


func _on_spin_button_pressed() -> void:
	if _is_spinning:
		return
	if segments.is_empty():
		result_label.text = "No segments configured!"
		return

	var index := _pick_segment_index()
	_spin_to_segment(index)


func _pick_segment_index() -> int:
	var total_weight := 0.0
	for s in segments:
		total_weight += s.get("weight", 1.0)

	var r := _rng.randf() * total_weight
	for i in range(segments.size()):
		var w = segments[i].get("weight", 1.0)
		if r <= w:
			return i
		r -= w
	return segments.size() - 1


func _spin_to_segment(index: int) -> void:
	_is_spinning = true
	spin_button.disabled = true
	result_label.text = "Spinning..."

	var n = max(segments.size(), 1)
	var segment_angle := TAU / float(n)
	var target_angle := (float(index) + 0.5) * segment_angle
	var spins := _rng.randi_range(min_spins, max_spins)

	var final_rotation := -(target_angle + float(spins) * TAU) + pointer_angle_offset

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(wheel, "rotation", final_rotation, spin_duration)
	tween.finished.connect(func():
		_on_spin_finished(index)
	)


func _on_spin_finished(index: int) -> void:
	_is_spinning = false
	spin_button.disabled = false
	wheel.rotation = fposmod(wheel.rotation, TAU)
	var segment := segments[index]
	result_label.text = segment.get("label", "Result")

	emit_signal("spin_finished", segment)
