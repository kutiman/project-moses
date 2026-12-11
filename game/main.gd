extends Node
## Project Moses: the game.
##
## Play:                      godot --path game
## Test the route, no screen: godot --headless --path game -- --route-test
## Test the scripture lines:  godot --headless --path game -- --canon-test
## Save pictures and quit:    godot --path game -- --shots=/some/folder
## A place, not a chapter:    godot --path game -- --place=pyramid_plain [--view] [--shots=...]
##
## For now the game is one chapter, so it is loaded straight away. A place is a
## piece of the world being made, loaded on its own (see places/).

const Chapter := preload("res://chapters/burning_bush/chapter.gd")
const RouteTest := preload("res://tests/route_test.gd")
const CanonTest := preload("res://tests/canon_test.gd")

var chapter: Node3D
var place: Node3D
var shot_dir := ""
var route_test := false
var place_name := ""
var view := false
var cost := false
var no_matte := false
var pyramid_h := 0.0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shot_dir = a.substr(8)
		elif a == "--route-test":
			route_test = true
		elif a.begins_with("--place="):
			place_name = a.substr(8)
		elif a == "--view":
			view = true
		elif a == "--cost":
			cost = true
		elif a == "--no-matte":
			no_matte = true
		elif a.begins_with("--pyramid="):
			pyramid_h = a.substr(10).to_float()
		elif a == "--canon-test":
			# Reads the chapters' source and plays nothing.
			var c := CanonTest.new()
			add_child(c)
			c.start()
			return

	if place_name != "":
		_load_place()
		return

	chapter = Chapter.new()
	chapter.name = "BurningBush"
	chapter.auto = route_test or shot_dir != ""
	add_child(chapter)

	if route_test:
		var t := RouteTest.new()
		add_child(t)
		t.start(chapter)
	elif shot_dir != "":
		_take_pictures()
	elif not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _load_place() -> void:
	var script: Script = load("res://places/%s/place.gd" % place_name)
	place = script.new()
	place.name = place_name
	if pyramid_h > 0.0:
		place.pyramid_h = pyramid_h
	if no_matte:
		place.matte = false
	add_child(place)
	place.build()
	print(place.report())
	place.start(view or shot_dir != "" or cost)
	if cost:
		print(await place.measure_cost())
		get_tree().quit()
		return
	if shot_dir != "":
		await place.take_pictures(shot_dir)
		get_tree().quit()
	elif not view:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	# In a browser a page may hold the mouse only after a click, and Esc gives
	# it back by the browser's own rule. There is nothing to quit to.
	if OS.has_feature("web"):
		if event is InputEventMouseButton and event.pressed and (place or (chapter and not chapter.auto)):
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		get_tree().quit()


func _take_pictures() -> void:
	## Plays the chapter by itself and saves a picture at the start of chosen beats.
	DirAccess.make_dir_recursive_absolute(shot_dir)
	var wanted := {"the flock": 3.0, "the sight": 2.5, "turning aside": 2.5, "the call": 1.5, "holy ground": 2.0, "the sending": 3.0}
	var taken := {}
	var frames := 0
	var seconds := 0.0
	while not chapter.done:
		await get_tree().process_frame
		frames += 1
		seconds += get_process_delta_time()
		var b: String = chapter.beat
		if wanted.has(b) and not taken.has(b):
			taken[b] = true
			var wait: float = wanted[b]
			await get_tree().create_timer(wait).timeout
			await RenderingServer.frame_post_draw
			var path := shot_dir.path_join("%02d_%s.png" % [taken.size(), b.replace(" ", "_")])
			get_viewport().get_texture().get_image().save_png(path)
			print("saved ", path, "  fps ", Engine.get_frames_per_second())
	print("average fps ", frames / maxf(seconds, 0.001))
	get_tree().quit()
