extends CharacterBody2D

signal health_changed(value: int, maximum: int)
signal defeated

enum State { INTRO, CHASE, WINDUP, STRIKE, RECOVER, RAGE, DEAD }
enum Attack { PUNCH, CHARGE, QUAKE }

@export var max_health := 540
@export var speed := 130.0
@export var arena_width := 1440.0
const REACH := [165.0, 0.0, 204.0]
const DAMAGE := [26, 23, 30]
# Velocidade inicial do arremesso para soco, investida e tremor.
const LAUNCH := [Vector2(570, -285), Vector2(880, -265), Vector2(425, -340)]
const WARNING := ["SOCO", "INVESTIDA", "TREMOR"]
const PREPARE := [0.72, 0.83, 0.94]
const ACTIVE := [0.16, 0.52, 0.15]
const CHARGE_SPEED := 680.0
const BRAKE_TIME := 0.20
var state := State.INTRO
var attack := Attack.CHARGE
var health: int
var facing := -1.0
var timer := 1.1
var furious := false
var hit := false
var flash := 0.0
var next_melee := Attack.PUNCH
var since_charge := 0
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var target = get_tree().get_first_node_in_group("player")

func _ready() -> void:
	health = max_health
	sprite.play("idle")

func _physics_process(delta: float) -> void:
	if state == State.DEAD or not target.controls_enabled:
		return
	timer = maxf(timer - delta, 0.0)
	flash = maxf(flash - delta, 0.0)
	velocity.x = 0.0
	if not is_on_floor():
		velocity += get_gravity() * delta
	var dx: float = target.position.x - position.x
	match state:
		State.INTRO, State.RAGE, State.RECOVER:
			if timer <= 0.0:
				$Aviso.hide()
				state = State.CHASE
		State.CHASE:
			facing = signf(dx) if absf(dx) > 1 else facing
			sprite.flip_h = facing < 0
			if not furious and health <= max_health / 2:
				furious = true
				state = State.RAGE
				timer = 0.85
				$Aviso.text = "FÚRIA"
				$Aviso.show()
				sprite.play("furia")
			elif absf(dx) > 370:
				_walk()
			elif absf(dx) > 222 or since_charge >= 2:
				_prepare(Attack.CHARGE)
			elif absf(dx) <= 125:
				_prepare(next_melee)
				next_melee = Attack.QUAKE if next_melee == Attack.PUNCH else Attack.PUNCH
			else:
				_walk()
		State.WINDUP:
			$Perigo.modulate.a = 0.72 + 0.28 * cos(timer * 24)
			if timer <= 0:
				_strike()
		State.STRIKE:
			if timer <= 0:
				_recover()
	if state == State.STRIKE and attack == Attack.CHARGE:
		velocity.x = facing * CHARGE_SPEED
		if hit:
			velocity.x *= timer / BRAKE_TIME
	move_and_slide()
	position.x = clampf(position.x, 70, arena_width - 70)
	if state == State.STRIKE and not hit:
		_check_impact()
	sprite.modulate = Color(2.4, 1.7, 1.4) if flash > 0 else (Color(1.25,0.8,0.74) if furious else Color.WHITE)

func _walk() -> void:
	sprite.play("andar")
	velocity.x = facing * speed * (1.4 if furious else 1.0)

func _prepare(kind: Attack) -> void:
	attack = kind
	state = State.WINDUP
	timer = PREPARE[kind] * (0.78 if furious else 1.0)
	sprite.play("preparar" if kind == Attack.CHARGE else "erguer")
	$Aviso.text = WARNING[kind]
	$Aviso.show()
	# A faixa marca o alcance do ataque com a direção já travada.
	var reach: float = REACH[kind]
	if kind == Attack.CHARGE:
		reach = CHARGE_SPEED * ACTIVE[kind] + 65
	var left := -reach if kind == Attack.QUAKE or facing < 0 else -32.0
	var right := reach if kind == Attack.QUAKE or facing > 0 else 32.0
	$Perigo.position.x = maxf(-position.x, left)
	$Perigo.size.x = minf(arena_width - position.x, right) - $Perigo.position.x
	$Perigo.show()

func _strike() -> void:
	state = State.STRIKE
	hit = false
	timer = ACTIVE[attack]
	$Aviso.hide()
	$Perigo.hide()
	if attack == Attack.QUAKE:
		$Tremor.position.x = $Perigo.position.x + $Perigo.size.x / 2
		$Tremor.emission_rect_extents.x = $Perigo.size.x / 2
		$Tremor.restart()
	$Impacto.play()
	sprite.play("correr" if attack == Attack.CHARGE else "impacto")

func _check_impact() -> void:
	var gap: Vector2 = target.position - position
	var front := gap.x * facing
	var contact := false
	match attack:
		Attack.PUNCH:
			contact = front >= -32 and front <= REACH[attack] and gap.y > -63
		Attack.CHARGE:
			contact = front >= -32 and front <= 65 and gap.y > -45
		Attack.QUAKE:
			contact = absf(gap.x) <= REACH[attack] and gap.y > -16
	if contact:
		hit = true
		if attack == Attack.CHARGE:
			timer = minf(timer, BRAKE_TIME)
		var impulse: Vector2 = LAUNCH[attack]
		# A investida carrega o jogador no sentido da corrida mesmo se os corpos se cruzarem.
		impulse.x *= facing if attack == Attack.CHARGE or is_zero_approx(gap.x) else signf(gap.x)
		target.take_damage(DAMAGE[attack] + (5 if furious else 0), position.x, impulse)

func _recover() -> void:
	state = State.RECOVER
	since_charge = 0 if attack == Attack.CHARGE else since_charge + 1
	timer = 0.86 if furious else 1.16
	sprite.play("recuperar")

func take_damage(amount: int, _source_x: float) -> void:
	if state == State.DEAD or amount <= 0:
		return
	# A armadura reduz o dano durante a preparação e a execução.
	var guarded := state in [State.WINDUP, State.STRIKE, State.RAGE]
	health = maxi(0, health - (ceili(amount * 0.5) if guarded else amount))
	flash = 0.11
	health_changed.emit(health, max_health)
	if health > 0:
		$Dano.play()
		return
	state = State.DEAD
	remove_from_group("enemies")
	collision_layer = 0
	$CollisionShape2D.set_deferred("disabled", true)
	$Aviso.hide()
	$Perigo.hide()
	sprite.modulate = Color.WHITE
	$Morte.play()
	sprite.play("derrota")
	await sprite.animation_finished
	defeated.emit()
