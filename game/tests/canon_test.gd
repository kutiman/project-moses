extends Node
## Canon test: every line of scripture the game shows is quoted, not rewritten.
##
##     godot --headless --path game -- --canon-test
##
## It reads the source of every chapter, finds each line of speech together
## with the verse it names, and checks that the line appears word for word
## inside that verse in canon/exodus-kjv.txt. The process exits with 0 on a
## pass and 1 on a failure.
##
## What it allows, because the chapters do these on purpose:
## - A line may be a part of its verse. Speech frames such as "And he said" are dropped.
## - The last punctuation mark of a line is ignored: a clause that ends with a
##   semicolon in the source is shown with a full stop.
## - The first letter may be a capital where the verse has a small letter.
##
## What it does not allow: a line of speech with no verse beside it.

const CANON := "res://canon/exodus-kjv.txt"
const CHAPTERS := "res://chapters"

var failures: Array[String] = []
var checked := 0


func start() -> void:
	await get_tree().process_frame
	print("canon test: every quoted line against the source")
	var verses := _read_canon()
	_check(verses.size() > 0, "the source text is there (%d verses)" % verses.size())
	for dir in DirAccess.get_directories_at(CHAPTERS):
		var path := "%s/%s/chapter.gd" % [CHAPTERS, dir]
		if FileAccess.file_exists(path):
			_check_chapter(path, verses)
	_check(checked > 0, "lines of scripture were found to check (%d)" % checked)

	if failures.is_empty():
		print("CANON TEST PASSED")
		get_tree().quit(0)
	else:
		print("CANON TEST FAILED: %d" % failures.size())
		get_tree().quit(1)


func _check(ok: bool, what: String) -> void:
	print("  %s  %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		failures.append(what)


func _read_canon() -> Dictionary:
	var verses := {}
	for line in FileAccess.get_file_as_string(CANON).split("\n"):
		if line.begins_with("#") or not line.contains("\t"):
			continue
		var parts := line.split("\t")
		verses[parts[0]] = parts[1]
	return verses


func _check_chapter(path: String, verses: Dictionary) -> void:
	var quoted := RegEx.new()
	quoted.compile("\"((?:[^\"\\\\]|\\\\.)*)\"\\s*,\\s*\"([A-Z][a-z]+ \\d+:\\d+)\"")
	var number := 0
	for line in FileAccess.get_file_as_string(path).split("\n"):
		number += 1
		var code := line.strip_edges()
		if code.begins_with("#") or not code.contains("\""):
			continue
		if not (code.contains(".say(") or code.contains("_voice(")):
			continue
		var where := "%s line %d" % [path.trim_prefix("res://"), number]
		var m := quoted.search(code)
		if m == null:
			_check(false, "%s: a line of speech has no verse beside it" % where)
			continue
		checked += 1
		var text := m.get_string(1)
		var verse := m.get_string(2)
		if not verses.has(verse):
			_check(false, "%s: %s is not in the source text" % [where, verse])
		elif not _is_quoted(text, verses[verse]):
			_check(false, "%s: not the words of %s: \"%s\"" % [where, verse, text])
		else:
			_check(true, "%s  %s" % [verse, text.left(48) + ("..." if text.length() > 48 else "")])


func _is_quoted(text: String, verse: String) -> bool:
	## True if the line stands inside the verse, word for word, on whole words.
	var line := text.strip_edges().rstrip(".,;:?!")
	if line.is_empty():
		return false
	var starts := [line, line.left(1).to_lower() + line.substr(1)]
	for candidate: String in starts:
		var at := verse.find(candidate)
		while at != -1:
			var before := verse.substr(at - 1, 1) if at > 0 else " "
			var after := verse.substr(at + candidate.length(), 1)
			if not _is_letter(before) and not _is_letter(after):
				return true
			at = verse.find(candidate, at + 1)
	return false


func _is_letter(c: String) -> bool:
	return c.length() == 1 and c.to_lower() != c.to_upper()
