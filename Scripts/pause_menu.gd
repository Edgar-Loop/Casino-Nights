extends CanvasLayer

@export var main_menu_scene: PackedScene

@onready var pause_panel: Control = $Control/PausePanel
@onready var settings_panel: Control = $Control/SettingsPanel
@onready var control: Control = $Control

@onready var resume_button: Button = $Control/PausePanel/VBoxContainer/Resume
@onready var settings_button: Button = $Control/PausePanel/VBoxContainer/Settings
@onready var main_menu_button: Button = $Control/PausePanel/VBoxContainer/MainMenu

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	pause_panel.hide()
	settings_panel.hide()

	resume_button.pressed.connect(_on_resume_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)

	settings_panel.back_pressed.connect(_on_settings_back)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Pause") and not event.is_echo():

		if settings_panel.visible:
			settings_panel.hide()
			pause_panel.show()

		elif get_tree().paused:
			_on_resume_pressed()

		else:
			get_tree().paused = true
			pause_panel.show()

		get_viewport().set_input_as_handled()

func _on_resume_pressed() -> void:
	pause_panel.hide()
	settings_panel.hide()
	get_tree().paused = false

func _on_settings_pressed() -> void:
	pause_panel.hide()
	settings_panel.show()

func _on_settings_back() -> void:
	settings_panel.hide()
	pause_panel.show()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false

	if main_menu_scene != null:
		get_tree().change_scene_to_packed(main_menu_scene)
	else:
		push_error("Main menu scene is not assigned!")
