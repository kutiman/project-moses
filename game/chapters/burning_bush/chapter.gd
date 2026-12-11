extends Node3D
## Chapter 4: The Burning Bush (Exodus 3:1 to 4:17).
##
## This is the first playable slice: the approach and the call, Exodus 3:1-12.
## Still to build: the Name (3:13-22) and the signs (4:1-17).
##
## Canon notes
## - Every line shown is a whole verse, or a whole clause of one, quoted and not
##   rewritten, with its reference. The wording is the King James Version, used
##   as a placeholder; which translation the game uses is an open question.
## - God is voice and light, never a figure. When the voice speaks, the fire rises.
## - The player is told not to come near, and cannot: the ground around the bush
##   stays closed for the whole scene.
## - Invention, where the text is silent: the distance of the walk, the hour
##   (dusk), the flock grazing below, and that the player answers by a key press.

const World := preload("res://chapters/burning_bush/world.gd")
const Player := preload("res://core/player.gd")
const Hud := preload("res://core/hud.gd")

# From here the fire can be seen for almost the whole walk, against the afterglow.
const START := Vector2(-92.0, 77.0)
const HOLY_RADIUS := 8.0
const CALL_DISTANCE := 15.0

signal finished

var world: Node3D
var player: Node3D
var hud: CanvasLayer

var auto := false
var beat := ""
var beats_seen: Array[String] = []
var sandals_off := false
var face_hidden := false
var done := false

var _bush := Vector2.ZERO


func _ready() -> void:
	world = World.new()
	world.name = "World"
	add_child(world)
	world.build(START)
	_bush = Vector2(world.bush_pos.x, world.bush_pos.z)

	player = Player.new()
	player.name = "Player"
	add_child(player)
	player.setup(world, START, _bush)
	player.keep_out = Vector3(_bush.x, _bush.y, HOLY_RADIUS)

	hud = Hud.new()
	hud.name = "Hud"
	add_child(hud)
	hud.auto = auto
	player.use_auto = auto
	player.auto_target = START

	_story()


func distance_to_bush() -> float:
	return player.distance_to(_bush)


func _enter(name_of_beat: String) -> void:
	beat = name_of_beat
	beats_seen.append(name_of_beat)
	print("beat: ", name_of_beat)


func _until(condition: Callable) -> void:
	while not condition.call():
		await get_tree().process_frame


func _come_within(metres: float) -> void:
	## Wait until the shepherd is this near the bush. When the chapter plays by
	## itself, it also walks him there. Zero walks him straight at the bush.
	if auto:
		player.auto_target = _bush + (START - _bush).normalized() * maxf(metres - 2.0, 0.0)
	if metres > 0.0:
		await _until(func() -> bool: return distance_to_bush() < metres)


func _fire(to: float, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_property(world, "fire_boost", to, seconds * hud.pace)


func _voice(text: String, verse: String) -> void:
	_fire(1.7, 0.6)
	await hud.say(Hud.Kind.VOICE, text, verse)
	_fire(1.0, 1.2)


func _story() -> void:
	_enter("title")
	player.frozen = true
	await hud.title_card("Chapter 4", "The Burning Bush", "Exodus 3")
	player.frozen = false

	_enter("the flock")
	if OS.has_feature("web"):
		hud.set_hint("Click to look around     Move: W A S D     Run: Shift     Act: E")
	else:
		hud.set_hint("Move: W A S D     Look: mouse     Run: Shift     Act: E     Quit: Esc")
	await hud.say(Hud.Kind.NARRATION, "Now Moses kept the flock of Jethro his father in law, the priest of Midian: and he led the flock to the backside of the desert, and came to the mountain of God, even to Horeb.", "Exodus 3:1")
	hud.set_goal("A fire burns on the mountain.")

	await _come_within(60.0)
	_enter("the sight")
	hud.set_hint("")
	await hud.say(Hud.Kind.NARRATION, "And he looked, and, behold, the bush burned with fire, and the bush was not consumed.", "Exodus 3:2")

	await _come_within(34.0)
	_enter("turning aside")
	await hud.say(Hud.Kind.MOSES, "I will now turn aside, and see this great sight, why the bush is not burnt.", "Exodus 3:3")
	hud.set_goal("Turn aside and see.")

	await _come_within(CALL_DISTANCE)
	_enter("the call")
	_come_within(0.0)
	hud.set_goal("")
	await _voice("Moses, Moses.", "Exodus 3:4")
	await hud.ask("Answer")
	await hud.say(Hud.Kind.MOSES, "Here am I.", "Exodus 3:4")

	_enter("holy ground")
	await _voice("Draw not nigh hither: put off thy shoes from off thy feet, for the place whereon thou standest is holy ground.", "Exodus 3:5")
	await hud.ask("Put off your shoes")
	_take_off_sandals()

	_enter("the God of thy father")
	await _voice("I am the God of thy father, the God of Abraham, the God of Isaac, and the God of Jacob.", "Exodus 3:6")
	await hud.ask("Hide your face")
	_hide_face()
	await hud.say(Hud.Kind.NARRATION, "And Moses hid his face; for he was afraid to look upon God.", "Exodus 3:6")

	_enter("the sending")
	await _voice("I have surely seen the affliction of my people which are in Egypt, and have heard their cry by reason of their taskmasters; for I know their sorrows.", "Exodus 3:7")
	await _voice("Come now therefore, and I will send thee unto Pharaoh, that thou mayest bring forth my people the children of Israel out of Egypt.", "Exodus 3:10")
	await hud.ask("Speak")
	await hud.say(Hud.Kind.MOSES, "Who am I, that I should go unto Pharaoh, and that I should bring forth the children of Israel out of Egypt?", "Exodus 3:11")
	await _voice("Certainly I will be with thee.", "Exodus 3:12")

	_enter("end of the slice")
	await hud.end_card("To be continued", "The Name and the signs are still to be built.     Esc to quit")
	done = true
	finished.emit()


func _take_off_sandals() -> void:
	sandals_off = true
	var pair: Node3D = player.figure.make_sandals()
	world.add_child(pair)
	var facing: float = player.figure.rotation.y
	var left := Vector3(-cos(facing), 0.0, sin(facing)) * 0.5
	var p: Vector3 = player.position + left
	pair.position = Vector3(p.x, world.ground_height(p.x, p.z), p.z)
	pair.rotation.y = facing


func _hide_face() -> void:
	face_hidden = true
	player.frozen = true
	player.figure.bow_target = 0.32
	hud.veil(0.5, 1.6)
