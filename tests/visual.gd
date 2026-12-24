extends Node

func _ready() -> void:
	var output = ProjectSettings.globalize_path("res://").path_join("screenshots")
	var mkdir_result = DirAccess.make_dir_recursive_absolute(output)
	if mkdir_result != OK:
		push_error("Screenshot directory could not be created")
		get_tree().quit(1)
		return
	State.slot = 97
	State.new_game("zaidev",{"model":0,"robe":0,"height":1.0})
	State.data.position = [0.0,0.1,10.0]
	State.data.day_fraction = 0.46
	var game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.enter_world()
	for i in range(90):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if get_viewport().get_texture().get_image().save_png(output.path_join("gameplay.png")) != OK:
		get_tree().quit(1)
		return
	game.show_cultivation()
	for i in range(10):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if get_viewport().get_texture().get_image().save_png(output.path_join("cultivation.png")) != OK:
		get_tree().quit(1)
		return
	print("NAMXO_VISUAL_CAPTURE_OK")
	get_tree().quit(0)
