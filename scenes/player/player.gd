extends CharacterBody2D

signal died
signal health_changed(value: int, maximum: int)
signal launch_landed

@export var camera_right := 1760
@export var speed: float = 300.0
@export var jump_velocity: float = -420.0
@export var acceleration: float = 1800.0
@export var braking: float = 3000.0
@export var air_acceleration: float = 1200.0
@export var coyote_time: float = 0.10
@export var jump_buffer_time: float = 0.12
@export var max_health: int = 100
@export var attack_damage: int = 30
@export var attack_interval: float = 0.38
var health: int = 100
var is_dead: bool = false
var controls_enabled: bool = true
var floor_grace: float = 0.0
var jump_buffer: float = 0.0
var facing: float = 1.0
var attack_timer: float = 0.0
var struck := {}
var slash_timer: float = 0.0
var protection: float = 0.0
var hurt_timer: float = 0.0
var knockback: float = 0.0
var launched := false
const LAUNCH_DRAG := 780.0
const SWING_TIME := 0.34
const ACTIVE_START := 0.10
const ACTIVE_END := 0.22
var sound_played := false
var run_phase := 0.0
@onready var swing = $Golpe
@onready var animated_sprite: AnimatedSprite2D = $Sprite2D

func _ready() -> void:
	add_to_group("player")
	$Camera2D.limit_right = camera_right
	health = max_health
	animated_sprite.play("idle")

func play_coin_sound() -> void:
	$SomMoeda.play()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("atacar") and _can_attack():
		facing = -1.0 if get_global_mouse_position().x < global_position.x else 1.0
		attack()
		get_viewport().set_input_as_handled()

func _can_attack() -> bool:
	return controls_enabled and not is_dead and not launched and not get_tree().paused and attack_timer == 0.0 and hurt_timer == 0.0

func attack() -> void:
	if not _can_attack():
		return
	attack_timer = attack_interval
	slash_timer = SWING_TIME
	sound_played = false
	struck.clear()
	animated_sprite.flip_h = facing < 0.0
	animated_sprite.hide()
	swing.pose(0.0, facing, animated_sprite.modulate)

func _hit_active() -> void:
	var blade: Vector2 = swing.tip - swing.grip
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = blade.length() + 2.0 * shape.radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 2
	query.transform = Transform2D(blade.angle() - PI/2, to_global(swing.grip + blade * 0.5))
	for hit in get_world_2d().direct_space_state.intersect_shape(query, 32):
		var enemy = hit.collider
		if not struck.has(enemy) and enemy.is_in_group("enemies") and enemy.has_method("take_damage"):
			struck[enemy] = true
			enemy.take_damage(attack_damage, global_position.x)

func take_damage(amount: int, source_x: float, impulse := Vector2.ZERO) -> void:
	if is_dead or launched or not controls_enabled or get_tree().paused or protection > 0.0 or amount <= 0:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health, max_health)
	if impulse != Vector2.ZERO:
		_start_launch(impulse)
	if health == 0:
		die()
		return
	slash_timer = 0.0
	protection = 0.70
	if not launched:
		hurt_timer = 0.16
		knockback = 180.0 if global_position.x >= source_x else -180.0
	$SomDano.play()

func _start_launch(impulse: Vector2) -> void:
	launched = true
	velocity = impulse
	floor_grace = 0.0
	jump_buffer = 0.0
	slash_timer = 0.0
	_end_swing()
	facing = -signf(impulse.x)
	animated_sprite.flip_h = facing < 0
	animated_sprite.modulate = Color(2.5, 1.8, 1.4)
	animated_sprite.rotation = -facing * 0.35
	_set_pose("jump", 1)
	$Impacto.restart()

func _move_launch(delta: float) -> void:
	velocity += get_gravity() * delta
	velocity.x = move_toward(velocity.x, 0.0, LAUNCH_DRAG * delta)
	var speed_before := absf(velocity.x)
	move_and_slide()
	if is_on_wall():
		velocity.x = get_wall_normal().x * minf(240.0, speed_before * 0.35)
	if not is_on_floor():
		animated_sprite.modulate = Color(2.5, 1.8, 1.4) if protection > 0.63 else Color(1.45, 0.84, 0.75)
		# Inclina o corpo no impacto e o endireita na descida.
		var angle := 1.15 if velocity.y < 0 or is_dead else 0.0
		animated_sprite.rotation = move_toward(animated_sprite.rotation, -facing * angle, 5.5 * delta)
		_set_pose("jump", 1 if velocity.y < -100 else (2 if velocity.y < 90 else 3))
		return
	launched = false
	velocity = Vector2.ZERO
	$SomPouso.play()
	if not is_dead:
		animated_sprite.rotation = 0.0
		_set_pose("jump", 4)
		protection = maxf(protection, 0.18)
	launch_landed.emit()

