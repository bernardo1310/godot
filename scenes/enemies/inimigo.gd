extends CharacterBody2D

signal defeated
enum State { PATROL, CHASE, WINDUP, STRIKE, RECOVER, HURT, DEAD }
@export_enum("Sentinela Enferrujado", "Saqueador da Névoa") var tipo := 0
@export var max_health := 60
@export var damage := 12
@export var patrol_left := 0.0
@export var patrol_right := 400.0
var health: int
var facing := -1.0
var state := State.PATROL
var remaining := 0.0
var landed := false
var step := 0.0
var stride := 1
var target
@onready var rogue := tipo == 1
@onready var art: Sprite2D = $Sprite2D

func _ready() -> void:
	health = max_health
	target = get_tree().get_first_node_in_group("player")
	art.texture = preload("res://assets/characters/saqueador.png") if rogue else preload("res://assets/characters/sentinela.png")
	$CollisionShape2D.shape = RectangleShape2D.new()
	$CollisionShape2D.shape.size = Vector2(23, 54) if rogue else Vector2(34, 59)
	$CollisionShape2D.position.y = -$CollisionShape2D.shape.size.y / 2
	_pose()

func _enter(next: State, time := 0.0) -> void:
	state = next
	remaining = time
	if state == State.STRIKE:
		landed = false
		$SomAtaque.play()

func _physics_process(delta: float) -> void:
	if state == State.DEAD or not is_instance_valid(target) or not target.controls_enabled:
		return
	remaining = maxf(0, remaining - delta)
	if remaining == 0:
		match state:
			State.WINDUP: _enter(State.STRIKE, 0.31 if rogue else 0.16)
			State.STRIKE: _enter(State.RECOVER, 0.48 if rogue else 0.84)
			State.RECOVER, State.HURT: _enter(State.PATROL)
	var gap: Vector2 = target.global_position - global_position
	match state:
		State.PATROL, State.CHASE:
			var on_platform: bool = target.position.x >= patrol_left - 95 and target.position.x <= patrol_right + 30
			var near: bool = on_platform and absf(gap.y) < 50 and absf(gap.x) < (215 if rogue else 185)
			if near:
				state = State.CHASE
				facing = -1 if gap.x < 0 else 1
				if absf(gap.x) <= (135 if rogue else 58) and is_on_floor():
					_enter(State.WINDUP, 0.44 if rogue else 0.55)
			else:
				state = State.PATROL
				if position.x <= patrol_left:
					facing = 1
				elif position.x >= patrol_right:
					facing = -1
			velocity.x = facing * (92 if rogue else 52) * (1.55 if near else 1.0)
			if state == State.WINDUP:
				velocity.x = 0
		State.STRIKE:
			velocity.x = facing * (485 if rogue else 62)
		State.RECOVER:
			velocity.x = move_toward(velocity.x, 0, 3100 * delta) if rogue else 0.0
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	# Cada intervalo fica dentro de uma única plataforma, inclusive durante a investida.
	position.x = clampf(position.x, patrol_left, patrol_right)
	if state == State.STRIKE and not landed:
		var offset: Vector2 = target.global_position - global_position
		var front := offset.x * facing
		if front >= -10 and front <= (47 if rogue else 66) and absf(offset.y) < 38:
			landed = true
			target.take_damage(damage, global_position.x)
	step -= delta
	if state in [State.PATROL, State.CHASE] and step <= 0 and is_on_floor():
		stride = 3 - stride
		step = 0.13 if rogue else 0.23
		if stride == 2:
			$SomPasso.play()
	_pose()

func _pose() -> void:
	art.flip_h = facing < 0
	art.frame = [stride, stride, 3, 4, 5, 6, 7][state]
	if state == State.RECOVER and remaining < 0.18:
		art.frame = 0
	art.position.x = facing * 15 if state == State.STRIKE else 0.0
	art.modulate = Color(2.6, 1.4, 1.2) if state == State.HURT else Color.WHITE
	queue_redraw()

func take_damage(amount: int, source_x: float) -> void:
	if state == State.DEAD or amount <= 0:
		return
	health = maxi(0, health - amount)
	if health > 0:
		_enter(State.HURT, 0.19)
		velocity.x = 85 if global_position.x >= source_x else -85
		$SomDano.play()
		_pose()
		return
	_enter(State.DEAD)
	_pose()
	remove_from_group("enemies")
	collision_layer = 0
	$CollisionShape2D.set_deferred("disabled", true)
	$SomMorte.play()
	defeated.emit()
	var fall := create_tween()
	fall.tween_property(art, "rotation", -1.5 * facing, 0.3)
	fall.tween_property(art, "modulate:a", 0.0, 0.38)
	fall.tween_callback(queue_free)

func _draw() -> void:
	if state == State.DEAD:
		return
	var accent := Color("85fff2") if rogue else Color("ffac58")
	draw_rect(Rect2(-22,-81,44,6), Color("170f20"))
	draw_rect(Rect2(-21,-80,42.0 * health / max_health,4), accent)
	if state == State.WINDUP:
		draw_string(ThemeDB.fallback_font, Vector2(-4,-85), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, accent)
	elif state == State.STRIKE:
		draw_set_transform(Vector2(0,-30), 0, Vector2(facing,1))
		if rogue:
			draw_line(Vector2(-65,3), Vector2(34,1), accent, 2)
		else:
			draw_arc(Vector2.ZERO, 52, -1.1, 0.72, 18, accent, 4, true)

