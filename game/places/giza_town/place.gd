extends Node3D
## The town below Giza, in grey (job 29).
##
## The town of job 27's plan, on the real ground of job 25, at true size, built
## from plain grey shapes with no textures, to find out whether it works.
##
## Walk it:          godot --path game -- --place=giza_town
## A level view:     godot --path game -- --place=giza_town --view
## Save pictures:    godot --path game -- --place=giza_town --shots=/some/folder
## Cost per frame:   godot --path game -- --place=giza_town --cost
## Walk the way:     godot --headless --path game -- --place=giza_town --walk-test
##
## Everything is read from the files of jobs 25 and 27, in world/giza-town/:
## monuments.json (where each monument stands and how big it is), height.png
## (the ground, 8 m a pixel) and plan.json (the town). A correction there moves
## the thing here. The files are read from the repository, so this place runs
## from a checkout, not from an exported build (see the README).
##
## The frame. Job 25's x is metres east and y metres north of the middle of the
## Great Pyramid's base; heights are metres above the sea. Here x stays x,
## north is -Z, and Y is the height above the sea, so the town's streets are at
## about 17.5. The town has its own frame from job 27: a, metres west along the
## main street, and b, metres north of it.

const Walker := preload("res://places/giza_town/walker.gd")
const SHEPHERD_H := 1.71               # the shared figure's height, to the top of the head

const DATA := "../world/giza-town/"
const WALK := 1.3                      # metres a second: a walking pace
const RUN := 4.0
const EYE := 1.6
const STEP := 0.45                     # the highest step the player can take in one move
const FIGURE_H := 1.8                  # Moses' height
const WATER := 15.0                    # the water in the canal and the ditches (fields are 15.5)
const DITCH := 14.5                    # their beds
const CANAL_BED := 13.5
const TEMPLE_H := 6.0                  # a guess, for temples whose height job 25 does not know
const HALF_V := 0.3149                 # tan of half the height of a 60-degree view at 16:9 (17.5 degrees)
const NORTH_STREET := {"a": -60.0, "b": 29.0}   # a side street, 4 m wide
const LANE := {"a": -51.4, "b": 20.0}           # a lane 1.2 m wide, running north

# Where the grey ground is fine (1 m) rather than job 25's 8 m: the town and the road.
const FINE := Rect2(-215.0, -110.0, 375.0, 220.0)      # a, b, width, height
const ROAD := Rect2(160.0, -12.0, 545.0, 24.0)
const COARSE := Rect2(-2400.0, -2000.0, 4100.0, 3200.0)  # world x, y: to the desert's horizon
const COARSE_STEP := 8.0

var mon: Dictionary
var plan: Dictionary
var hm := PackedFloat32Array()
var hm_n := 0

var tx := 0.0
var ty := 0.0
var wa := Vector2.ZERO                 # the a axis, in world x, y
var wb := Vector2.ZERO                 # the b axis
var street := 17.5
var fields := 15.5
var dyke := 17.0
var mound := Rect2()
var canal := Vector2.ZERO               # a from, a to
var road_end := 735.0
var front := {}
var roof_level := {}

var solids: Array = []                  # [Rect2 in a, b; top height above the sea]
var solid_grid := {}                    # cell -> indexes into solids
var boxes: Array = []                   # monuments as world-aligned boxes: [Rect2 in world x, y; top]
var pyramids: Array = []                # [id, Vector2 world centre, ground, height, side x, side y]
var climb: Dictionary
var stair := Rect2()
var climb_rect := Rect2()
var walkable: Array[Rect2] = []
var obstacles: Array[Vector3] = []      # the player's interface: circles (x, z, radius)
var sphinx_hollow := Rect2()            # world x, y: the hollow cut round the Sphinx
var house_solids := 0

var player: Node3D
var view_cam: Camera3D
var env: Environment
var sun: DirectionalLight3D
var sun_dir := Vector3.ZERO
var parts := {"shadows": true, "haze": true}
var light: Node = null                  # the light, when it is a version of its own (light_NAME.gd)
var light_name := "first"
var start_at := Vector2.ZERO
var built_ms := 0


# ---------------------------------------------------------------- reading the files

func _data_path(name: String) -> String:
	return ProjectSettings.globalize_path("res://").path_join(DATA + name).simplify_path()


func _read_json(name: String) -> Dictionary:
	var f := FileAccess.open(_data_path(name), FileAccess.READ)
	if f == null:
		push_error("giza_town: cannot read %s; run from a checkout of the repository" % _data_path(name))
		return {}
	return JSON.parse_string(f.get_as_text())


func _read_heights() -> void:
	## height.png: 16-bit grey, 1025 pixels a side, 8 m a pixel; metres = value / 400.
	var f := FileAccess.open(_data_path("height.png"), FileAccess.READ)
	var d := f.get_buffer(f.get_length())
	var i := 8
	var idat := PackedByteArray()
	while i < d.size():
		var n := (d[i] << 24) | (d[i + 1] << 16) | (d[i + 2] << 8) | d[i + 3]
		var kind := d.slice(i + 4, i + 8).get_string_from_ascii()
		if kind == "IHDR":
			hm_n = (d[i + 8] << 24) | (d[i + 9] << 16) | (d[i + 10] << 8) | d[i + 11]
		elif kind == "IDAT":
			idat.append_array(d.slice(i + 8, i + 8 + n))
		i += 12 + n
	var raw := idat.decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE)
	var stride := hm_n * 2
	hm.resize(hm_n * hm_n)
	var prev := PackedByteArray()
	prev.resize(stride)
	var p := 0
	for j in hm_n:
		var filt := raw[p]
		var line := raw.slice(p + 1, p + 1 + stride)
		p += 1 + stride
		if filt != 0:                      # job 25 writes no filters, but read them all
			for k in stride:
				var left := line[k - 2] if k >= 2 else 0
				var up := prev[k]
				var ul := prev[k - 2] if k >= 2 else 0
				match filt:
					1: line[k] = (line[k] + left) & 255
					2: line[k] = (line[k] + up) & 255
					3: line[k] = (line[k] + (left + up) / 2) & 255
					4:
						var pa := absi(up - ul)
						var pb := absi(left - ul)
						var pc := absi(left + up - 2 * ul)
						line[k] = (line[k] + (left if pa <= pb and pa <= pc else (up if pb <= pc else ul))) & 255
		for k in hm_n:
			hm[j * hm_n + k] = float((line[2 * k] << 8) | line[2 * k + 1]) / 400.0
		prev = line


# ---------------------------------------------------------------- frames

func to_world(a: float, b: float) -> Vector2:
	return Vector2(tx + a * wa.x + b * wb.x, ty + a * wa.y + b * wb.y)


