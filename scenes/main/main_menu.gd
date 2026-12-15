extends Control

const MedievalTheme = preload("res://scenes/ui/medieval_theme.gd")
const LEVELS: Array[String] = [
	"res://scenes/levels/Level01.tscn",
	"res://scenes/levels/Level02.tscn",
	"res://scenes/levels/Level03.tscn",
	"res://scenes/levels/Level04.tscn",
]
@onready var home: VBoxContainer = $Centro/Painel/Coluna/Inicio
@onready var levels: VBoxContainer = $Centro/Painel/Coluna/Fases
@onready var play_button: Button = $Centro/Painel/Coluna/Inicio/Jogar
@onready var phases_button: Button = $Centro/Painel/Coluna/Inicio/Fases

func _ready() -> void:
	get_tree().paused = false
	theme = MedievalTheme.create()
	play_button.pressed.connect(_start_level.bind(0))
	phases_button.pressed.connect(_show_levels.bind(true))
	$Centro/Painel/Coluna/Inicio/Sair.pressed.connect(_quit)
	for index in LEVELS.size():
		(levels.get_child(index) as Button).pressed.connect(_start_level.bind(index))
	$Centro/Painel/Coluna/Fases/Voltar.pressed.connect(_show_levels.bind(false))
	play_button.grab_focus()

func _show_levels(show_levels: bool) -> void:
	home.visible = not show_levels
	levels.visible = show_levels
	if show_levels:
		(levels.get_child(0) as Button).grab_focus()
	else:
		phases_button.grab_focus()

func _start_level(index: int) -> void:
	get_tree().change_scene_to_file(LEVELS[index])

func _quit() -> void:
	await get_tree().create_timer(0.10).timeout
	get_tree().quit()

