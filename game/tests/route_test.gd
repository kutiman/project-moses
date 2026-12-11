extends Node
## Route test for the Burning Bush slice. Runs without a screen:
##
##     godot --headless --path game -- --route-test
##
## It walks the shepherd straight at the bush, answers every prompt, and keeps
## pushing forward to the end. It passes only if the story beats arrive in
## order, the sandals come off, the face is hidden, and the holy ground is
## never entered. The process exits with 0 on a pass and 1 on a failure.

const EXPECTED: Array[String] = ["title", "the flock", "the sight", "turning aside", "the call", "holy ground", "the God of thy father", "the sending", "end of the slice"]
const LIMIT_SECONDS := 180.0

var chapter: Node3D
var failures: Array[String] = []


func start(the_chapter: Node3D) -> void:
	chapter = the_chapter
	Engine.time_scale = 6.0
	_run()


func _check(ok: bool, what: String) -> void:
	print("  %s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failures.append(what)


func _run() -> void:
	await get_tree().process_frame
	var start_distance: float = chapter.distance_to_bush()
	var began := Time.get_ticks_msec()
	while not chapter.done and (Time.get_ticks_msec() - began) / 1000.0 < LIMIT_SECONDS:
		await get_tree().process_frame

	print("route test: The Burning Bush")
	_check(start_distance > 80.0, "the walk starts far from the bush (%.0f m)" % start_distance)
	_check(chapter.done, "the slice reaches its end")
	_check(chapter.beats_seen == EXPECTED, "the beats arrive in order: %s" % ", ".join(PackedStringArray(chapter.beats_seen)))
	_check(chapter.sandals_off, "the sandals are taken off")
	_check(chapter.face_hidden, "the face is hidden")
	var closest: float = chapter.player.closest_to_keep_out
	_check(closest >= chapter.HOLY_RADIUS - 0.01, "the holy ground is never entered (closest %.2f m, limit %.1f m)" % [closest, chapter.HOLY_RADIUS])
	_check(chapter.distance_to_bush() < chapter.CALL_DISTANCE, "the shepherd ends near the bush (%.1f m)" % chapter.distance_to_bush())

	if failures.is_empty():
		print("ROUTE TEST PASSED")
		get_tree().quit(0)
	else:
		print("ROUTE TEST FAILED: %d" % failures.size())
		get_tree().quit(1)