func to_town(x: float, y: float) -> Vector2:
	var dx := x - tx
	var dy := y - ty
	return Vector2(dx * wa.x + dy * wa.y, dx * wb.x + dy * wb.y)


func g3(x: float, y: float, h: float) -> Vector3:
	## World x, y and a height, as a point in Godot.
	return Vector3(x, h, -y)


func l3(a: float, b: float, h: float) -> Vector3:
	var w := to_world(a, b)
	return Vector3(w.x, h, -w.y)


func town_basis(size := Vector3.ONE) -> Basis:
	## X along a, Y up, Z along b, each axis as long as size says.
	return Basis(Vector3(wa.x, 0.0, -wa.y) * size.x, Vector3.UP * size.y, Vector3(wb.x, 0.0, -wb.y) * size.z)


func turned(turn: float, size: Vector3) -> Basis:
	## A basis turned about the vertical, scaled along its own axes.
	var b := Basis(Vector3.UP, turn)
	return Basis(b.x * size.x, b.y * size.y, b.z * size.z)


# ---------------------------------------------------------------- the ground

func hm_at(x: float, y: float) -> float:
	var fi := (x + 2500.0) / 8.0
	var fj := (4096.0 - y) / 8.0
	var i0 := clampi(int(fi), 0, hm_n - 2)
	var j0 := clampi(int(fj), 0, hm_n - 2)
	var u := clampf(fi - i0, 0.0, 1.0)
	var v := clampf(fj - j0, 0.0, 1.0)
	return (hm[j0 * hm_n + i0] * (1.0 - u) * (1.0 - v) + hm[j0 * hm_n + i0 + 1] * u * (1.0 - v)
		+ hm[(j0 + 1) * hm_n + i0] * (1.0 - u) * v + hm[(j0 + 1) * hm_n + i0 + 1] * u * v)


func terrain(x: float, y: float) -> float:
	## The ground with no buildings on it: job 25's heights, the Sphinx's hollow,
	## and the town's mound, canal, ditches and road (job 27).
	var h := hm_at(x, y)
	# The hollow round the Sphinx, cut down to its floor (job 25 leaves it to this job).
	var dx := maxf(maxf(sphinx_hollow.position.x - x, x - sphinx_hollow.end.x), 0.0)
	var dy := maxf(maxf(sphinx_hollow.position.y - y, y - sphinx_hollow.end.y), 0.0)
	var dh := sqrt(dx * dx + dy * dy)
	if dh < 6.0 and h > 15.6:
		h = 15.6 + (h - 15.6) * dh / 6.0
	var l := to_town(x, y)
	var a := l.x
	var b := l.y
	if a >= canal.x and a <= canal.y:
		return CANAL_BED                         # the canal runs on north and south past the town
	if a < FINE.position.x - 5.0 or a > ROAD.end.x + 5.0 or absf(b) > FINE.end.y + 5.0:
		return h
	# The mound: flat on top, falling 2 m over 10 m to the fields.
	var da := maxf(maxf(mound.position.x - a, a - mound.end.x), 0.0)
	var db := maxf(maxf(mound.position.y - b, b - mound.end.y), 0.0)
	var dout := sqrt(da * da + db * db)
	if dout == 0.0:
		h = street
	elif a >= mound.position.x and dout < 10.0:
		h = maxf(h, street - (street - fields) * dout / 10.0)
	elif a < mound.position.x and a >= canal.y and b >= mound.position.y and b <= mound.end.y:
		h = street                                  # the quay, to the canal's edge
	# The road on its dyke, falling to the ground at the forecourt.
	var on_dyke := false
	if a >= mound.end.x and a <= 700.0:
		var top := dyke
		if a > 680.0:
			top = lerpf(dyke, hm_at(x, y), (a - 680.0) / 20.0)
		var ab := absf(b)
		if ab <= 2.0:
			h = maxf(h, top)
			on_dyke = true
		elif ab <= 5.0:
			h = maxf(h, top - (top - fields) * (ab - 2.0) / 3.0)
			on_dyke = true
	# The ditches: round the foot of the mound, and along both feet of the road.
	if dout >= 10.0 and dout <= 12.0 and not (a > mound.end.x and absf(b) < 5.5):
		h = minf(h, DITCH)
	if a >= mound.end.x + 10.0 and a <= 700.0 and absf(b) >= 5.0 and absf(b) <= 7.0 and not on_dyke:
		h = minf(h, DITCH)
	return h


func solid_top(x: float, y: float, skip_pyramid := "") -> float:
	## The top of whatever stands at a point: the ground, a house, a wall, a
	## monument. Used to stand the player on, and to see what hides what.
	var h := terrain(x, y)
	var l := to_town(x, y)
	var key := Vector2i(floori(l.x / 10.0), floori(l.y / 10.0))
	if solid_grid.has(key):
		for idx: int in solid_grid[key]:
			var s: Array = solids[idx]
			if (s[0] as Rect2).has_point(l):
				h = maxf(h, s[1])
	for bx: Array in boxes:
		if (bx[0] as Rect2).has_point(Vector2(x, y)):
			h = maxf(h, bx[1])
	for p: Array in pyramids:
		if p[0] == skip_pyramid:
			continue
		var c: Vector2 = p[1]
		var r := maxf(absf(x - c.x) / (p[4] * 0.5), absf(y - c.y) / (p[5] * 0.5))
		if r < 1.0:
			h = maxf(h, p[2] + p[3] * (1.0 - r))
	return h


func ground_height(gx: float, gz: float) -> float:
	## Where the player stands (Godot x, z). The roof that can be climbed, and its
	## stair, are walked on; every other house is solid to its top.
	var x := gx
	var y := -gz
	var l := to_town(x, y)
	if stair.has_point(l):
		return street + roof_level["2"] * clampf((l.y - stair.position.y) / stair.size.y, 0.0, 1.0)
	if climb_rect.has_point(l):
		var edge := minf(minf(l.x - climb_rect.position.x, climb_rect.end.x - l.x), minf(l.y - climb_rect.position.y, climb_rect.end.y - l.y))
		var at_stair := l.x - climb_rect.position.x < 0.4 and l.y > stair.end.y - 1.4
		if edge < 0.3 and not at_stair:
			return street + front["2"]
		return street + roof_level["2"]
	return solid_top(x, y)


func can_walk(gx: float, gz: float) -> bool:
	var l := to_town(gx, -gz)
	for r in walkable:
		if r.has_point(l):
			return true
	return false


func step(from: Vector2, to: Vector2) -> Vector2:
	## The player's move from one point to the next (Godot x, z): allowed if it
	## stays on the walkable land and climbs or drops no more than a step.
	## Otherwise slide along whichever way is open.
	for c in [to, Vector2(to.x, from.y), Vector2(from.x, to.y)]:
		if can_walk(c.x, c.y) and absf(ground_height(c.x, c.y) - ground_height(from.x, from.y)) <= STEP:
			return c
	return from


