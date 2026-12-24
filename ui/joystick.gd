extends Control

signal moved(axis: Vector2)
var finger: int = -1
var axis = Vector2.ZERO
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
func _draw() -> void:
	var r = minf(size.x,size.y)*0.42
	draw_circle(size/2,r,Color(0.12,0.2,0.26,0.57))
	draw_arc(size/2,r,0,TAU,48,Color(0.76,0.77,0.67,0.65),2)
	draw_circle(size/2+axis*r*0.72,r*0.39,Color(0.72,0.78,0.79,0.65))
func update_axis(pos: Vector2) -> void:
	axis = ((pos-size/2)/(minf(size.x,size.y)*0.42)).limit_length()
	moved.emit(axis)
	queue_redraw()
func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and finger == -1:
			finger = event.index
			update_axis(event.position)
		elif not event.pressed and finger == event.index:
			finger = -1
			update_axis(size/2)
		accept_event()
	elif event is InputEventScreenDrag and event.index == finger:
		update_axis(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		update_axis(event.position if event.pressed else size/2)
		accept_event()
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and finger == -1:
		update_axis(event.position)
		accept_event()
