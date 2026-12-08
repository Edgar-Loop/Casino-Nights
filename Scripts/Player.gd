extends CharacterBody2D

signal hiding_changed(is_hiding: bool)
signal mask_changed(is_mask: bool)

@export var speed := 80
@export var dash_speed: float = 180
@export var dash_duration: float = .15
@export var dash_cooldown: float = 1
@onready var mask_item: TextureRect = $HUD/Control/MaskItem
@onready var taser_item: TextureRect = $HUD/Control/TaserItem


@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var movement_locked: bool = false

var mask_escape_time: float = 0.0

var normal_collision_layer: int
var has_mask: bool = false
var has_taser: bool = false
var is_mask: bool = false
var is_hiding: bool = false
var dash_time_left: float = 0
var cooldown_time_left: float = 0
var dash_direction: Vector2 = Vector2.ZERO

func _ready() -> void:
	normal_collision_layer = collision_layer
	
func _physics_process(delta: float) -> void:
	if movement_locked:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	mask_escape_time = maxf(mask_escape_time - delta, 0.0)
	dash_time_left = maxf(dash_time_left - delta, 0.0)
	cooldown_time_left = maxf(cooldown_time_left - delta, 0.0)

	if is_hiding:
		velocity = Vector2.ZERO
		return

	var direction = Input.get_vector("Left", "Right", "Up", "Down")
	
	if Input.is_action_just_pressed("Dash"):
		if cooldown_time_left <= 0 and direction != Vector2.ZERO:
			if is_mask:
				is_mask = false
				has_mask = false
				mask_item.visible = false
				mask_changed.emit(false)
				print("You sprinted and lost the mask!")
			dash_direction = direction.normalized()
			dash_time_left = dash_duration
			cooldown_time_left = dash_cooldown
			
	if dash_time_left > 0.0:
		velocity = dash_direction * dash_speed
	else:
		velocity = direction * speed
	
	if is_mask:
		if velocity != Vector2.ZERO:
			animated_sprite_2d.play("walkMask")
		else:
			animated_sprite_2d.play("idleMask")
	else:
		if velocity != Vector2.ZERO:
			animated_sprite_2d.play("walk")
		else:
			animated_sprite_2d.play("idle")
	if velocity.x != 0.0:
		animated_sprite_2d.flip_h = velocity.x < 0.0
	move_and_slide()
			
	if Input.is_action_just_pressed("Mask"):
		if has_mask and not is_mask:
			is_mask = true
			mask_changed.emit(true)
			print("Mask equipped!")
		else:
			print("You don't have a mask!")

func enter_hiding() -> void:
	dash_time_left = 0
	velocity = Vector2.ZERO
	animated_sprite_2d.hide()
	collision_layer = 0
	set_hiding(true)
	
func exit_hiding() -> void:
	is_hiding = false
	animated_sprite_2d.show()
	animated_sprite_2d.play("idle")
	set_hiding(false)
	collision_layer = normal_collision_layer
	
func set_hiding(value: bool):
	if is_hiding == value:
		return
	is_hiding = value
	hiding_changed.emit(is_hiding)

func show_pickup_notification(item_name: String, item_texture: Texture2D) -> void:
	print("Pickup received: ", item_name)

	if item_texture == null:
		print("Texture is empty!")
		return

	if item_name == "Mask":
		has_mask = true
		mask_item.texture = item_texture
		mask_item.visible = true
		print("Mask item shown")

	elif item_name == "Taser":
		has_taser = true
		taser_item.texture = item_texture
		taser_item.visible = true
		print("Taser item shown")

	else:
		print("Item name doesn't match: ", item_name)

func consume_mask() -> void:
	if not is_mask:
		return
	is_mask = false
	has_mask = false
	mask_item.visible = false
	mask_changed.emit(false)
	mask_escape_time = 10.0

	print("Mask used! Escape now!")

func consume_taser() -> void:
	if not has_taser:
		return
	has_taser = false
	taser_item.visible = false

	print("Taser used!")