func clip_camera(focus: Vector3, want: Vector3) -> Vector3:
	## Pulls the camera in so that it is never inside a house or under the ground.
	var n := 24
	for i in range(1, n + 1):
		var p := focus.lerp(want, float(i) / n)
		if ground_height(p.x, p.z) > p.y - 0.25:
			return focus.lerp(want, maxf(float(i - 2) / n, 0.05))
	return want


# ---------------------------------------------------------------- building

func build() -> void:
	var t0 := Time.get_ticks_msec()
	mon = _read_json("monuments.json")
	plan = _read_json("plan.json")
	if mon.is_empty() or plan.is_empty():
		return
	_read_heights()
	var o: Array = plan.frame.origin
	tx = o[0]
	ty = o[1]
	var bearing := deg_to_rad(float(mon.town.main_street_bearing))
	wa = Vector2(sin(bearing), cos(bearing))
	wb = Vector2(sin(bearing + PI * 0.5), cos(bearing + PI * 0.5))
	street = plan.heights.street
	fields = plan.heights.fields
	dyke = plan.heights.dyke
	front = plan.heights.house_front_above_street
	roof_level = plan.heights.roof_level_above_street
	var m: Array = plan.mound.rect
	mound = Rect2(m[0], m[1], m[2] - m[0], m[3] - m[1])
	canal = Vector2(plan.canal.a[0], plan.canal.a[1])
	var wp: Array = plan.walk.points
	road_end = wp[wp.size() - 1][0]
	start_at = Vector2(wp[0][0], wp[0][1])
	for p: Dictionary in plan.places:
		if p.kind == "forecourt":
			var r: Array = p.rect
			walkable.append(Rect2(r[0], r[1], r[2] - r[0], r[3] - r[1]))
	walkable.append(Rect2(canal.y, mound.position.y - 10.0, mound.end.x + 10.0 - canal.y, mound.size.y + 20.0))
	walkable.append(Rect2(mound.end.x, -5.0, 700.0 - mound.end.x + 0.5, 10.0))
	_read_monuments()
	_read_town()
	_build_ground()
	_build_water()
	_build_monuments()
	_build_town()
	_build_things()
	_build_environment()
	built_ms = Time.get_ticks_msec() - t0


func _read_monuments() -> void:
	for d: Dictionary in mon.monuments:
		if d.id == "sphinx":
			# The hollow cut round the Sphinx: its body and 8 m round it (a guess; job 25 leaves it here).
			sphinx_hollow = Rect2(d.x - d.base[0] * 0.5 - 8.0, d.y - d.base[1] * 0.5 - 8.0, d.base[0] + 16.0, d.base[1] + 16.0)
		if d.get("x") == null or d.get("base") == null:
			continue
		var sx := 0.0
		var sy := 0.0
		if d.base is Array:
			sx = d.base[0]
			sy = d.base[1]
		else:
			sx = d.base
			sy = d.base
		if d.kind in ["pyramid", "queen_pyramid"]:
			var h: float = d.height if d.height != null else sx * 0.64
			pyramids.append([d.id, Vector2(d.x, d.y), float(d.ground), h, sx, sy])
		elif d.kind in ["temple", "tomb", "wall", "stele"]:
			var top: float = float(d.ground) + (float(d.height) if d.height != null else TEMPLE_H)
			boxes.append([Rect2(d.x - sx * 0.5, d.y - sy * 0.5, sx, sy), top, d])
		elif d.kind == "statue":
			boxes.append([Rect2(d.x - sx * 0.5, d.y - sy * 0.5, sx, sy), float(d.ground) + float(d.height), d])


func _add_solid(r: Rect2, top: float) -> void:
	solids.append([r, top])
	var idx := solids.size() - 1
	for i in range(floori(r.position.x / 10.0), floori(r.end.x / 10.0) + 1):
		for j in range(floori(r.position.y / 10.0), floori(r.end.y / 10.0) + 1):
			var k := Vector2i(i, j)
			if not solid_grid.has(k):
				solid_grid[k] = []
			solid_grid[k].append(idx)


func _read_town() -> void:
	for hs: Dictionary in plan.houses:
		var r: Array = hs.rect
		var rect := Rect2(r[0], r[1], r[2] - r[0], r[3] - r[1])
		if hs.get("climb", false):
			climb = hs
			climb_rect = rect
			# Its stair climbs against its east wall, in the square: 0.7 m wide, a rise of 0.2 m a step.
			stair = Rect2(rect.position.x - 0.8, rect.position.y + 0.5, 0.8, 10.8)
			continue
		_add_solid(rect, street + float(hs.front))
	house_solids = solids.size()
	for p: Dictionary in plan.places:
		var r: Array = p.rect
		var rect := Rect2(r[0], r[1], r[2] - r[0], r[3] - r[1])
		match p.kind:
			"shrine":
				_add_solid(rect, street + float(front["1"]))
			"estate", "granary":
				for w in _court_walls(rect, p.kind == "estate"):
					_add_solid(w, street + 3.0)
	for t: Dictionary in plan.things:
		var r := 0.0
		match t.what:
			"Shared well", "Well in the court": r = 1.0
			"Shared bread oven", "Granary bin", "Granary bins, a pair", "Potter's kiln": r = 0.6 if t.what == "Shared bread oven" else 1.1
			"Sycomore fig", "Date palm", "Tamarisk": r = 0.4
			"Trough", "Stone block, part-worked": r = 0.6
		if r > 0.0:
			var w := to_world(t.a, t.b)
			obstacles.append(Vector3(w.x, -w.y, r))


func _court_walls(r: Rect2, gate_north: bool) -> Array:
	## Four walls 0.4 m thick, with a gate 3 m wide in the middle of one side.
	var t := 0.4
	var mid := r.position.x + r.size.x * 0.5
	var walls := [Rect2(r.position.x, r.position.y, t, r.size.y), Rect2(r.end.x - t, r.position.y, t, r.size.y)]
	var gate_side := r.end.y - t if gate_north else r.position.y
	var other := r.position.y if gate_north else r.end.y - t
	walls.append(Rect2(r.position.x, other, r.size.x, t))
	walls.append(Rect2(r.position.x, gate_side, mid - 1.5 - r.position.x, t))
	walls.append(Rect2(mid + 1.5, gate_side, r.end.x - mid - 1.5, t))
	return walls


