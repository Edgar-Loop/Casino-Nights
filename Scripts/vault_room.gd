extends Node2D

@onready var interact_area: Area2D = $interact_area
@onready var SFX: AudioStreamPlayer2D = $"Surround Sound"

var player_nearby := false
var player: CharacterBody2D = null

func _ready() -> void:
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Music.stop()
		SFX.play()
		player = body
		player_nearby = true

func _on_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
		player_nearby = false
