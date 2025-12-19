extends Control
class_name ProceduralWheel

@export var radius: float = 200.0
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
# optional: font for labels (set in inspector)
@export var label_font: Font
@export var label_font_size: int = 18
@export var label_color: Color = Color.BLACK

func _ready() -> void:
	# make sure we’re centered
	anchor_left = 0.5
	anchor_top = 0.5
	anchor_right = 0.5
	anchor_bottom = 0.5
	pivot_offset = size * 0.5
	queue_redraw()

func set_segments(new_segments: Array[Dictionary]) -> void:
	segments = new_segments
	queue_redraw()

func _draw() -> void:
	if segments.is_empty():
		return

	var center: Vector2 = size * 0.5
	var n := segments.size()
	var angle_step := TAU / float(n)
	var start_angle := 0.0

	for i in range(n):
		var seg := segments[i]
		var col: Color = seg.get("color", Color.from_hsv(float(i) / n, 0.7, 0.9))
		var a0 := start_angle
		var a1 := start_angle + angle_step

		_draw_slice(center, radius, a0, a1, col)
		_draw_label(center, radius, a0, a1, seg.get("label", ""))

		start_angle += angle_step

func _draw_slice(center: Vector2, r: float, a0: float, a1: float, col: Color) -> void:
	var pts: Array[Vector2] = []
	pts.append(center)

	var steps := 12
	for j in range(steps + 1):
		var t := a0 + (a1 - a0) * float(j) / float(steps)
		pts.append(center + Vector2(cos(t), sin(t)) * r)

	draw_colored_polygon(pts, col)

	# simple outline
	draw_polyline(pts, Color.BLACK, 2.0)

func _draw_label(center: Vector2, r: float, a0: float, a1: float, text: String) -> void:
	if text == "":
		return

	var font: Font = label_font
	if font == null:
		font = get_theme_default_font()
		if font == null:
			return

	var segment_angle := a1 - a0
	var mid_angle := (a0 + a1) * 0.5

	# Where along the radius the text sits
	var label_r := r * 0.6

	# Constant offset relative to center of slice
	var angle_offset := segment_angle * 0.3  # tweak this 0.0–0.05 to taste
	var pos_angle := mid_angle + angle_offset

	var pos := center + Vector2(cos(pos_angle), sin(pos_angle)) * label_r

	# RADIAL orientation: baseline points along the radius
	var angle := mid_angle

	# Keep text upright: if the baseline is pointing "downwards" on screen,
	# flip it by PI so it doesn't appear upside-down.
	# var dir := Vector2(cos(angle), sin(angle))
	# if dir.y > 0.0:
	# 	angle += PI

	var text_size := font.get_string_size(
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1.0,
		label_font_size
	)
	var local_offset := -text_size * 0.5

	# Move to pos, rotate, draw text centered at (0,0) in local space
	draw_set_transform(pos, angle, Vector2.ONE)
	draw_string(
		font,
		local_offset,
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1.0,
		label_font_size,
		label_color
	)
	# reset so other draw calls aren't affected
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