func grey(v: float, rough: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(v, v, v)
	m.roughness = rough
	return m


func _grid_mesh(nx: int, ny: int, pos: PackedVector3Array, col: PackedColorArray, skip: Callable) -> ArrayMesh:
	var nrm := PackedVector3Array()
	nrm.resize(pos.size())
	for j in ny:
		for i in nx:
			var l := pos[j * nx + maxi(i - 1, 0)]
			var r := pos[j * nx + mini(i + 1, nx - 1)]
			var d := pos[maxi(j - 1, 0) * nx + i]
			var u := pos[mini(j + 1, ny - 1) * nx + i]
			var n := (u - d).cross(r - l).normalized()
			nrm[j * nx + i] = n if n.y > 0.0 else -n
	# Godot draws a face whose corners run clockwise, seen from in front: for a
	# grid seen from above that means (p1 - p0) x (p2 - p0) points down.
	var flip := (pos[1] - pos[0]).cross(pos[nx] - pos[0]).y > 0.0
	var idx := PackedInt32Array()
	for j in ny - 1:
		for i in nx - 1:
			var a := j * nx + i
			if skip.is_valid() and skip.call(a, a + 1, a + nx, a + nx + 1):
				continue
			if flip:
				idx.append_array([a, a + nx, a + 1, a + 1, a + nx, a + nx + 1])
			else:
				idx.append_array([a, a + 1, a + nx, a + 1, a + nx + 1, a + nx])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nrm
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


func _ground_colour(h: float, desert: bool) -> Color:
	if h < WATER + 0.2:
		return Color(0.28, 0.28, 0.28)
	if desert:
		return Color(0.7, 0.7, 0.7)
	return Color(0.42, 0.42, 0.42) if h < fields + 0.3 else Color(0.56, 0.56, 0.56)


func _build_ground() -> void:
	var mat := grey(1.0)
	mat.vertex_color_use_as_albedo = true
	# Job 25's ground, 8 m a vertex, with a hole where the fine ground lies.
	var nx := int(COARSE.size.x / COARSE_STEP) + 1
	var ny := int(COARSE.size.y / COARSE_STEP) + 1
	var pos := PackedVector3Array()
	var col := PackedColorArray()
	var inside := PackedByteArray()
	for j in ny:
		for i in nx:
			var x := COARSE.position.x + i * COARSE_STEP
			var y := COARSE.end.y - j * COARSE_STEP
			var h := terrain(x, y)
			pos.append(Vector3(x, h, -y))
			col.append(_ground_colour(h, h > 17.5))
			var l := to_town(x, y)
			inside.append(1 if (FINE.grow(-1.0).has_point(l) or ROAD.grow(-1.0).has_point(l)) else 0)
	var skip := func(a: int, b: int, c: int, d: int) -> bool:
		return inside[a] == 1 and inside[b] == 1 and inside[c] == 1 and inside[d] == 1
	_add_mesh(_grid_mesh(nx, ny, pos, col, skip), mat, "Ground")
	# The town and the road, 1 m a vertex, so the mound, ditches and dyke are sharp.
	for zone: Array in [[FINE, 1.0, 1.0], [ROAD, 2.0, 1.0]]:
		var z: Rect2 = zone[0]
		var sa: float = zone[1]
		var sb: float = zone[2]
		var zx := int(z.size.x / sa) + 1
		var zy := int(z.size.y / sb) + 1
		var p2 := PackedVector3Array()
		var c2 := PackedColorArray()
		for j in zy:
			for i in zx:
				var a := z.position.x + i * sa
				var b := z.end.y - j * sb
				var w := to_world(a, b)
				var h := terrain(w.x, w.y)
				p2.append(Vector3(w.x, h + 0.03, -w.y))
				c2.append(_ground_colour(h, false))
		_add_mesh(_grid_mesh(zx, zy, p2, c2, Callable()), mat, "TownGround")


func _add_mesh(mesh: Mesh, mat: Material, name_: String, at := Transform3D.IDENTITY) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name_
	mi.mesh = mesh
	mi.material_override = mat
	mi.transform = at
	add_child(mi)
	return mi


func _build_water() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(COARSE.size.x, COARSE.size.y)
	var water := grey(0.75, 0.12)
	water.metallic = 0.8
	water.metallic_specular = 1.0
	_add_mesh(plane, water, "Water", Transform3D(Basis.IDENTITY, Vector3(COARSE.get_center().x, WATER, -COARSE.get_center().y)))


func _pyramid_mesh(h: float) -> ArrayMesh:
	## A unit-based pyramid: base 1 x 1, height h, to be scaled across.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var c := [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]
	for k in 4:
		var a: Vector2 = c[k]
		var b: Vector2 = c[(k + 1) % 4]
		for v in [Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), Vector3(0, h, 0)]:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()


func _build_monuments() -> void:
	var stone := grey(0.82)
	var older := grey(0.66)
	var node := Node3D.new()
	node.name = "Monuments"
	add_child(node)
	for d: Dictionary in mon.monuments:
		if d.get("x") == null or d.get("base") == null:
			continue
		var sx := 0.0
		var sy := 0.0
		if d.base is Array:
			sx = d.base[0]
			sy = d.base[1]
		else:
			sx = d.base
			sy = d.base
		var at := g3(d.x, d.y, d.ground)
		var turn := -deg_to_rad(float(d.get("turn", 0.0) if d.get("turn") != null else 0.0))
		match d.kind:
			"pyramid", "queen_pyramid":
				var h: float = d.height if d.height != null else sx * 0.64
				var mi := MeshInstance3D.new()
				mi.name = d.id
				mi.mesh = _pyramid_mesh(h)
				mi.material_override = stone
				mi.transform = Transform3D(turned(turn, Vector3(sx, 1.0, sy)), at)
				node.add_child(mi)
			"temple", "tomb", "wall", "stele":
				var h2: float = d.height if d.height != null else TEMPLE_H
				var bm := BoxMesh.new()
				bm.size = Vector3(sx, h2 + 2.0, sy)
				var mi2 := MeshInstance3D.new()
				mi2.name = d.id
				mi2.mesh = bm
				mi2.material_override = older
				mi2.position = at + Vector3(0, (h2 - 2.0) * 0.5, 0)
				node.add_child(mi2)
			"statue":
				# The Sphinx, facing east: a long body, the head and forepaws at the east end.
				# Its body to 12 m, its head to its full height; job 25's base is 73 by 19 m.
				var sh: float = d.height
				for part in [[Vector3(-8, 6, 0), Vector3(57, 12, 17)], [Vector3(23, sh * 0.5, 0), Vector3(10, sh, 10)], [Vector3(30, 1.5, 0), Vector3(13, 3, 9)]]:
					var bm2 := BoxMesh.new()
					bm2.size = part[1]
					var mi3 := MeshInstance3D.new()
					mi3.name = "sphinx"
					mi3.mesh = bm2
					mi3.material_override = older
					mi3.position = at + part[0]
					node.add_child(mi3)
	# The causeways: raised ways of stone from the valley temples up to the pyramids.
	for d: Dictionary in mon.monuments:
		if d.kind != "causeway" or d.get("from") == null:
			continue
		var a := Vector2(d.from[0], d.from[1])
		var b := Vector2(d.to[0], d.to[1])
		var n := int(a.distance_to(b) / 10.0)
		var xs: Array[Transform3D] = []
		for i in n:
			var p := a.lerp(b, (i + 0.5) / n)
			var h := hm_at(p.x, p.y)
			var dir := (b - a).normalized()
			var basis := Basis(Vector3(dir.x, 0, -dir.y) * 10.4, Vector3.UP * 3.0, Vector3(dir.y, 0, dir.x) * float(d.width))
			xs.append(Transform3D(basis, g3(p.x, p.y, h + 0.5)))
		var box := BoxMesh.new()
		_multimesh(box, xs, older, String(d.id))


