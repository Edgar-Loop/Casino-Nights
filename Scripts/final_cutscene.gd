extends Node2D

@onready var background: AnimatedSprite2D = $Background
@onready var dialogue_all: CanvasLayer = $Dialogue
@onready var dialogue: Label = $Dialogue/Dialogue

var dialogue_lines: Array[String] = [
	"Player: Mr. A! I'm inside the vault but its empty. Its empty! There's nothing!?",
	"Mr. A: ...",
	"Player: MR A!?",
	"Mr. A: I'm sorry but i'm afraid this is where our paths no longer coincide.",
	"Player: WHAT DO YOU MEAN?",
	"Player: YOU SAID YOU WERE GONNA PAY ME.",
	"Mr. A: I'm sorry.",
	"Player: SORRY?",
	"Mr. A: I needed someone to take the fall. I can't risk losing what I've built so far.",
	"Player: You... you used me.",
	"Mr. A: And I'm sorry, but you were the one who broke into the vault", 
	"Mr. A: You were the one who took the money. At least that's what I'll tell the cops.",
	"Player: I... I can't I want to see my daughter I need to see her.",
	"Mr. A: I'm sorry there's nothing to do anymore", 
	"Mr. A: you just happened to be in the wrong place at the wrong time.",
	"Mr. A: Goodbye.",
	"Player: Mr. A...? Mr. A!"
]

var current_line: int = 0
var dialogue_active: bool = false

func _ready() -> void:
	Music.stop()
	dialogue_all.show()

	current_line = 0
	dialogue_active = true

	show_dialogue_line()

func show_dialogue_line() -> void:
	if current_line < dialogue_lines.size():

		dialogue.text = dialogue_lines[current_line]

		if current_line == 16:
			background.play("Animation_end")
			dialogue_all.hide()
			await background.animation_finished
			await get_tree().create_timer(8.0).timeout
			get_tree().change_scene_to_file("res://Scenes/start_menu.tscn")

	else:
		dialogue_active = false
		dialogue_all.hide()

		print("Final cutscene finished.")


func _unhandled_input(event: InputEvent) -> void:
	if not dialogue_active:
		return

	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			current_line += 1
			show_dialogue_line()

	if event is InputEventScreenTouch:
		if event.pressed:
			current_line += 1
			show_dialogue_line()
