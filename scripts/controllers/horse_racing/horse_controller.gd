extends Node2D
class_name HorseController

@export var horse_id: int = 0
@export var horse_name: String = "Horse"
@export var base_weight: float = 1.0
@export var base_speed: float = 150.0

@export var stamina: float = 1.0
@export var variance: float = 0.3
@export var bad_luck: float = 0.3

@export var horse_texture: CompressedTexture2D

var finished: bool = false
var fatigue: float = 0.0

enum Status { NORMAL, BURST, STUMBLE }
var status: Status = Status.NORMAL
var status_time_left: float = 0.0
var race_speed: float
var race_weight: float

var speed_variation: float = 0.10
var weight_variation: float = 0.20

func reset_to_start() -> void:
	finished = false
	position.x = 0
	status = Status.NORMAL
	status_time_left = 0.0
	position.x = 0


func roll_race_stats() -> void:
	var sf = randf_range(-speed_variation, speed_variation)
	var wf = randf_range(-weight_variation, weight_variation)
	race_speed = base_speed + (base_speed * sf)
	race_weight = base_weight + (base_weight * wf)