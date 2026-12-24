extends Control

var player_position: Vector2

func _draw() -> void:
	var area = Rect2(Vector2(12,12),size-Vector2(24,24))
	draw_rect(area,Color("192f35"))
	for i in range(1,8):
		var x = area.position.x + area.size.x*i/8.0
		var y = area.position.y + area.size.y*i/8.0
		draw_line(Vector2(x,area.position.y),Vector2(x,area.end.y),Color(0.7,0.8,0.7,0.09))
		draw_line(Vector2(area.position.x,y),Vector2(area.end.x,y),Color(0.7,0.8,0.7,0.09))
	var font = ThemeDB.fallback_font
	for point in [[Vector2(-160,0),"Lembah Bambu"],[Vector2(0,-29),"Qingyun"],[Vector2(32,2),"Hutan Roh"],[Vector2(-32,-30),"Altar Awan"],[Vector2(160,0),"Reruntuhan Langit"]]:
		var pos = area.position+(point[0]+Vector2(240,80))/Vector2(480,160)*area.size
		draw_circle(pos,5,Color("d9c28c"))
		draw_string(font,pos+Vector2(9,-7),point[1],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e7e5d9"))
	var current = area.position+(player_position+Vector2(240,80))/Vector2(480,160)*area.size
	draw_circle(current,9,Color("a3d8e4"))
	draw_arc(current,13,0,TAU,24,Color("e4f4fc"),2)
	draw_string(font,area.position+Vector2(10,20),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,18)
