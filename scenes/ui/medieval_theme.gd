extends RefCounted

static func panel(color: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

static func create() -> Theme:
	var result := Theme.new()
	result.default_font_size = 20
	var gold := Color("e29a63")
	result.set_stylebox("panel", "PanelContainer", panel(Color("110b16"), gold))
	result.set_color("font_color", "Label", Color("f3e4c7"))
	result.set_color("font_color", "Button", Color("f3e4c7"))
	result.set_color("font_hover_color", "Button", Color.WHITE)
	result.set_color("font_focus_color", "Button", Color.WHITE)
	result.set_stylebox("normal", "Button", panel(Color("280e17"), Color("862632")))
	result.set_stylebox("hover", "Button", panel(Color("64182b"), gold))
	result.set_stylebox("pressed", "Button", panel(Color("370e22"), gold))
	result.set_stylebox("focus", "Button", panel(Color(0, 0, 0, 0), gold))
	return result

static func button(text: String, callback: Callable) -> Button:
	var result := Button.new()
	result.text = text
	result.custom_minimum_size = Vector2(300, 48)
	result.pressed.connect(callback)
	return result