func _multimesh(mesh: Mesh, xforms: Array[Transform3D], mat: Material, name_: String) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = name_
	mmi.multimesh = mm
	mmi.material_override = mat
	add_child(mmi)
	return mmi


func _box_at(a0: float, b0: float, a1: float, b1: float, h0: float, h1: float) -> Transform3D:
	## A unit box stretched over a rectangle of the town's frame, from h0 to h1.
	var c := l3((a0 + a1) * 0.5, (b0 + b1) * 0.5, (h0 + h1) * 0.5)
	return Transform3D(town_basis(Vector3(a1 - a0, h1 - h0, b1 - b0)), c)


func _build_town() -> void:
	var walls: Array[Transform3D] = []
	var parapets: Array[Transform3D] = []
	var doors: Array[Transform3D] = []
	var steps: Array[Transform3D] = []
	var p := 0.25                                  # parapet thickness
	for hs: Dictionary in plan.houses:
		var r: Array = hs.rect
		var a0: float = r[0]
		var b0: float = r[1]
		var a1: float = r[2]
		var b1: float = r[3]
		var s := str(int(hs.storeys))
		var roof := street + float(roof_level[s])
		var top := street + float(hs.front)
		walls.append(_box_at(a0, b0, a1, b1, street - 1.0, roof))
		parapets.append(_box_at(a0, b0, a1, b0 + p, roof, top))
		parapets.append(_box_at(a0, b1 - p, a1, b1, roof, top))
		parapets.append(_box_at(a1 - p, b0 + p, a1, b1 - p, roof, top))
		if hs.get("climb", false):
			# A gap in the east parapet where the stair arrives.
			parapets.append(_box_at(a0, b0 + p, a0 + p, stair.end.y - 1.4, roof, top))
			parapets.append(_box_at(a0, stair.end.y, a0 + p, b1 - p, roof, top))
		else:
			parapets.append(_box_at(a0, b0 + p, a0 + p, b1 - p, roof, top))
		# The front door: 0.85 by 1.9 m, at one corner of the street side, a dark slab just proud of the wall.
		var dw := 0.85
		var dh := 1.9
		match hs.door:
			"S":
				doors.append(_box_at(a1 - 0.5 - dw, b0 - 0.04, a1 - 0.5, b0 + 0.02, street, street + dh))
			"N":
				doors.append(_box_at(a0 + 0.5, b1 - 0.02, a0 + 0.5 + dw, b1 + 0.04, street, street + dh))
			"E":
				doors.append(_box_at(a0 - 0.04, b0 + 1.0, a0 + 0.02, b0 + 1.0 + dw, street, street + dh))
	# The stair of the roof that can be climbed: 30 steps of 0.2 m.
	var n := 30
	for i in n:
		var b0s := stair.position.y + stair.size.y * i / n
		steps.append(_box_at(stair.position.x, b0s, stair.end.x, b0s + stair.size.y / n, street - 0.5, street + float(roof_level["2"]) * (i + 1) / n))
	# The walls of courts, the shrine, the precinct, from the solids that are not houses.
	var others: Array[Transform3D] = []
	for i in range(house_solids, solids.size()):
		var sd: Array = solids[i]
		var rr: Rect2 = sd[0]
		var base := street - 1.0 if rr.position.x < mound.end.x + 20.0 else fields - 1.0
		others.append(_box_at(rr.position.x, rr.position.y, rr.end.x, rr.end.y, base, sd[1]))
	var box := BoxMesh.new()
	_multimesh(box, walls, grey(0.6), "Houses")
	_multimesh(box, parapets, grey(0.6), "Parapets")
	_multimesh(box, doors, grey(0.12), "Doors")
	_multimesh(box, steps, grey(0.55), "Stair")
	_multimesh(box, others, grey(0.58), "Walls")


func _build_things() -> void:
	## The things of the plan as plain shapes, so the eye has a scale.
	var kinds := {}
	for t: Dictionary in plan.things:
		if not kinds.has(t.what):
			kinds[t.what] = []
		kinds[t.what].append(t)
	var cyl := CylinderMesh.new()
	cyl.radial_segments = 12
	cyl.rings = 1
	var ball := SphereMesh.new()
	ball.radial_segments = 12
	ball.rings = 6
	var box := BoxMesh.new()
	var shapes := {
		# what: [[mesh, size x, size y, size z, lift], ...]
		"Date palm": [[cyl, 0.35, 14.0, 0.35, 7.0], [ball, 7.0, 2.0, 7.0, 14.0]],
		"Sycomore fig": [[cyl, 0.8, 3.0, 0.8, 1.5], [ball, 10.0, 6.0, 10.0, 6.0]],
		"Tamarisk": [[cyl, 0.4, 2.0, 0.4, 1.0], [ball, 5.0, 4.0, 5.0, 3.5]],
		"Shared well": [[cyl, 1.9, 0.6, 1.9, 0.3]],
		"Well in the court": [[cyl, 1.9, 0.6, 1.9, 0.3]],
		"Shared bread oven": [[cyl, 0.8, 0.75, 0.8, 0.375]],
		"Granary bin": [[cyl, 2.0, 3.0, 2.0, 1.5], [ball, 2.0, 1.2, 2.0, 3.0]],
		"Granary bins, a pair": [[cyl, 2.0, 3.0, 2.0, 1.5], [ball, 2.0, 1.2, 2.0, 3.0]],
		"Potter's kiln": [[cyl, 2.2, 1.6, 2.2, 0.8]],
		"Market stall under an awning": [[box, 3.0, 0.08, 3.0, 2.2], [box, 1.6, 0.8, 0.8, 0.4]],
		"Boat at the quay": [[box, 3.0, 1.0, 11.0, -0.2]],
		"Trough": [[box, 2.0, 0.5, 0.6, 0.25]],
		"Shaduf over the ditch": [[box, 0.2, 3.0, 0.2, 1.5], [box, 0.15, 0.15, 5.0, 3.0]],
		"Water jars on a stand": [[cyl, 0.5, 0.9, 0.5, 0.45]],
		"Stone block, part-worked": [[box, 1.5, 1.0, 1.0, 0.5]],
		"Steps down to the water": [],
	}
	var mats := {"Date palm": grey(0.45), "Sycomore fig": grey(0.4), "Tamarisk": grey(0.45)}
	for what: String in kinds:
		if not shapes.has(what):
			continue
		var parts_: Array = shapes[what]
		for k in parts_.size():
			var sp: Array = parts_[k]
			var xs: Array[Transform3D] = []
			for t: Dictionary in kinds[what]:
				var w := to_world(t.a, t.b)
				var gh := terrain(w.x, w.y)
				if what == "Boat at the quay":
					gh = WATER
				xs.append(Transform3D(town_basis(Vector3(sp[1], sp[2], sp[3])), Vector3(w.x, gh + sp[4], -w.y)))
			_multimesh(sp[0], xs, mats.get(what, grey(0.5)), what)


