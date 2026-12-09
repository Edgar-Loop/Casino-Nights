extends Node

const LEVEL_RESULTS_SCENE: PackedScene = preload("res://Scenes/level_results.tscn")

var current_level: int = 0

var level_scenes: Array[String] = [
	"res://Levels/first_floor.tscn",
	"res://Levels/second_floor.tscn",
	"res://Levels/third_floor.tscn",
	"res://Levels/fourth_floor.tscn",
	"res://Levels/vault_room.tscn"
]

var total_money: int = 0
var level_chip_money: int = 0

var level_start_time: int = 0
var level_completed: bool = false

var starting_time_bonus: int = 1000
var money_lost_per_second: int = 10

var results_screen: Node = null


func _ready() -> void:
	start_level()

func start_level() -> void:
	level_chip_money = 0
	level_completed = false
	level_start_time = Time.get_ticks_msec()

func collect_chip(value: int) -> void:
	if level_completed:
		return

	level_chip_money += value

	print("Chip collected: $", value)
	print("Chips this level: $", level_chip_money)

func finish_level() -> Dictionary:
	if level_completed:
		return {}

	level_completed = true

	var elapsed_seconds: int = int(
		(Time.get_ticks_msec() - level_start_time) / 1000.0
	)

	var time_bonus: int = max(
		0,
		starting_time_bonus - elapsed_seconds * money_lost_per_second
	)

	var level_earnings: int = level_chip_money + time_bonus

	total_money += level_earnings

	print("Level earnings: $", level_earnings)
	print("Total money: $", total_money)

	return {
		"time": elapsed_seconds,
		"chips": level_chip_money,
		"bonus": time_bonus,
		"earnings": level_earnings,
		"total": total_money
	}

func show_level_results() -> void:
	var results: Dictionary = finish_level()

	if results.is_empty():
		return

	results_screen = LEVEL_RESULTS_SCENE.instantiate()

	get_tree().current_scene.add_child(results_screen)

	results_screen.setup(results)

func continue_after_results() -> void:
	get_tree().paused = false

	if is_instance_valid(results_screen):
		results_screen.queue_free()

	results_screen = null

	go_to_next_level()

func go_to_next_level() -> void:
	var next_level = current_level + 1

	if next_level >= level_scenes.size():
		print("You reached the final level!")
		return

	var next_scene = level_scenes[next_level]

	if ResourceLoader.exists(next_scene):
		current_level = next_level

		print("Entering level: ", current_level + 1)
		print("Loading scene: ", next_scene)

		var result = get_tree().change_scene_to_file(next_scene)
		
		Music.play()
		
		if result == OK:
			start_level()
	else:
		print("Scene does not exist: ", next_scene)
