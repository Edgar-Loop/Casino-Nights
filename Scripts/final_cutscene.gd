extends Node2D

@onready var dialogue: Node2D = $Dialogue
@onready var dialogue_text: Label = $Dialogue/DialogueText
@onready var daughter_photo: TextureRect = $DaughterPhoto
@onready var fade: ColorRect = $Fade

var dialogue_lines: Array[String] = [
	"[The player enters the vault. The heavy door closes behind him. He looks around at the stacks of money.]",
	"[He pulls out his phone and calls Mr. A.]",
	"Player: Mr. A! I got the money! It's all here!",
	"Mr. A: Excellent. I knew you could do it.",
	"Player: So, where are we meeting up? The sooner the better so I can get out of this darn place.",
	"[A brief silence follows. The player waits for Mr. A's response.]",
	"Mr. A: I'm afraid there won't be a meeting.",
	"Player: What? What do you mean?",
	"Mr. A: I'm sorry.",
	"Player: Sorry? Mr. A, you promised me you'd give me the money for my daughter.",
	"Mr. A: I needed someone to take the fall. I can't risk losing what I've built so far.",
	"Player: You... you used me?",
	"Mr. A: And I'm sorry, but you were the one who broke into the vault. You were the one who took the money. At least that's what I'll tell the cops.",
	"[The call abruptly ends. The player stares at his phone, realizing what Mr. A has done.]",
	"[Red emergency lights begin flashing throughout the vault. A heavy metallic sound echoes as the vault door locks.]",
	"Player: Mr. A...? Mr. A!",
	"[There is no response. The player slowly lowers his phone and reaches into his pocket, pulling out a small photograph of his daughter.]",
	"[He looks down at the photograph. His daughter's smiling face is illuminated by the flashing red lights. He holds the picture tightly in his hand.]",
	"[The sound of approaching police sirens grows louder. The player lowers his head, standing alone in the vault.]"
]

var current_line: int = 0
var dialogue_active: bool = false


func _ready() -> void:
	daughter_photo.hide()
	fade.hide()

	dialogue.show()

	current_line = 0
	dialogue_active = true

	show_dialogue_line()


func show_dialogue_line() -> void:
	if current_line < dialogue_lines.size():
		dialogue_text.text = dialogue_lines[current_line]
	else:
		dialogue_active = false
		dialogue.hide()
		show_daughter_photo()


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


func show_daughter_photo() -> void:
	daughter_photo.show()

	# Hold the photograph on screen.
	await get_tree().create_timer(4.0).timeout

	# Fade to black.
	fade.show()
	fade.modulate.a = 0.0

	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, 2.0)

	await tween.finished

	print("Final cutscene finished.")