func _build_environment() -> void:
	## The light, chosen with --light=NAME: "first", job 30's first light
	## (light_first.gd), or "plain", job 29's plain light below.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--light="):
			light_name = arg.substr(8)
	if light_name == "plain":
		_build_plain_light()
		return
	var script: Script = load("res://places/giza_town/light_%s.gd" % light_name)
	light = script.new()
	light.name = "Light"
	add_child(light)
	light.build(self)
	env = light.env
	sun = light.sun
	sun_dir = light.sun_dir
	parts = light.parts


func _build_plain_light() -> void:
	## Plain light: the sun where job 25 puts it for the town, at 108 degrees
	## (early February, the middle of Peret), 5 degrees up, about 25 minutes
	## after sunrise. Job 30 makes the real light.
	var az := deg_to_rad(108.0)
	var alt := deg_to_rad(5.0)
	sun_dir = Vector3(sin(az) * cos(alt), sin(alt), -cos(az) * cos(alt))
	var noise_tex := NoiseTexture2D.new()
	noise_tex.width = 512
	noise_tex.height = 512
	noise_tex.seamless = true
	var cn := FastNoiseLite.new()
	cn.frequency = 0.006
	noise_tex.noise = cn
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/first_light_sky.gdshader")
	sky_mat.set_shader_parameter("sun_dir", sun_dir)
	sky_mat.set_shader_parameter("cloud_noise", noise_tex)
	sky_mat.set_shader_parameter("energy", 0.55)
	sky_mat.set_shader_parameter("cloud_cover", 0.15)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	# Plain, even light in the shade, so the shapes read; job 30 makes the real light.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.55, 0.66)
	env.ambient_light_energy = 0.55
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.fog_light_color = Color(0.52, 0.45, 0.45)
	env.fog_density = 0.00012
	env.fog_sun_scatter = 0.05
	env.fog_aerial_perspective = 0.6
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.look_at_from_position(Vector3.ZERO, -sun_dir, Vector3.UP)
	sun.light_energy = 2.2
	sun.light_color = Color(1.0, 0.82, 0.62)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 3000.0
	sun.directional_shadow_split_1 = 0.02
	sun.directional_shadow_split_2 = 0.08
	sun.directional_shadow_split_3 = 0.3
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = 0.1
	sun.shadow_normal_bias = 3.0
	add_child(sun)
	apply_parts()


func apply_parts() -> void:
	if light:
		light.parts = parts
		light.apply_parts()
		return
	env.fog_enabled = parts.haze
	sun.shadow_enabled = parts.shadows


# ---------------------------------------------------------------- playing it

func start(view: bool) -> void:
	player = Walker.new()
	player.name = "Player"
	add_child(player)
	player.walk_speed = WALK
	player.run_speed = RUN
	var s := to_world(start_at.x, start_at.y)
	var ahead := to_world(start_at.x + 50.0, start_at.y)
	player.setup(self, Vector2(s.x, -s.y), Vector2(ahead.x, -ahead.y))
	player.figure.scale = Vector3.ONE * (FIGURE_H / SHEPHERD_H)
	player.cam.far = 8000.0
	if "--walk-test" in OS.get_cmdline_user_args():
		_run_walk_test.call_deferred()
	if view:
		player.frozen = true
		view_cam = view_camera(plan.views[0])
		view_cam.make_current()


func view_camera(v: Dictionary, bearing: float = -1.0) -> Camera3D:
	## A level camera, 60 degrees across at 16:9, at one of the plan's views.
	var c := Camera3D.new()
	c.keep_aspect = Camera3D.KEEP_WIDTH
	c.fov = 60.0
	c.near = 0.1
	c.far = 8000.0
	add_child(c)
	var w := to_world(v.a, v.b)
	var eye := Vector3(w.x, ground_height(w.x, -w.y) + EYE, -w.y)
	var br := deg_to_rad(bearing if bearing >= 0.0 else float(mon.town.main_street_bearing))
	c.look_at_from_position(eye, eye + Vector3(sin(br), 0.0, -cos(br)), Vector3.UP)
	return c


func pyramid_view(eye: Vector3, p: Array) -> Dictionary:
	## How much of a pyramid shows from an eye: it marches lines from the eye to
	## points up the middle of its near face, over the ground, the houses and
	## the monuments, and finds the lowest point that can be seen.
	var c: Vector2 = p[1]
	var e := Vector2(eye.x, -eye.z)
	var d := e.distance_to(c)
	var toward := (e - c).normalized()
	var half := maxf(p[4], p[5]) * 0.5
	var foot := c + toward * half
	var apex := Vector3(c.x, p[2] + p[3], -c.y)
	var foot3 := Vector3(foot.x, p[2], -foot.y)
	var rise := rad_to_deg(atan2(apex.y - eye.y, d))
	if not _clear(eye, apex, p[0]):
		return {"rise": rise, "seen": 0.0, "share": 0.0, "distance": d}
	var lo := 0.0
	var hi := 1.0
	if not _clear(eye, foot3, p[0]):
		for i in 9:
			var mid := (lo + hi) * 0.5
			if _clear(eye, foot3.lerp(apex, mid), p[0]):
				hi = mid
			else:
				lo = mid
	else:
		hi = 0.0
	var low_pt := foot3.lerp(apex, hi)
	var low := atan2(low_pt.y - eye.y, e.distance_to(Vector2(low_pt.x, -low_pt.z)))
	var share := (tan(deg_to_rad(rise)) - tan(maxf(low, -atan(HALF_V)))) / (2.0 * HALF_V)
	return {"rise": rise, "seen": rise - rad_to_deg(low), "share": share, "distance": d}


