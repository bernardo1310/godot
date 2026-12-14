extends CharacterBody2D
signal died
signal health_changed(value: int, maximum: int)
@export var speed: float = 300.0
@export var jump_velocity: float = -420.0
@export var acceleration: float = 1800.0
@export var braking: float = 2200.0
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
var slash_timer: float = 0.0
var protection: float = 0.0
var hurt_timer: float = 0.0
var knockback: float = 0.0
var step_timer: float = 0.0
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	add_to_group("player")
	health = max_health
	animated_sprite.play("idle")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("atacar") and controls_enabled and not is_dead and attack_timer == 0.0:
		facing = -1.0 if get_global_mouse_position().x < global_position.x else 1.0
		attack()
		get_viewport().set_input_as_handled()

func attack() -> void:
	if is_dead or not controls_enabled or get_tree().paused or attack_timer > 0.0:
		return
	attack_timer = attack_interval
	slash_timer = 0.18
	animated_sprite.flip_h = facing < 0.0
	$SomAtaque.play()
	# Query once per swing: each enemy receives at most one hit per click.
	var shape := RectangleShape2D.new()
	shape.size = Vector2(88, 62)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 2
	query.transform = Transform2D(0, global_position + Vector2(facing * 47.0, -33.0))
	for hit in get_world_2d().direct_space_state.intersect_shape(query, 32):
		var enemy = hit.collider
		if enemy.is_in_group("enemies") and enemy.has_method("take_damage"):
			enemy.take_damage(attack_damage, global_position.x)
	queue_redraw()

func take_damage(amount: int, source_x: float) -> void:
	if is_dead or not controls_enabled or get_tree().paused or protection > 0.0 or amount <= 0:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health, max_health)
	if health == 0:
		die()
		return
	protection = 0.70
	hurt_timer = 0.16
	knockback = 180.0 if global_position.x >= source_x else -180.0
	$SomDano.play()

func _physics_process(delta: float) -> void:
	if not controls_enabled or is_dead:
		return
	attack_timer = maxf(0.0, attack_timer - delta)
	slash_timer = maxf(0.0, slash_timer - delta)
	protection = maxf(0.0, protection - delta)
	hurt_timer = maxf(0.0, hurt_timer - delta)
	step_timer = maxf(0.0, step_timer - delta)
	animated_sprite.modulate = Color(1, 0.6, 0.6, 0.55 + 0.4 * absf(sin(protection * 25))) if protection > 0 else Color.WHITE
	var grounded := is_on_floor()
	floor_grace = coyote_time if grounded else maxf(0.0, floor_grace - delta)
	jump_buffer = maxf(0.0, jump_buffer - delta)
	if Input.is_action_just_pressed("pular"):
		jump_buffer = jump_buffer_time
	if not grounded:
		velocity += get_gravity() * delta
	if jump_buffer > 0.0 and floor_grace > 0.0:
		velocity.y = jump_velocity
		$SomPulo.play()
		jump_buffer = 0.0
		floor_grace = 0.0
	if Input.is_action_just_released("pular") and velocity.y < -180.0:
		velocity.y = -180.0
	var direction := Input.get_axis("mover_esquerda", "mover_direita")
	var rate := acceleration if grounded else air_acceleration
	if direction == 0.0:
		rate = braking
	velocity.x = knockback if hurt_timer > 0.0 else move_toward(velocity.x, direction * speed, rate * delta)
	if direction != 0 and slash_timer == 0.0:
		facing = direction
		animated_sprite.flip_h = facing < 0.0
	move_and_slide()
	if not grounded and is_on_floor():
		$SomPouso.play()
	if is_on_floor() and absf(velocity.x) > 40.0 and step_timer == 0.0:
		$SomPasso.play()
		step_timer = 0.30
	if not is_on_floor():
		animated_sprite.play("jump")
	elif absf(velocity.x) > 10.0:
		animated_sprite.play("run")
		animated_sprite.speed_scale = clampf(absf(velocity.x) / speed, 0.5, 1.3)
	else:
		animated_sprite.play("idle")
	if not is_on_floor() or absf(velocity.x) <= 10.0:
		animated_sprite.speed_scale = 1.0
	queue_redraw()

func _draw() -> void:
	if slash_timer <= 0 or is_dead:
		return
	var angle := 0.0 if facing > 0 else PI
	var opacity := slash_timer / 0.18
	draw_arc(Vector2(0, -35), 70, angle - 0.85, angle + 0.85, 24, Color(1.0, 0.88, 0.53, opacity), 7, true)
	draw_arc(Vector2(0, -35), 56, angle - 0.65, angle + 0.65, 20, Color(1, 1, 0.86, opacity * 0.6), 3, true)
	var blade := Vector2(64 * facing, -35 + (1.0 - opacity) * 30 - 15)
	draw_line(Vector2(facing * 16, -35), blade, Color(0.92, 0.94, 1.0, opacity), 5, true)

func die() -> void:
	if is_dead or not controls_enabled:
		return
	is_dead = true
	if health != 0:
		health = 0
		health_changed.emit(health, max_health)
	$SomDerrota.play()
	controls_enabled = false
	velocity = Vector2.ZERO
	queue_redraw()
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
	$SomVitoria.play()
	controls_enabled = false
	velocity = Vector2.ZERO
	slash_timer = 0.0
	animated_sprite.modulate = Color.WHITE
	animated_sprite.speed_scale = 1.0
	animated_sprite.play("idle")
	queue_redraw()
