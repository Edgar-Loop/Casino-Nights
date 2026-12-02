extends Control

signal back_pressed
@onready var master_slider: HSlider = $Panel/VBoxContainer/MasterSlider
@onready var music_slider: HSlider = $Panel/VBoxContainer/MusicSlider
@onready var sfx_slider: HSlider = $Panel/VBoxContainer/SFXSlider
@onready var back_button: Button = $Panel/VBoxContainer/Return

func _ready() -> void:
	master_slider.value = get_bus_volume("Master")
	music_slider.value = get_bus_volume("Music")
	sfx_slider.value = get_bus_volume("SFX")

	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)

	back_button.pressed.connect(_on_back_pressed)

func get_bus_volume(bus_name: String) -> float:
	var bus_index = AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Audio bus not found: " + bus_name)
		return 1.0

	return db_to_linear(AudioServer.get_bus_volume_db(bus_index))

func set_bus_volume(bus_name: String, value: float) -> void:
	var bus_index = AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Audio bus not found: " + bus_name)
		return

	if value <= 0.0:
		AudioServer.set_bus_volume_db(bus_index, -80.0)
	else:
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func _on_master_changed(value: float) -> void:
	set_bus_volume("Master", value)

func _on_music_changed(value: float) -> void:
	set_bus_volume("Music", value)

func _on_sfx_changed(value: float) -> void:
	set_bus_volume("SFX", value)

func _on_back_pressed() -> void:
	back_pressed.emit()