func _clear(from: Vector3, to: Vector3, skip: String) -> bool:
	var dist := Vector2(from.x, from.z).distance_to(Vector2(to.x, to.z))
	var t := 0.6
	while t < dist - 2.0:
		var f := t / dist
		var p := from.lerp(to, f)
		if solid_top(p.x, -p.z, skip) > p.y:
			return false
		t += 0.5 if t < 60.0 else (2.0 if t < 400.0 else 6.0)
	return true


func views_report() -> String:
	var names := {"khufu": "Khufu", "khafre": "Khafre", "menkaure": "Menkaure"}
	var lines: Array[String] = ["How the pyramids stand, as the game sees them (eye 1.6 m up; 60-degree view at 16:9, level):"]
	var i := 0
	for v: Dictionary in plan.views:
		i += 1
		var w := to_world(v.a, v.b)
		var eye := Vector3(w.x, ground_height(w.x, -w.y) + EYE, -w.y)
		lines.append("%d. %s (ground %.1f m)" % [i, v.name, eye.y - EYE])
		for p: Array in pyramids:
			if not names.has(p[0]):
				continue
			var r := pyramid_view(eye, p)
			var shown := "hidden" if r.seen <= 0.0 else "seen %4.1f deg, %3.0f%% of the picture's height" % [r.seen, r.share * 100.0]
			lines.append("   %-8s %5.0f m  rises %4.1f deg  %s" % [names[p[0]], r.distance, r.rise, shown])
	return "\n".join(lines)


func report() -> String:
	if plan.is_empty():
		return "giza_town: the files of jobs 25 and 27 were not found"
	var counts := {}
	for hs: Dictionary in plan.houses:
		counts[int(hs.storeys)] = counts.get(int(hs.storeys), 0) + 1
	var lines := [
		"the town: %d houses (%d of one storey, %d of two, %d of three), on a mound at %.1f m above the sea; built in %d ms" % [plan.houses.size(), counts.get(1, 0), counts.get(2, 0), counts.get(3, 0), street, built_ms],
		"the walk: %.0f m, %.1f minutes at %.1f m a second" % [plan.walk.length, float(plan.walk.length) / WALK / 60.0, WALK],
		light.describe() if light else "the light: plain (job 29), the sun at 108 degrees, 5 degrees up (job 25: early February, about 25 minutes after sunrise)",
	]
	return "\n".join(lines)


func _camera_above(centre: Vector2, size: float) -> Camera3D:
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.keep_aspect = Camera3D.KEEP_WIDTH
	c.size = size
	c.far = 5000.0
	add_child(c)
	c.look_at_from_position(Vector3(centre.x, 1500.0, -centre.y), Vector3(centre.x, 0.0, -centre.y), Vector3.FORWARD)
	return c


func take_pictures(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var shots := [["01_behind_moses_at_the_start", player.cam]]
	# Level, 60 degrees across, along the main street unless turned: the square to
	# Khufu, and the forecourt to Khufu past the corner of Amenhotep II's temple.
	var bearings := [-1.0, -1.0, 291.0, -1.0, -1.0, -1.0, 300.0]
	var names := ["02_the_landing", "03_the_main_street", "04_the_well_square_toward_khufu", "05_from_the_roof",
		"06_the_west_edge", "07_halfway_along_the_road", "08_the_forecourt"]
	for i in plan.views.size():
		shots.append([names[i], view_camera(plan.views[i], bearings[i])])
	shots.append(["09_the_sphinx_from_the_end_of_the_road", view_camera({"a": 690.0, "b": 0.0}, 253.0)])
	shots.append(["12_the_north_street", view_camera(NORTH_STREET, 273.0)])
	shots.append(["13_a_lane", view_camera(LANE, 3.0)])
	var tc := to_world(0.0, 0.0)
	shots.append(["10_the_town_from_above", _camera_above(tc, 360.0)])
	var wc := to_world(300.0, -100.0)
	shots.append(["11_the_walk_from_above", _camera_above(Vector2(wc.x - 300.0, wc.y), 2400.0)])
	for shot in shots:
		var cam: Camera3D = shot[1]
		cam.make_current()
		if String(shot[0]).ends_with("from_above"):
			env.fog_enabled = false
			env.volumetric_fog_enabled = false      # the sunlit dust is a glare from above
			if not light:
				sun.rotation = Vector3(-PI * 0.32, PI * 0.8, 0.0)
		for i in 30:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var path := dir.path_join("%s.png" % shot[0])
		get_viewport().get_texture().get_image().save_png(path)
		print("saved ", path)
	apply_parts()
	if light:
		await _bounce_pictures(dir)
		_beside_take_a(dir)
	var f := FileAccess.open(dir.path_join("numbers.txt"), FileAccess.WRITE)
	f.store_string(report() + "\n\n" + views_report() + "\n")


func _bounce_pictures(dir: String) -> void:
	## The narrow streets lit each way the light offers (light.BOUNCES).
	var keep: String = light.bounce
	var spots := [["the_main_street", view_camera(plan.views[1])], ["the_north_street", view_camera(NORTH_STREET, 273.0)], ["a_lane", view_camera(LANE, 3.0)]]
	for b: String in light.BOUNCES:
		light.set_bounce(b)
		for sp in spots:
			(sp[1] as Camera3D).make_current()
			for i in (90 if b == "sdfgi" else 30):
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var path := dir.path_join("bounce_%s_%s.png" % [b, sp[0]])
			get_viewport().get_texture().get_image().save_png(path)
			print("saved ", path)
	light.set_bounce(keep)


func _beside_take_a(dir: String) -> void:
	## Take A beside the game's pictures, the same height, for judging the look.
	var take_a := Image.load_from_file(_data_path("../../art/key-pictures/moses-before-the-pyramid-a-first-light.jpg"))
	if take_a == null:
		return
	for n in ["05_from_the_roof", "03_the_main_street", "07_halfway_along_the_road", "02_the_landing"]:
		var shot := Image.load_from_file(dir.path_join(n + ".png"))
		if shot == null:
			continue
		var h := 720
		var a := take_a.duplicate()
		a.resize(int(a.get_width() * h / float(a.get_height())), h, Image.INTERPOLATE_LANCZOS)
		shot.resize(int(shot.get_width() * h / float(shot.get_height())), h, Image.INTERPOLATE_LANCZOS)
		var gap := 12
		var out := Image.create(a.get_width() + gap + shot.get_width(), h, false, Image.FORMAT_RGB8)
		out.fill(Color(0.1, 0.1, 0.12))
		a.convert(Image.FORMAT_RGB8)
		shot.convert(Image.FORMAT_RGB8)
		out.blit_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i.ZERO)
		out.blit_rect(shot, Rect2i(Vector2i.ZERO, shot.get_size()), Vector2i(a.get_width() + gap, 0))
		var path := dir.path_join("beside_take_a_%s.png" % n.substr(3))
		out.save_png(path)
		print("saved ", path)


