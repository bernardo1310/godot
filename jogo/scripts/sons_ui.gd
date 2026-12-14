extends Node

const CLICK = preload("res://jogo/assets/audio/clique.wav")
const PAUSE = preload("res://jogo/assets/audio/pausa.wav")
var sound: AudioStreamPlayer2D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	sound = AudioStreamPlayer2D.new()
	sound.name = "AudioStreamPlayer2D"
	# Interface sounds remain centered and audible across scene changes.
	sound.attenuation = 0.0
	sound.panning_strength = 0.0
	sound.max_distance = 1000000.0
	sound.volume_db = -12.0
	add_child(sound)
	get_tree().node_added.connect(_on_node_added)

func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		node.pressed.connect(play_click)

func play_click() -> void:
	if sound.playing and sound.stream == PAUSE:
		return
	sound.stream = CLICK
	sound.play()

func play_pause() -> void:
	sound.stream = PAUSE
	sound.play()
