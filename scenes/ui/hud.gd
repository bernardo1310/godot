extends CanvasLayer

const MedievalTheme = preload("res://scenes/ui/medieval_theme.gd")
const MAIN_MENU := "res://scenes/main/Main.tscn"
var counter: Label
var hint: Label
var overlay: ColorRect
var title: Label
var message: Label
var action: Button
var pause_overlay: ColorRect
var pause_button: Button
var resume_button: Button
var screen: Control
var level_number: int
var health_label: Label
var health_bar: ProgressBar
var enemy_counter: Label

func configure(number: int, total: int) -> void:
	# Only the phase HUD keeps processing while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	level_number = number
	screen = Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.theme = MedievalTheme.create()
	add_child(screen)
	var bar := PanelContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	bar.offset_left = 16
	bar.offset_top = 12
	bar.offset_right = 492
	bar.add_theme_stylebox_override("panel", MedievalTheme.panel(Color("0c1023d9"), Color("4d526c")))
	screen.add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	bar.add_child(row)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(column)
	counter = Label.new()
	counter.add_theme_font_size_override("font_size", 20)
	column.add_child(counter)
	counter.text = "FASE %d   |   MOEDAS 0 / %d" % [number, total]
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 14)
	column.add_child(stats)
	health_label = Label.new()
	health_label.add_theme_font_size_override("font_size", 18)
	stats.add_child(health_label)
	health_bar = ProgressBar.new()
	health_bar.custom_minimum_size = Vector2(112, 18)
	health_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	health_bar.show_percentage = false
	health_bar.add_theme_stylebox_override("background", MedievalTheme.panel(Color("2c303b"), Color("6b8073")))
	health_bar.add_theme_stylebox_override("fill", MedievalTheme.panel(Color("c52e40"), Color("ff8664")))
	stats.add_child(health_bar)
	enemy_counter = Label.new()
	enemy_counter.add_theme_font_size_override("font_size", 18)
	stats.add_child(enemy_counter)
	hint = Label.new()
	hint.text = "A/D: andar | Espaço: pular | Mouse 1: atacar"
	hint.add_theme_font_size_override("font_size", 16)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	hint.offset_left = -460
	hint.offset_right = 460
	hint.offset_top = -46
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_constant_override("outline_size", 6)
	hint.add_theme_color_override("font_outline_color",Color("080918"))
	screen.add_child(hint)
	pause_button = MedievalTheme.button("Pausar  [Esc/P]", _toggle_pause)
	pause_button.custom_minimum_size = Vector2(180, 48)
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left = -196
	pause_button.offset_right = -16
	pause_button.offset_top = 12
	screen.add_child(pause_button)
	overlay = _make_overlay()
	var result_box := _make_box(overlay)
	title = _label("", 34)
	result_box.add_child(title)
	message = _label("", 18)
	result_box.add_child(message)
	action = Button.new()
	action.custom_minimum_size = Vector2(320, 48)
	result_box.add_child(action)
	result_box.add_child(MedievalTheme.button("Menu inicial", _main_menu))
	result_box.add_child(MedievalTheme.button("Sair do jogo", _quit))
	pause_overlay = _make_overlay()
	var pause_box := _make_box(pause_overlay)
	pause_box.add_child(_label("Jogo pausado", 34))
	pause_box.add_child(_label("Sua aventura espera por você.", 18))
	resume_button = MedievalTheme.button("Continuar", _toggle_pause)
	pause_box.add_child(resume_button)
	pause_box.add_child(MedievalTheme.button("Reiniciar fase", _restart))
	pause_box.add_child(MedievalTheme.button("Menu inicial", _main_menu))
	pause_box.add_child(MedievalTheme.button("Sair do jogo", _quit))

func _make_overlay() -> ColorRect:
	var result := ColorRect.new()
	result.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result.color = Color(0.05, 0.01, 0.04, 0.80)
	screen.add_child(result)
	result.hide()
	return result

func _make_box(parent: Control) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	return box

func _label(text: String, size: int) -> Label:
	var result := Label.new()
	result.text = text
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.add_theme_font_size_override("font_size", size)
	return result

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_P):
		_toggle_pause()
		get_viewport().set_input_as_handled()

func _toggle_pause() -> void:
	if get_parent().encerrada or not get_parent().player.controls_enabled:
		return
	var pausing := not get_tree().paused
	get_tree().paused = pausing
	get_node("/root/SonsUI").play_pause()
	pause_overlay.visible = pausing
	if pausing:
		resume_button.grab_focus()
	else:
		pause_button.grab_focus()

func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU)

func _quit() -> void:
	for sound in get_parent().find_children("*", "AudioStreamPlayer2D", true, false):
		(sound as AudioStreamPlayer2D).stop()
	get_tree().paused = true
	await get_tree().create_timer(0.18, true).timeout
	get_tree().quit()

func update_coins(value: int, total: int) -> void:
	counter.text = "FASE %d   |   MOEDAS %d / %d" % [level_number, value, total]
	if value == total:
		hint.text = "Todas coletadas! Vá até a bandeira verde para concluir."

func show_result(heading: String, detail: String, button_text: String) -> void:
	pause_button.disabled = true
	title.modulate = Color("ff5959") if get_parent().player.is_dead else Color("ffcb68")
	title.text = heading
	message.text = detail
	action.text = button_text
	overlay.show()
	action.grab_focus()

func update_health(value: int, maximum: int) -> void:
	health_label.text = "VIDA %d/%d" % [value, maximum]
	health_bar.max_value = maximum
	health_bar.value = value

func update_enemies(remaining: int, total: int) -> void:
	enemy_counter.text = "INIMIGOS %d/%d" % [total - remaining, total]



