extends CanvasLayer

@onready var time_label: Label = $Control/Panel/VBoxContainer/Time
@onready var chips_label: Label = $Control/Panel/VBoxContainer/Chips
@onready var bonus_label: Label = $Control/Panel/VBoxContainer/Bonus
@onready var earned_label: Label = $Control/Panel/VBoxContainer/Earned
@onready var total_label: Label = $Control/Panel/VBoxContainer/Total
@onready var continue_button: Button = $Control/Panel/VBoxContainer/Continue

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	continue_button.pressed.connect(_on_continue_pressed)

func setup(results: Dictionary) -> void:
	var elapsed: int = results["time"]

	var minutes: int = elapsed / 60
	var seconds: int = elapsed % 60

	time_label.text = "Time: %02d:%02d" % [minutes, seconds]

	chips_label.text = "Chips: $%d" % results["chips"]
	bonus_label.text = "Time Bonus: $%d" % results["bonus"]
	earned_label.text = "Level Earnings: $%d" % results["earnings"]
	total_label.text = "Total Money: $%d" % results["total"]

func _on_continue_pressed() -> void:
	Levelmanager.continue_after_results()
