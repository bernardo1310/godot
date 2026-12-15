extends Node2D

# Recortes do primeiro quadro do próprio cavaleiro, em coordenadas da folha.
const SHEET := preload("res://assets/characters/spritesheet_idle.png")
const TORSO := [80,120, 270,120, 270,287, 344,305, 344,410, 289,451, 263,441, 255,382, 150,382, 154,313, 107,297, 107,243, 80,228]
const ARM := [107,297, 118,264, 149,251, 178,272, 180,311, 151,348, 142,404, 118,403, 99,384, 90,339]
const SWORD := [78,366, 125,396, 150,374, 171,381, 161,400, 310,465, 316,488, 283,485, 148,435, 143,449, 125,441, 129,423, 78,396]
const BACK_LEG := [128,519, 128,475, 146,445, 188,445, 189,465, 176,485, 176,519]
const FRONT_LEG := [214,515, 215,456, 246,468, 251,486, 276,502, 276,515]
var elapsed := 0.0
var direction := 1.0

func pose(time: float, side: float, tint: Color) -> void:
	elapsed = time
	direction = side
	modulate = tint
	_update_pose()
	visible = true
	queue_redraw()

func _part(coords: Array, pivot: Vector2, at: Vector2, angle := 0.0, stretch := Vector2.ONE) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		var source := Vector2(coords[i], coords[i+1])
		points.append(at + ((source - pivot) * stretch).rotated(angle))
		uv.append(source / Vector2(SHEET.get_size()))
	draw_colored_polygon(points, Color.WHITE, uv, SHEET)

var grip := Vector2.ZERO
var tip := Vector2.ZERO
var arm_angle := 0.0
var angle := 0.0
var length_scale := 1.0
var power := 0.0
var shoulder := Vector2.ZERO
var hand := Vector2.ZERO
var hip := Vector2.ZERO
var lean := 0.0

func _update_pose() -> void:
	var wind := smoothstep(0.0, 0.10, elapsed)
	var cut := smoothstep(0.10, 0.22, elapsed)
	var recover := smoothstep(0.22, 0.34, elapsed)
	power = wind - recover
	var reach := cut - recover
	var shift := Vector2(-18*power + 53*reach, 9*power + 5*reach)
	hip = Vector2(199,375) + shift
	lean = -0.12*power + 0.34*reach
	shoulder = hip + Vector2(-56,-85).rotated(lean)
	arm_angle = -1.12*power - 0.59*reach
	hand = shoulder + Vector2(-17,101).rotated(arm_angle)
	angle = 0.43 - 1.67*power + 1.76*reach
	length_scale = 1.0 + 0.81*power
	grip = (hand - Vector2(196,521)) * Vector2(direction,1) * 0.14
	tip = grip + Vector2.from_angle(angle) * Vector2(direction,1) * 204.0 * length_scale * 0.14

func _draw() -> void:
	draw_set_transform(Vector2(-196, -521) * Vector2(direction, 1) * 0.14, 0, Vector2(direction, 1)*0.14)
	var front := Vector2(236+42*power,510)
	# As botas continuam apoiadas enquanto o tronco avança.
	draw_line(hip+Vector2(22,0),front-Vector2(0,24),Color("191828"),43)
	draw_line(hip+Vector2(22,0),front-Vector2(0,24),Color("434152"),27)
	draw_line(hip-Vector2(20,0),Vector2(151,476),Color("191828"),53)
	draw_line(hip-Vector2(20,0),Vector2(151,476),Color("413e51"),35)
	_part(BACK_LEG,Vector2(149,519),Vector2(149,519))
	_part(FRONT_LEG,Vector2(236,510),front)
	_part(TORSO,Vector2(199,375),hip,lean)
	_part(ARM,Vector2(143,290),shoulder,arm_angle)
	if elapsed >= 0.1 and elapsed < 0.265:
		var alpha := (1.0 - smoothstep(0.205,0.265,elapsed)) * minf(1.0,smoothstep(0.10,0.15,elapsed))
		for i in 12:
			var a := angle - i*0.105
			var radius := 358.0 - i*6
			draw_arc(hand,radius,a-0.115,a,4,Color(1,0.73,0.31,alpha*(12-i)/15),24-i*1.6,true)
			draw_arc(hand,radius+10,a-0.115,a,4,Color(1,1,0.88,alpha*(12-i)/12),7,true)
	_part(SWORD,Vector2(126,391),hand,angle-0.445,Vector2(length_scale,1.0+0.3*power))


