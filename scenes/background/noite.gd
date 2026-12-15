extends Node2D

@onready var mountains := Node2D.new()
@onready var distant := Node2D.new()
@onready var bats := Node2D.new()
var clock := 0.0

func _ready() -> void:
	for layer in [mountains, distant, bats]:
		layer.z_index = -1
		add_child(layer)
	mountains.draw.connect(_peaks)
	distant.draw.connect(_skyline)
	bats.draw.connect(_flight)

func _process(delta: float) -> void:
	clock += delta
	var camera := get_viewport().get_camera_2d()
	if camera:
		var origin := camera.get_screen_center_position() - Vector2(512,288)
		mountains.position = (origin * Vector2(0.87,0.83)).round()
		distant.position = (origin * Vector2(0.59,0.56)).round()
		bats.position = origin.round()
	bats.queue_redraw()

func _peaks() -> void:
	for peak in [Vector2(320,98),Vector2(720,136),Vector2(1120,72)]:
		mountains.draw_set_transform(peak)
		mountains.draw_colored_polygon(PackedVector2Array([Vector2(-510,395),Vector2.ZERO,Vector2(480,350),Vector2(480,720),Vector2(-510,720)]),Color("1a233c"))
		mountains.draw_colored_polygon(PackedVector2Array([Vector2(-130,140),Vector2.ZERO,Vector2(115,119),Vector2(58,82),Vector2(71,133),Vector2(26,79),Vector2(30,153),Vector2(-8,100)]),Color("222f49"))
	mountains.draw_set_transform(Vector2.ZERO)
	for pos in [Vector2(513,84),Vector2(70,155),Vector2(1170,146)]:
		for i in 8:
			var half := int(sqrt(64-i*i))*6
			mountains.draw_rect(Rect2(pos.x+56-half,pos.y-i*4,half*2,4),Color("303e55"))
		mountains.draw_rect(Rect2(pos.x-28,pos.y-12,157,16),Color("29364c"))

func _skyline() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 352
	for i in 34:
		var x := i*52-28
		var y := rng.randi_range(290,443)
		var color := Color("13162d") if i%2 else Color("171e36")
		distant.draw_rect(Rect2(x,y,54,560),color)
		distant.draw_colored_polygon(PackedVector2Array([Vector2(x-6,y),Vector2(x+27,y-75),Vector2(x+60,y)]),color)
		distant.draw_rect(Rect2(x+26,y-95,2,25),color)
		distant.draw_rect(Rect2(x+28,y-93,20,7),color)
		if i%3 == 0:
			distant.draw_rect(Rect2(x+26,y+18,4,12),Color("523043"))
	for i in 42:
		var x := i*39
		var y := rng.randi_range(380,545)
		for j in 5:
			var w := 16+j*8
			distant.draw_colored_polygon(PackedVector2Array([Vector2(x-w,y+85+j*32),Vector2(x,y+j*32),Vector2(x+w,y+85+j*32)]),Color("0a1624"))
		distant.draw_rect(Rect2(x-30,y+206,60,450),Color("0a1624"))

func _flight() -> void:
	for i in 2:
		var x := fposmod(460.0 + 455*i-clock*(22+7*i),1140.0)-50
		var y := 124+28*i+sin(clock*1.3+i)*11
		bats.draw_set_transform(Vector2(x,y).round(),0,Vector2.ONE*(1.0-i*0.24))
		var lift := roundi(sin(clock*5+i)*13)
		for side in [-1,1]:
			for j in 10:
				var h := roundi((lift-9)*j/10.0)-mini(j,4)
				bats.draw_rect(Rect2(side*(6+j*4)-2,h,5,10-j),Color("0d1029"))
			bats.draw_rect(Rect2(side*5-1,-5,3,7),Color("0d1029"))
			bats.draw_rect(Rect2(side*3,2,2,2),Color("ffad54"))
		bats.draw_rect(Rect2(-6,5,13,7),Color("0d1029"))

func _draw() -> void:
	for floor_body in get_parent().get_node("Terreno").get_children():
		var width: float = floor_body.get_node("CollisionShape2D").shape.size.x
		draw_set_transform(floor_body.position)
		if floor_body.get_index() == 0 or width >= 350:
			_wall(0,-94,int(width),94)
			for x in range(0,int(width)-13,26):
				draw_rect(Rect2(x,-108,14,17),Color("16172a"))
			_tower(36,-207,76)
			_tower(int(width*0.9),-141,52)
			_tower(int(width*0.49),-178,98,true)
		else:
			_tower(int(width*0.73),-127,52)

func _wall(x: int, y: int, w: int, h: int) -> void:
	draw_rect(Rect2(x,y,w,h),Color("090b1b"))
	for row in range(0,h,14):
		for col in range(-14 if row%28 else 0,w,28):
			var a := maxi(0,col)
			var b := mini(col+26,w-2)
			if b<=a:
				continue
			var box := Rect2(x+a,y+row,b-a,mini(12,h-row))
			draw_rect(box,Color("191b30") if (row+col)%3 else Color("15172b"))
			draw_rect(Rect2(box.position,Vector2(box.size.x,2)),Color("23243a"))
	draw_rect(Rect2(x,y,w*0.24,h),Color("05051688"))

func _tower(x: int, top: int, w: int, gate := false) -> void:
	var half := w >> 1
	_wall(x-half,top,w,-top)
	var apex := top-w
	for i in range(0,w,7):
		var span := int(i*0.59)+5
		draw_rect(Rect2(x-span,apex+i,span*2,8),Color("090917"))
		draw_rect(Rect2(x-span+2,apex+i,span,5),Color("1d1022"))
		draw_rect(Rect2(x+2,apex+i,span-4,5),Color("481d2a"))
		draw_rect(Rect2(x+span-6,apex+i,4,5),Color("773135"))
		draw_rect(Rect2(x+(i%3)*6,apex+i,2,6),Color("150d20"))
	draw_rect(Rect2(x-2,apex-30,4,30),Color("906137"))
	draw_rect(Rect2(x+2,apex-28,27,13),Color("621c32"))
	draw_rect(Rect2(x+28,apex-25,17,5),Color("55172b"))
	draw_rect(Rect2(x+28,apex-17,13,4),Color("55172b"))
	var center := Vector2(x,top+35)
	for i in range(7,0,-1):
		draw_circle(center,i*6,Color("ff843309"))
	draw_rect(Rect2(x-11,top+21,22,33),Color("0a0b19"))
	draw_circle(Vector2(x,top+22),11,Color("0a0b19"))
	draw_circle(Vector2(x,top+22),7,Color("ff9825"))
	draw_rect(Rect2(x-7,top+22,14,27),Color("ffc147"))
	draw_rect(Rect2(x-1,top+13,3,37),Color("24192a"))
	draw_rect(Rect2(x-8,top+33,17,3),Color("24192a"))
	if gate:
		for i in [36,30,23]:
			var color: Color = {36:Color("090a18"),30:Color("222137"),23:Color("100b1a")}[i]
			draw_circle(Vector2(x,-52),i,color)
			draw_rect(Rect2(x-i,-52,2*i,52),color)
		for i in range(-18,22,6):
			draw_rect(Rect2(x+i,-64,3,64),Color("231122"))
		for side in [-1,1]:
			var lamp := Vector2(x+side*75,-88)
			for radius in range(42,0,-3):
				draw_circle(lamp,radius,Color("ff82230c"))
			draw_rect(Rect2(lamp-Vector2(7,7),Vector2(14,14)),Color("ff8725"))
			draw_rect(Rect2(lamp-Vector2(4,4),Vector2(8,8)),Color("ffe878"))


