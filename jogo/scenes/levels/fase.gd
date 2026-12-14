extends Node2D
@export var numero: int = 1
@export_file("*.tscn") var proxima_fase: String = ""
var moedas: int = 0
var total: int = 0
var inimigos_restantes: int = 0
var total_inimigos: int = 0
var encerrada: bool = false
@onready var player = $Personagem
@onready var hud = $HUD

func _ready() -> void:
	total = $Moedas.get_child_count()
	for coin in $Moedas.get_children():
		coin.collected.connect(_on_coin)
	total_inimigos = $Inimigos.get_child_count()
	inimigos_restantes = total_inimigos
	for enemy in $Inimigos.get_children():
		enemy.defeated.connect(_on_enemy_defeated)
	player.died.connect(_on_death)
	player.health_changed.connect(hud.update_health)
	$Saida.body_entered.connect(_on_exit)
	hud.configure(numero, total)
	hud.update_health(player.health, player.max_health)
	hud.update_enemies(inimigos_restantes, total_inimigos)
	hud.action.pressed.connect(_on_action)

func _on_coin() -> void:
	if encerrada:
		return
	moedas += 1
	player.get_node("SomMoeda").play()
	hud.update_coins(moedas, total)
	_update_goal()

func _on_enemy_defeated() -> void:
	if encerrada:
		return
	inimigos_restantes = maxi(0, inimigos_restantes - 1)
	hud.update_enemies(inimigos_restantes, total_inimigos)
	_update_goal()

func _update_goal() -> void:
	if moedas == total and inimigos_restantes == 0:
		$Saida/Visual.modulate = Color(0.3, 1.0, 0.5)
		hud.hint.text = "Caminho livre! Alcance a bandeira verde."
	elif moedas == total:
		hud.hint.text = "Moedas coletadas! Derrote os inimigos restantes."

func _on_exit(body: Node2D) -> void:
	if body != player or encerrada or player.is_dead:
		return
	if moedas < total or inimigos_restantes > 0:
		hud.hint.text = "Colete todas as moedas e derrote os inimigos para liberar a bandeira!"
		return
	encerrada = true
	player.finish()
	if proxima_fase.is_empty():
		hud.show_result("Vitória!", "Você venceu as três fases de Warrior Slasher!", "Jogar novamente")
	else:
		hud.show_result("Fase concluída!", "Inimigos derrotados e moedas coletadas.", "Próxima fase")

func _on_death() -> void:
	if encerrada:
		return
	encerrada = true
	hud.show_result("Você foi derrotado", "Tente novamente. Sua vida e os inimigos serão restaurados.", "Reiniciar fase")

func _on_action() -> void:
	if player.is_dead:
		get_tree().reload_current_scene()
	elif proxima_fase.is_empty():
		get_tree().change_scene_to_file("res://jogo/scenes/levels/level01.tscn")
	else:
		get_tree().change_scene_to_file(proxima_fase)