func measure_cost() -> String:
	## The time a frame takes at five spots, with each part of the light on and
	## off, and each way of lighting the streets, at 1920x1080 with vsync off.
	## (Godot cannot time the graphics card alone on Metal.) Each is the
	## average of 120 frames after 30 (or 90, for SDFGI) to settle.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	Engine.max_fps = 0
	for i in 30:
		await RenderingServer.frame_post_draw
	var lines: Array[String] = []
	var size := get_viewport().get_visible_rect().size
	lines.append("Time per frame at %dx%d on %s (%s):" % [size.x, size.y, RenderingServer.get_video_adapter_name(), light.describe() if light else "plain light"])
	lines.append("  %-30s %-24s %8s %6s %8s %8s %6s" % ["where", "case", "frame", "fps", "objects", "tris", "calls"])
	print("\n".join(lines))
	var all: Dictionary = parts.duplicate()
	var cases := [["everything", {}, ""]]
	for k in all.keys():
		cases.append(["without " + k, {k: false}, ""])
	var none := {}
	for k in all.keys():
		none[k] = false
	cases.append(["none of them", none, ""])
	if light:
		for bn: String in light.BOUNCES:
			if bn != light.bounce:
				cases.append(["streets lit by " + bn, {}, bn])
	var spots := [["behind Moses at the start", player.cam], ["the main street", view_camera(plan.views[1])],
		["the north street", view_camera(NORTH_STREET, 273.0)], ["the roof", view_camera(plan.views[3])],
		["the west edge", view_camera(plan.views[4])]]
	var keep: String = light.bounce if light else ""
	# --cost-scale=2 draws the 3D view at twice the width and height, four times
	# the pixels: a stand-in for a graphics card with a quarter of the power.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--cost-scale="):
			get_viewport().scaling_3d_scale = float(arg.substr(13))
			lines[0] += " drawn at %.1f times the width and height" % get_viewport().scaling_3d_scale
			print(lines[0])
			cases = [cases[0], cases[1], cases[3]]
	for sp in spots:
		(sp[1] as Camera3D).make_current()
		for c in cases:
			parts = all.duplicate()
			for k in c[1]:
				parts[k] = c[1][k]
			apply_parts()
			if light:
				light.set_bounce(c[2] if c[2] != "" else keep)
			for i in (90 if c[2] == "sdfgi" else 30):
				await RenderingServer.frame_post_draw
			var t0 := Time.get_ticks_usec()
			for i in 120:
				await RenderingServer.frame_post_draw
			var ms := (Time.get_ticks_usec() - t0) / 120.0 / 1000.0
			var objs := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
			var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
			var calls := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			lines.append("  %-30s %-24s %6.2f ms %6.0f %8d %7.2fM %6d" % [sp[0], c[0], ms, 1000.0 / ms, objs, prims / 1e6, calls])
			print(lines[-1])
	parts = all
	apply_parts()
	if light:
		light.set_bounce(keep)
	return "\n".join(lines)


func _run_walk_test() -> void:
	print(walk_test())
	get_tree().quit()


func walk_test() -> String:
	## Walks Moses from the start to the forecourt at a walking pace, and up
	## onto the roof that can be climbed, stepping the game's own movement in
	## fixed steps of a thirtieth of a second. Fails if he gets stuck.
	var dt := 1.0 / 30.0
	player.use_auto = true
	var lines: Array[String] = []
	var ok := true
	var legs := [["the way", plan.walk.points]]
	var c := climb_rect
	legs.append(["the roof", [[c.position.x - 6.0, 0.0], [stair.position.x + stair.size.x * 0.5, stair.position.y - 0.6],
		[stair.position.x + stair.size.x * 0.5, stair.end.y - 0.2], [c.position.x + 0.7, stair.end.y - 0.4], [c.get_center().x, c.get_center().y]]])
	for leg in legs:
		var pts: Array = leg[1]
		var s := to_world(pts[0][0], pts[0][1])
		player.position = Vector3(s.x, ground_height(s.x, -s.y), -s.y)
		var walked := 0.0
		var secs := 0.0
		var top := player.position.y
		var stuck := false
		for k in range(1, pts.size()):
			var w := to_world(pts[k][0], pts[k][1])
			player.auto_target = Vector2(w.x, -w.y)
			var last_check := Vector2(player.position.x, player.position.z)
			var since := 0.0
			while player.distance_to(player.auto_target) > 0.4:
				var before := Vector2(player.position.x, player.position.z)
				player._process(dt)
				var after := Vector2(player.position.x, player.position.z)
				walked += before.distance_to(after)
				secs += dt
				since += dt
				top = maxf(top, player.position.y)
				if absf(player.position.y - ground_height(after.x, after.y)) > 0.01:
					lines.append("  %s: off the ground at a %.0f" % [leg[0], to_town(after.x, -after.y).x])
					ok = false
				if since > 5.0:
					if after.distance_to(last_check) < 1.0:
						var l := to_town(after.x, -after.y)
						lines.append("  %s: STUCK at a %.1f, b %.1f" % [leg[0], l.x, l.y])
						stuck = true
						ok = false
						break
					last_check = after
					since = 0.0
			if stuck:
				break
		lines.append("  %s: %.0f m in %.1f minutes; highest point %.1f m above the sea%s" % [leg[0], walked, secs / 60.0, top, " (stuck)" if stuck else ""])
	# And the edges hold: walk straight off each side of the town and the road.
	for probe in [[-80.0, 0.0, -80.0, 140.0, "north down the cross street, off the mound"], [50.0, 0.0, 50.0, -140.0, "south down the cross street, off the mound"],
			[-150.0, 0.0, -230.0, 0.0, "east into the canal"], [140.0, 0.0, 200.0, 40.0, "west off the mound, beside the road"],
			[400.0, 0.0, 400.0, 40.0, "north off the road"], [400.0, 0.0, 400.0, -40.0, "south off the road"], [735.0, 5.0, 735.0, 60.0, "north out of the forecourt"]]:
		var s2 := to_world(probe[0], probe[1])
		var e2 := to_world(probe[2], probe[3])
		player.position = Vector3(s2.x, ground_height(s2.x, -s2.y), -s2.y)
		player.auto_target = Vector2(e2.x, -e2.y)
		for i in 30 * 120:
			player._process(dt)
		var l2 := to_town(player.position.x, -player.position.z)
		var wet := terrain(to_world(l2.x, l2.y).x, to_world(l2.x, l2.y).y) < WATER
		lines.append("  walking %s: held at a %.0f, b %.0f, %s" % [probe[4], l2.x, l2.y, "IN THE WATER" if wet else "on dry ground"])
		if wet:
			ok = false
	player.use_auto = false
	return ("walk test: PASSED\n" if ok else "walk test: FAILED\n") + "\n".join(lines)
