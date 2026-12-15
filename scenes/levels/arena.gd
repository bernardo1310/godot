extends "res://scenes/levels/fase.gd"

@onready var boss = $Fredao

func _ready() -> void:
	player.get_node("Camera2D").position.x = 0
	hud.configure(numero, 0)
	hud.counter.text = "FASE FINAL   /   PÁTIO DO CASTELO"
	hud.enemy_counter.hide()
	hud.hint.text = "Saia da faixa vermelha e contra-ataque depois do impacto."
	hud.update_health(player.health, player.max_health)
	hud.action.pressed.connect(_on_action)
	_on_boss_health(boss.health, boss.max_health)

func _on_boss_health(value: int, maximum: int) -> void:
	$HUD/Chefe/Vida.max_value = maximum
	$HUD/Chefe/Vida.value = value
	$HUD/Chefe/Nome.text = "FREDÃO     %d / %d" % [value, maximum]
	if value <= maximum / 2:
		hud.hint.text = "Fredão está mais rápido! Pule para evitar o tremor."

func _on_victory() -> void:
	if encerrada or player.is_dead:
		return
	encerrada = true
	player.finish()
	$HUD/Chefe.hide()
	hud.show_result("Vitória!", "Fredão caiu. Você conquistou o castelo!", "Jogar novamente")

func _on_death() -> void:
	$HUD/Chefe.hide()
	super._on_death()
