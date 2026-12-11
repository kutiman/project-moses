extends CanvasLayer
## Words on the screen: the chapter title, narration, speech, the current goal
## and the prompt for an action.
##
## Every line of scripture carries its verse reference, so anyone can check it.

enum Kind { NARRATION, VOICE, MOSES }

const SAND := Color(0.93, 0.89, 0.83)
const DIM := Color(0.72, 0.67, 0.62)
const GOLD := Color(1.0, 0.82, 0.48)
const EMBER := Color(1.0, 0.62, 0.26)

var pace := 1.0          # below 1 makes lines pass faster (tests)
var auto := false        # true answers prompts without a key (tests and screenshots)

var _serif: SystemFont
var _sans: SystemFont
var _veil: ColorRect
var _fade: ColorRect
var _title_box: VBoxContainer
var _speaker: Label
var _text: Label
var _ref: Label
var _goal: Label
var _hint: Label
var _prompt: Label
var _lines: VBoxContainer
var _pressed := false


func _ready() -> void:
	_serif = SystemFont.new()
	_serif.font_names = PackedStringArray(["Iowan Old Style", "Palatino", "Palatino Linotype", "Georgia", "serif"])
	_sans = SystemFont.new()
	_sans.font_names = PackedStringArray(["Helvetica Neue", "Segoe UI", "Arial", "sans-serif"])

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_veil = _rect(root, Color(0.0, 0.0, 0.0, 0.0))
	_fade = _rect(root, Color(0.0, 0.0, 0.0, 1.0))

	_goal = _label(root, _sans, 24, DIM)
	_goal.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_goal.position = Vector2(48.0, 40.0)

	_hint = _label(root, _sans, 22, DIM)
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_hint.position = Vector2(48.0, -70.0)
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN

	_lines = VBoxContainer.new()
	_lines.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_lines.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_lines.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_lines.position.y = -64.0
	_lines.custom_minimum_size = Vector2(1240.0, 0.0)
	_lines.alignment = BoxContainer.ALIGNMENT_END
	_lines.add_theme_constant_override("separation", 10)
	_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_lines)
	_speaker = _label(_lines, _sans, 20, DIM)
	_text = _label(_lines, _serif, 38, SAND)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(1240.0, 0.0)
	_ref = _label(_lines, _sans, 19, DIM)
	_prompt = _label(_lines, _sans, 26, EMBER)
	for l: Label in [_speaker, _text, _ref, _prompt]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.modulate.a = 0.0

	_title_box = VBoxContainer.new()
	_title_box.set_anchors_preset(Control.PRESET_CENTER)
	_title_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_title_box.grow_vertical = Control.GROW_DIRECTION_BOTH
	_title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_title_box.add_theme_constant_override("separation", 14)
	_title_box.modulate.a = 0.0
	root.add_child(_title_box)


func _rect(parent: Control, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


func _label(parent: Control, font: Font, size: int, color: Color) -> Label:
	var s := LabelSettings.new()
	s.font = font
	s.font_size = size
	s.font_color = color
	s.outline_size = 6
	s.outline_color = Color(0.0, 0.0, 0.0, 0.55)
	s.shadow_size = 8
	s.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	s.shadow_offset = Vector2(0.0, 2.0)
	var l := Label.new()
	l.label_settings = s
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_E, KEY_SPACE, KEY_ENTER]:
			_pressed = true


func _wait(seconds: float, can_skip: bool) -> void:
	## Wait, or stop early when the player presses the action key.
	_pressed = false
	var left := seconds * pace
	var shown := 0.0
	while left > 0.0:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		left -= dt
		shown += dt
		if can_skip and _pressed and shown > 0.5:
			break


func _to(node: CanvasItem, alpha: float, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_property(node, "modulate:a", alpha, seconds * pace)
	await tw.finished


# ---------------------------------------------------------------- what a chapter calls

func title_card(over: String, title: String, under: String) -> void:
	for c in _title_box.get_children():
		c.queue_free()
	var a := _label(_title_box, _sans, 26, DIM)
	a.text = over.to_upper()
	var b := _label(_title_box, _serif, 96, SAND)
	b.text = title
	var c2 := _label(_title_box, _sans, 26, GOLD)
	c2.text = under
	for l: Label in [a, b, c2]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	await _to(_title_box, 1.0, 1.2)
	await _wait(2.6, true)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_title_box, "modulate:a", 0.0, 1.0 * pace)
	tw.tween_property(_fade, "color:a", 0.0, 2.4 * pace)
	await tw.finished


func end_card(title: String, under: String) -> void:
	for c in _title_box.get_children():
		c.queue_free()
	var b := _label(_title_box, _serif, 64, SAND)
	b.text = title
	var c2 := _label(_title_box, _sans, 26, DIM)
	c2.text = under
	for l: Label in [b, c2]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_fade, "color:a", 0.86, 2.0 * pace)
	tw.tween_property(_title_box, "modulate:a", 1.0, 2.0 * pace)
	await tw.finished


func say(kind: Kind, text: String, verse: String) -> void:
	## Show one line until it has had time to be read, or the player moves on.
	_speaker.text = "MOSES" if kind == Kind.MOSES else ""
	_speaker.visible = kind == Kind.MOSES
	_text.text = text
	_text.label_settings.font_color = GOLD if kind == Kind.VOICE else SAND
	_text.label_settings.font_size = 42 if kind == Kind.VOICE else 36
	_ref.text = verse
	_to(_speaker, 1.0, 0.4)
	_to(_ref, 1.0, 0.4)
	await _to(_text, 1.0, 0.4)
	await _wait(clampf(1.8 + text.length() * 0.06, 3.0, 11.0), true)
	_to(_speaker, 0.0, 0.3)
	_to(_ref, 0.0, 0.3)
	await _to(_text, 0.0, 0.3)


func ask(action: String) -> void:
	## Wait for the player to do something, by pressing the action key.
	_prompt.text = "[ E ]   %s" % action
	await _to(_prompt, 1.0, 0.3)
	if auto:
		await _wait(0.8, false)
	else:
		_pressed = false
		while not _pressed:
			await get_tree().process_frame
	await _to(_prompt, 0.0, 0.2)


func set_goal(text: String) -> void:
	_goal.text = text


func set_hint(text: String) -> void:
	_hint.text = text


func veil(alpha: float, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_property(_veil, "color:a", alpha, seconds * pace)
	await tw.finished
