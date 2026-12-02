extends CharacterBody2D

@export var speed: float = 40
@export var patrol_distance: float = 150

@onready var lose_target_timer = $LoseTargetTimer
@onready var scan_area: Area2D = $ScanArea
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var tase_area: Area2D = $TaseArea

@export var stun_duration: float = 3.0

var stun_time_left: float = 0.0

var investigating: bool = false
var investigation_target: Vector2 = Vector2.ZERO

var chase_target: Node2D = null
var tracked_player: Node2D = null
var body_right_x: float
var start_x: float
var moving_right: bool = true
var scan_right_x: float

func _ready() -> void:
	start_x = global_position.x
	scan_right_x = scan_area.position.x
	body_right_x = body_collision.position.x

	animated_sprite.play("move_right")

	tase_area.body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if stun_time_left > 0.0:
		stun_time_left = maxf(stun_time_left - delta, 0.0)

		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	if is_instance_valid(tracked_player):
		if tracked_player.mask_escape_time > 0.0:
			chase_target = null
			lose_target_timer.stop()

		elif scan_area.overlaps_body(tracked_player):
			if not tracked_player.is_hiding and not tracked_player.is_mask:
				if chase_target != tracked_player:
					chase_target = tracked_player
					lose_target_timer.stop()
				
	if investigating:
		var distance_to_target = global_position.distance_to(investigation_target)

		if distance_to_target < 10.0:
			investigating = false
			velocity = Vector2.ZERO
			move_and_slide()
			return

		var direction_to_target = global_position.direction_to(investigation_target)
		velocity = direction_to_target * speed
		if velocity.x < 0 and moving_right:
			moving_right = false
			animated_sprite.play("move_left")
			animated_sprite.position.x = -30
			scan_area.position.x = scan_right_x - 48
			body_collision.position.x = body_right_x - 12

		elif velocity.x > 0 and not moving_right:
			moving_right = true
			animated_sprite.play("move_right")
			animated_sprite.position.x = 10
			scan_area.position.x = scan_right_x
			body_collision.position.x = body_right_x - 8

		move_and_slide()
		return
	
	if is_instance_valid(chase_target):
		if chase_target.is_hiding:
			chase_target = null
			velocity = Vector2.ZERO
		else:
			velocity = global_position.direction_to(
				chase_target.global_position
			) * speed

			if velocity.x < 0 and moving_right:
				moving_right = false
				animated_sprite.play("move_left")
				animated_sprite.position.x = -28
				scan_area.position.x = scan_right_x - 48

			elif velocity.x > 0 and not moving_right:
				moving_right = true
				animated_sprite.play("move_right")
				animated_sprite.position.x = 10
				scan_area.position.x = scan_right_x
			move_and_slide()
			return

	var target_x: float = start_x + patrol_distance

	if not moving_right:
		target_x = start_x - patrol_distance

	var patrol_motion = Vector2(
		sign(target_x - global_position.x) * speed * delta,
		0.0
	)

	var blocked = test_move(global_transform, patrol_motion)

	if abs(global_position.x - target_x) < 5 or blocked:
		moving_right = not moving_right

		if moving_right:
			animated_sprite.play("move_right")
			animated_sprite.position.x = 10
			scan_area.position.x = scan_right_x
		else:
			animated_sprite.play("move_left")
			animated_sprite.position.x = -28
			scan_area.position.x = scan_right_x - 48
		return

	velocity = Vector2(
		sign(target_x - global_position.x) * speed,
		0.0
	)
	move_and_slide()

func _on_scan_area_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	tracked_player = body
	if not body.hiding_changed.is_connected(_on_player_hiding_changed):
		body.hiding_changed.connect(_on_player_hiding_changed)
	if body.is_hiding:
		return
	if body.is_mask:
		body.consume_mask()
		chase_target = null
		lose_target_timer.stop()
		print("Robot was fooled by the mask!")
		return
	if body.mask_escape_time > 0.0:
		return
	chase_target = body
	lose_target_timer.stop()

	print("Player Entered Scan Area 1")

func _on_scan_area_body_exited(body: Node2D) -> void:
	if body == chase_target:
		lose_target_timer.start()

func _on_lose_target_timer_timeout() -> void:
	chase_target = null

func _on_player_hiding_changed(is_hiding: bool) -> void:
	if is_hiding:
		chase_target = null
		lose_target_timer.stop()
		print("Player is hiding!")
	else:
		print("Player is no longer hiding!")

		if is_instance_valid(tracked_player):
			if scan_area.overlaps_body(tracked_player):
				chase_target = tracked_player
				lose_target_timer.stop()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if stun_time_left > 0.0:
		return
	if body.is_mask:
		body.consume_mask()
		if chase_target == body:
			chase_target = null
		lose_target_timer.stop()
		print("Robot was fooled by the mask!")
		return
	if body.mask_escape_time > 0.0:
		return
	if body.is_hiding:
		return
	if body.has_taser:
		body.consume_taser()
		stun_time_left = stun_duration
		chase_target = null
		investigating = false
		lose_target_timer.stop()
		velocity = Vector2.ZERO

		print("Player used the taser! Robot stunned!")
		return
		
	print("Robot caught the player!")
	get_tree().change_scene_to_file("res://Scenes/Caught.tscn")

func investigate(target_position: Vector2) -> void:
	investigation_target = target_position
	investigating = true

	chase_target = null
	lose_target_timer.stop()

	print("Robot 1 moving")

func update_facing() -> void:
	if velocity.x < -0.1 and moving_right:
		moving_right = false
		animated_sprite.play("move_left")
		animated_sprite.position.x = -28
		scan_area.position.x = scan_right_x - 48

	elif velocity.x > 0.1 and not moving_right:
		moving_right = true
		animated_sprite.play("move_right")
		animated_sprite.position.x = 10
		scan_area.position.x = scan_right_x
