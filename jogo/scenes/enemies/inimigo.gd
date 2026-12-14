extends CharacterBody2D

signal defeated
@export_enum("Bandido", "Esqueleto") var tipo: int = 0
@export var max_health: int = 60
@export var damage: int = 12
@export var speed: float = 58.0
@export var patrol_left: float = 0.0
@export var patrol_right: float = 400.0
var health: int
var is_dead: bool = false
var facing: float = -1.0
var clock: float = 0.0
var cooldown: float = 0.0
var windup: float = 0.0
var swing: float = 0.0
var stun: float = 0.0
var flash: float = 0.0
var knockback: float = 0.0
var footstep: float = 0.0
var target: Node2D

func _ready() -> void:
	health = max_health
	target = get_tree().get_first_node_in_group("player") as Node2D
	queue_redraw()

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	clock += delta
	cooldown = maxf(0.0, cooldown - delta)
	swing = maxf(0.0, swing - delta)
	stun = maxf(0.0, stun - delta)
	flash = maxf(0.0, flash - delta)
	footstep = maxf(0.0, footstep - delta)
	if not is_on_floor():
		velocity += get_gravity() * delta
	velocity.x = 0.0
	if not is_instance_valid(target) or target.is_dead or not target.controls_enabled:
		move_and_slide()
		queue_redraw()
		return
	var offset: Vector2 = target.global_position - global_position
	var nearby := absf(offset.y) < 38.0 and absf(offset.x) < 170.0
	if stun > 0.0:
		velocity.x = knockback
	elif windup > 0.0:
		windup = maxf(0.0, windup - delta)
		if windup == 0.0:
			_strike()
	elif nearby and absf(offset.x) <= 62.0:
		facing = -1.0 if offset.x < 0.0 else 1.0
		if cooldown == 0.0:
			windup = 0.38
			cooldown = 1.25
	else:
		if nearby:
			facing = -1.0 if offset.x < 0.0 else 1.0
		if global_position.x <= patrol_left:
			facing = 1.0
		elif global_position.x >= patrol_right:
			facing = -1.0
		if is_on_floor() and not _floor_ahead():
			facing *= -1.0
		velocity.x = facing * speed
	move_and_slide()
	global_position.x = clampf(global_position.x, patrol_left, patrol_right)
	if is_on_floor() and absf(velocity.x) > 5.0 and footstep == 0.0:
		$SomPasso.play()
		footstep = 0.38
	queue_redraw()

func _floor_ahead() -> bool:
	var start := global_position + Vector2(facing * 26.0, -8.0)
	var query := PhysicsRayQueryParameters2D.create(start, start + Vector2(0, 40), 1, [get_rid()])
	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _strike() -> void:
	swing = 0.18
	$SomAtaque.play()
	if not is_instance_valid(target) or target.is_dead:
		return
	var offset: Vector2 = target.global_position - global_position
	if absf(offset.x) <= 76.0 and absf(offset.y) < 42.0 and offset.x * facing >= -10.0:
		target.take_damage(damage, global_position.x)

func take_damage(amount: int, source_x: float) -> void:
	if is_dead or amount <= 0:
		return
	health = maxi(0, health - amount)
	flash = 0.18
	stun = 0.20
	windup = 0.0
	cooldown = maxf(cooldown, 0.55)
	knockback = 105.0 if global_position.x >= source_x else -105.0
	if health == 0:
		_die()
	else:
		$SomDano.play()
	queue_redraw()

func _die() -> void:
	is_dead = true
	remove_from_group("enemies")
	collision_layer = 0
	$CollisionShape2D.set_deferred("disabled", true)
	$SomMorte.play()
	defeated.emit()
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.42)
	fade.tween_callback(queue_free)

func _draw() -> void:
	var bob := sin(clock * 9.0) * 1.5 if absf(velocity.x) > 5.0 else sin(clock * 3.0)
	var stride := sin(clock * 10.0) * 7.0 if absf(velocity.x) > 5.0 else 0.0
	var armor := Color("883e49") if tipo == 0 else Color("b9b8a0")
	var dark := Color("302c3d")
	if flash > 0.0:
		armor = Color("ffe6cb")
	draw_set_transform(Vector2(0, bob), 0, Vector2(facing, 1))
	draw_line(Vector2(-8, -21), Vector2(-8 + stride, -3), dark, 9)
	draw_line(Vector2(8, -21), Vector2(8 - stride, -3), dark, 9)
	draw_rect(Rect2(-15 + stride, -6, 15, 6), dark)
	draw_rect(Rect2(2 - stride, -6, 15, 6), dark)
	draw_colored_polygon(PackedVector2Array([Vector2(-16, -47), Vector2(14, -47), Vector2(18, -22), Vector2(-15, -22)]), armor)
	draw_rect(Rect2(-16, -28, 32, 6), dark)
	draw_rect(Rect2(-4, -29, 8, 7), Color("d2ad62"))
	if tipo == 0:
		draw_colored_polygon(PackedVector2Array([Vector2(-18, -48), Vector2(-23, -19), Vector2(-10, -25), Vector2(-4, -47)]), Color("582e46"))
		draw_rect(Rect2(-13, -68, 27, 22), Color("5c6670"))
		draw_rect(Rect2(-16, -70, 30, 6), armor)
		draw_rect(Rect2(-10, -60, 26, 5), dark)
		draw_line(Vector2(2, -56), Vector2(2, -47), Color("a4a6a1"), 3)
	else:
		draw_circle(Vector2(0, -58), 14, armor)
		draw_rect(Rect2(-9, -61, 6, 6), dark)
		draw_rect(Rect2(5, -61, 6, 6), dark)
		draw_rect(Rect2(-5, -48, 15, 5), armor)
		for y in [-40, -34]:
			draw_line(Vector2(-10, y), Vector2(10, y), dark, 2)
	var blade_tip := Vector2(43, -57) if windup > 0 else Vector2(42, -30)
	if swing > 0:
		blade_tip = Vector2(65, -37)
		draw_arc(Vector2(0, -36), 63, -0.7, 0.7, 16, Color("efac69"), 4, true)
	draw_line(Vector2(11, -41), Vector2(27, -35), armor, 7)
	draw_line(Vector2(25, -35), blade_tip, Color("c7c9c0"), 5, true)
	draw_line(Vector2(21, -40), Vector2(31, -30), Color("d2ad62"), 4)
	draw_colored_polygon(PackedVector2Array([Vector2(-23, -44), Vector2(-9, -42), Vector2(-10, -22), Vector2(-18, -17), Vector2(-26, -25)]), Color("454855"))
	draw_line(Vector2(-19, -39), Vector2(-18, -23), armor, 3)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(-24, -83, 48, 6), Color("1d2930"))
	draw_rect(Rect2(-23, -82, 46.0 * float(health) / max_health, 4), Color("e68d75"))
	if windup > 0.0:
		draw_string(ThemeDB.fallback_font, Vector2(-4, -90), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("ffd47b"))