func _physics_process(delta: float) -> void:
	if launched:
		_update_timers(delta)
		_move_launch(delta)
		return
	if not controls_enabled or is_dead:
		return
	_update_timers(delta)
	var grounded := is_on_floor()
	_handle_jump(delta, grounded)
	_handle_movement(delta, grounded)
	move_and_slide()
	if slash_timer > 0.0:
		var elapsed := SWING_TIME - slash_timer
		swing.pose(elapsed, facing, animated_sprite.modulate)
		if elapsed >= ACTIVE_START and elapsed < ACTIVE_END:
			if not sound_played:
				$SomAtaque.play()
				sound_played = true
			_hit_active()
	_handle_animation(grounded)

func _update_timers(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	slash_timer = maxf(0.0, slash_timer - delta)
	protection = maxf(0.0, protection - delta)
	hurt_timer = maxf(0.0, hurt_timer - delta)

	animated_sprite.modulate = Color(1, 0.6, 0.6, 0.55 + 0.4 * absf(sin(protection * 25))) if protection > 0 else Color.WHITE

func _handle_jump(delta: float, grounded: bool) -> void:
	floor_grace = coyote_time if grounded else maxf(0.0, floor_grace - delta)
	jump_buffer = maxf(0.0, jump_buffer - delta)
	if Input.is_action_just_pressed("jump"):
		jump_buffer = jump_buffer_time
	if not grounded:
		velocity += get_gravity() * delta
	if jump_buffer > 0.0 and floor_grace > 0.0:
		velocity.y = jump_velocity
		$SomPulo.play()
		jump_buffer = 0.0
		floor_grace = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y = -180.0

func _handle_movement(delta: float, grounded: bool) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	var rate := acceleration if grounded else air_acceleration
	if grounded and direction * velocity.x < 0.0:
		rate = braking
	if direction == 0.0:
		rate = braking if grounded else 2200.0
	velocity.x = knockback if hurt_timer > 0.0 else move_toward(velocity.x, direction * speed, rate * delta)
	if direction != 0 and slash_timer == 0.0 and hurt_timer == 0.0:
		facing = direction
		animated_sprite.flip_h = facing < 0.0

func _handle_animation(grounded: bool) -> void:
	if not grounded and is_on_floor():
		$SomPouso.play()
	if slash_timer > 0.0:
		return
	_end_swing()
	if is_on_floor() and not grounded:
		_set_pose("jump", 4)
		return
	if not is_on_floor():
		# Escolhe a pose pela velocidade vertical, incluindo saltos curtos.
		var frame := 2
		if velocity.y < -275:
			frame = 0
		elif velocity.y < -90:
			frame = 1
		elif velocity.y > 90:
			frame = 3
		_set_pose("jump", frame)
	elif absf(velocity.x) > 12.0 and hurt_timer == 0.0:
		# Um passo a cada 64 pixels realmente percorridos.
		var previous := int(run_phase)
		run_phase = fposmod(run_phase + absf(get_position_delta().x) / 16.0, 8.0)
		var frame := int(run_phase)
		if previous != frame and frame in [0, 4]:
			$SomPasso.play()
		_set_pose("run", frame)
	else:
		run_phase = 0.0
		animated_sprite.play("idle")

func _set_pose(animation: StringName, frame: int) -> void:
	animated_sprite.animation = animation
	animated_sprite.pause()
	animated_sprite.frame = frame

func _end_swing() -> void:
	swing.hide()
	animated_sprite.show()

func die() -> void:
	if is_dead or not controls_enabled:
		return
	is_dead = true
	_end_swing()
	if health != 0:
		health = 0
		health_changed.emit(health, max_health)
	$SomDerrota.play()
	controls_enabled = false
	if launched:
		await launch_landed
		var fade := create_tween().set_parallel()
		fade.tween_property(animated_sprite, "rotation", -facing * PI / 2, 0.14)
		fade.tween_property(animated_sprite, "position:y", -20.0, 0.14)
		fade.tween_property(animated_sprite, "modulate:a", 0.0, 0.30)
		await fade.finished
		died.emit()
		return
	velocity = Vector2.ZERO
	$CollisionShape2D.set_deferred("disabled", true)
	var camera := get_node_or_null("Camera2D") as Camera2D
	if camera:
		var camera_position := camera.global_position
		camera.top_level = true
		camera.global_position = camera_position
		camera.position_smoothing_enabled = false
	animated_sprite.stop()
	var start_y := position.y
	var death := create_tween()
	death.set_parallel(true)
	death.tween_property(animated_sprite, "modulate", Color(1.0, 0.25, 0.25), 0.15)
	death.tween_property(self, "position:y", start_y - 85.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	death.tween_property(animated_sprite, "rotation", -0.3 if animated_sprite.flip_h else 0.3, 0.3)
	death.chain().tween_property(self, "position:y", start_y + 35.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	death.parallel().tween_property(animated_sprite, "rotation", -1.6 if animated_sprite.flip_h else 1.6, 0.55)
	death.parallel().tween_property(animated_sprite, "modulate:a", 0.0, 0.55)
	await death.finished
	died.emit()

func finish() -> void:
	_end_swing()
	$SomVitoria.play()
	controls_enabled = false
	velocity = Vector2.ZERO
	slash_timer = 0.0
	animated_sprite.modulate = Color.WHITE
	animated_sprite.speed_scale = 1.0
	animated_sprite.play("idle")




