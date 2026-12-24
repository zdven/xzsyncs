extends Control

var heading: float = 0.0
var world_position = Vector2.ZERO
var region: int = 1
const LANDMARKS = [Vector2(-160,0),Vector2(0,-29),Vector2(0,10),Vector2(32,2),Vector2(-32,-30),Vector2(160,-13)]

func _draw() -> void:
	var radius = minf(size.x,size.y)*0.44
	var center = size*0.5
	if radius < 8.0:
		return
	draw_circle(center,radius,Color(0.035,0.09,0.12,0.85))
	for i in range(1,4):
		draw_arc(center,radius*float(i)/4.0,0,TAU,48,Color(0.65,0.8,0.74,0.14),1.0,true)
	draw_arc(center,radius,0,TAU,64,Color("bba77c"),2.0,true)
	for i in range(4):
		var a = float(i)*PI*0.5+heading
		var d = Vector2(sin(a),-cos(a))
		draw_line(center+d*(radius-5),center+d*(radius-12),Color("bba77c"),2.0,true)
	var north = Vector2(sin(heading),-cos(heading))
	draw_string(ThemeDB.fallback_font,center+north*(radius-15)+Vector2(-5,6),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e2d2ad"))
	for p in LANDMARKS:
		var v = (p-world_position).rotated(heading)/65.0*radius
		if v.length() < radius-7.0:
			draw_circle(center+v,3.5,Color("d6bd83"))
	draw_colored_polygon(PackedVector2Array([center+Vector2(0,-11),center+Vector2(-6,7),center+Vector2(0,4),center+Vector2(6,7)]),Color("d3f1ea"))
