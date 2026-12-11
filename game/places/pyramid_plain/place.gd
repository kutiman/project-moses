extends Node3D
## The pyramid plain, in grey (job 11).
##
## The place of the key picture, take A, First light, built from plain grey
## shapes with no textures, to find out whether it works at its true size.
##
## Walk it:            godot --path game -- --place=pyramid_plain
## The picture's view: godot --path game -- --place=pyramid_plain --view
## Save pictures:      godot --path game -- --place=pyramid_plain --shots=/some/folder
## Another pyramid:    add --pyramid=146 (its height in metres; 230 is the default)
##
## How it is laid out. The key picture is 2,565 by 1,439 pixels. A camera is
## matched to it: 60 degrees across, tilted 3.6 degrees down so that the horizon
## falls where the picture's does, standing 2.1 metres above the rock. Every
## feature below (the river, the towns, the boats, the sun, Moses' feet, the
## pyramid's tip and base) is written as the pixel where the picture shows it,
## and is traced from the camera back onto the ground. So the grey view lines up
## with the picture by construction, and what is measured is the size the world
## must have for it to look so. The numbers are printed when the place is built.
##
## The river plain is at height 0. Metres throughout. -Z is towards the pyramid.

const Player := preload("res://core/player.gd")

# ---------------------------------------------------------------- the picture
const PIC := Vector2(2565.0, 1439.0)
const FOCAL := 2221.0                      # pixels: 60 degrees across the picture
const PITCH := -3.6                        # degrees: the horizon at pixel row 580
const LEDGE := 90.0                        # the top of the rock, above the river plain
const EYE := 2.1                           # the picture's eye, above the rock

const P_APEX := Vector2(1830, 232)         # the tip of the capstone
const P_BASE := Vector2(1808, 652)         # the middle of the pyramid's base
const P_SUN := Vector2(2160, 510)
const P_MOSES := Vector2(690, 1175)        # his feet
# The pyramid's base corners as the picture shows them: left, front, right.
const P_CORNERS := [Vector2(1395, 658), Vector2(2000, 677), Vector2(2220, 646)]
const CAPSTONE := 0.22                     # the gilded top, as a share of the height

# The river, from far upstream (left) to where it leaves the picture (right),
# with its width in metres at each point.
const P_RIVER := [
	[Vector2(1050, 618), 70.0], [Vector2(760, 632), 80.0], [Vector2(470, 655), 90.0],
	[Vector2(230, 700), 110.0], [Vector2(260, 760), 120.0], [Vector2(480, 805), 130.0],
	[Vector2(760, 845), 150.0], [Vector2(1050, 880), 170.0], [Vector2(1350, 912), 190.0],
	[Vector2(1750, 952), 200.0], [Vector2(2150, 985), 210.0], [Vector2(2565, 1002), 210.0],
]
# Towns, as outlines in the picture.
const P_NEAR_TOWN := [Vector2(1440, 1439), Vector2(1460, 1185), Vector2(1800, 1120), Vector2(2300, 1085), Vector2(2565, 1095), Vector2(2565, 1439)]
const P_FAR_BANK_TOWN := [Vector2(1790, 880), Vector2(2020, 845), Vector2(2470, 852), Vector2(2480, 945), Vector2(1830, 958)]
const P_FAR_TOWN := [Vector2(1000, 628), Vector2(1310, 636), Vector2(1310, 662), Vector2(1000, 656)]
const P_BOATS := [Vector2(1140, 905), Vector2(2195, 1080), Vector2(395, 768), Vector2(1880, 985), Vector2(1780, 968)]

# The rock Moses stands on, as an outline on its top, in metres around the eye.
# Its front edge runs just beyond his feet, as in the picture.
const ROCK := [Vector2(3.0, -1.5), Vector2(-0.4, -5.6), Vector2(-1.6, -9.0), Vector2(-9.0, -21.0),
	Vector2(-26.0, -40.0), Vector2(-62.0, -34.0), Vector2(-90.0, 15.0), Vector2(-30.0, 40.0), Vector2(8.0, 22.0)]
# The way down: a spur that falls gently from the back of the rock to the plain.
const RAMP_FROM := Vector2(-70.0, 10.0)
const RAMP_TO := Vector2(-480.0, 260.0)

const GIZA_RATIO := 146.6 / 230.3          # height to side, of the largest pyramid of Giza
const TERRAIN_HALF := 7000.0
const TERRAIN_N := 420
const WATER_Y := -0.8

# The light (job 12).
const LIGHT_LIFT := 4.0                    # degrees the light is raised above the sun's disc
const SUN_ENERGY := 2.2
const AMBIENT := 1.4
const EXPOSURE := 1.0
const SKY_ENERGY := 0.55

# The matte (painted far, built near): take A laid onto the land from the
# picture's eye, beyond PAINT_FROM metres. See shaders/matte.gdshader.
const PLATE := "res://assets/matte/take-a-wide.jpg"   # take A without Moses, widened at the sides; both by Nano Banana 3
const PLATE_SIZE := Vector2(3213.0, 1439.0)   # take A sits in its middle at full size, 324 new pixels each side: 72 degrees across
const PAINT_FROM := 150.0
const PAINT_FULL := 260.0
const HEIGHTS_SIZE := 1024

var pyramid_h := 230.0
var matte := true                          # false: the grey place of job 11, in the light of job 12
var plate: Texture2D
var heights_tex: ImageTexture

var eye := Vector3(0.0, LEDGE + EYE, 0.0)
var river: Array[Vector2] = []
var river_w: Array[float] = []
var pyramid_at := Vector2.ZERO
var pyramid_side := 0.0
var pyramid_turn := 0.0                    # radians about the vertical
var pyramid_fit_px := 0.0                  # how far the fitted pyramid misses the picture's, in pixels
var plateau_h := 0.0
var moses_at := Vector2.ZERO
var ford := Vector2.ZERO
var sun_dir := Vector3.ZERO
var route: Array[Vector2] = []

var obstacles: Array[Vector3] = []          # the player's interface: none here
var grid_xs := PackedFloat32Array()
var grid_h := PackedFloat32Array()
var noise := FastNoiseLite.new()
var noise_fine := FastNoiseLite.new()
var player: Node3D
var view_cam: Camera3D
var env: Environment
var sky_mat: ShaderMaterial
var parts := {"shadows": true, "haze": true, "dust": true, "glow": true, "ssao": true}
var sun: DirectionalLight3D


# ---------------------------------------------------------------- tracing the picture

func ray(px: Vector2) -> Vector3:
	## The direction from the eye through a pixel of the key picture.
	var d := Vector3((px.x - PIC.x * 0.5) / FOCAL, (PIC.y * 0.5 - px.y) / FOCAL, -1.0)
	return Basis(Vector3.RIGHT, deg_to_rad(PITCH)) * d


func to_pixel(p: Vector3) -> Vector2:
	## Where a point falls in the key picture.
	var q := key_basis().inverse() * (p - eye)
	return Vector2(PIC.x * 0.5 + FOCAL * q.x / -q.z, PIC.y * 0.5 - FOCAL * q.y / -q.z)


func _pyramid_error(v: PackedFloat64Array) -> float:
	## How far a pyramid at (x, z, base height, side, turn) falls from the
	## picture's, in pixels squared, with its height held.
	var c := Vector3(v[0], v[2], v[1])
	var b := Basis(Vector3.UP, v[4])
	var pts: Array[Vector2] = []
	for k in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		pts.append(to_pixel(c + b * Vector3(k.x * v[3] * 0.5, 0.0, k.y * v[3] * 0.5)))
	var left := pts[0]
	var right := pts[0]
	var front := pts[0]
	for q in pts:
		if q.x < left.x: left = q
		if q.x > right.x: right = q
		if q.y > front.y: front = q
	var e := to_pixel(c + Vector3(0.0, pyramid_h, 0.0)).distance_squared_to(P_APEX)
	e += left.distance_squared_to(P_CORNERS[0]) + front.distance_squared_to(P_CORNERS[1]) + right.distance_squared_to(P_CORNERS[2])
	return e


func _fit_pyramid() -> void:
	## Moves, sizes and turns the pyramid until its tip and corners fall where
	## the picture has them (Nelder-Mead; the height stays as chosen).
	var x0 := PackedFloat64Array([pyramid_at.x, pyramid_at.y, plateau_h, pyramid_side, pyramid_turn])
	var steps := [40.0, 40.0, 5.0, 20.0, 0.1]
	var simplex: Array[PackedFloat64Array] = [x0]
	for i in 5:
		var v := x0.duplicate()
		v[i] += steps[i]
		simplex.append(v)
	var f: Array[float] = []
	for v in simplex:
		f.append(_pyramid_error(v))
	for it in 3000:
		var order := range(6)
		order.sort_custom(func(a, b): return f[a] < f[b])
		var s2: Array[PackedFloat64Array] = []
		var f2: Array[float] = []
		for i in order:
			s2.append(simplex[i])
			f2.append(f[i])
		simplex = s2
		f = f2
		var mid := PackedFloat64Array([0, 0, 0, 0, 0])
		for i in 5:
			for k in 5:
				mid[k] += simplex[i][k] / 5.0
		var worst := simplex[5]
		var refl := PackedFloat64Array([0, 0, 0, 0, 0])
		for k in 5:
			refl[k] = mid[k] + (mid[k] - worst[k])
		var fr := _pyramid_error(refl)
		if fr < f[0]:
			var exp := PackedFloat64Array([0, 0, 0, 0, 0])
			for k in 5:
				exp[k] = mid[k] + 2.0 * (mid[k] - worst[k])
			var fe := _pyramid_error(exp)
			if fe < fr:
				simplex[5] = exp
				f[5] = fe
			else:
				simplex[5] = refl
				f[5] = fr
		elif fr < f[4]:
			simplex[5] = refl
			f[5] = fr
		else:
			var con := PackedFloat64Array([0, 0, 0, 0, 0])
			for k in 5:
				con[k] = mid[k] + 0.5 * (worst[k] - mid[k])
			var fc := _pyramid_error(con)
			if fc < f[5]:
				simplex[5] = con
				f[5] = fc
			else:
				for i in range(1, 6):
					for k in 5:
						simplex[i][k] = simplex[0][k] + 0.5 * (simplex[i][k] - simplex[0][k])
					f[i] = _pyramid_error(simplex[i])
	var best := simplex[0]
	for i in 6:
		if f[i] < _pyramid_error(best):
			best = simplex[i]
	pyramid_at = Vector2(best[0], best[1])
	plateau_h = best[2]
	pyramid_side = best[3]
	pyramid_turn = best[4]
	pyramid_fit_px = sqrt(_pyramid_error(best) / 4.0)


func on_ground(px: Vector2, ground_y: float = 0.0) -> Vector2:
	## Where the ray through a pixel meets level ground at a height.
	var d := ray(px)
	var t := (ground_y - eye.y) / d.y
	return Vector2(eye.x + d.x * t, eye.z + d.z * t)


func _lay_out() -> void:
	noise.seed = 7
	noise.frequency = 0.0016
	noise.fractal_octaves = 4
	noise_fine.seed = 8
	noise_fine.frequency = 0.02
	noise_fine.fractal_octaves = 3

	# The pyramid: the tip and the middle of the base lie on two rays, one
	# above the other. Its height fixes how far away it must stand.
	var a := ray(P_APEX)
	var b := ray(P_BASE)
	var slope_a := a.y / Vector2(a.x, a.z).length()
	var slope_b := b.y / Vector2(b.x, b.z).length()
	var dist := pyramid_h / (slope_a - slope_b)
	var flat := Vector2(b.x, b.z).normalized()
	pyramid_at = Vector2(eye.x, eye.z) + flat * dist
	plateau_h = eye.y + slope_b * dist
	pyramid_side = pyramid_h / GIZA_RATIO
	var to_eye := Vector2(eye.x, eye.z) - pyramid_at
	pyramid_turn = atan2(to_eye.x, to_eye.y) + deg_to_rad(15.0)
	_fit_pyramid()

	for p: Array in P_RIVER:
		river.append(on_ground(p[0], 0.0))
		river_w.append(p[1])
	# Carry the river on past both ends of the picture.
	var n := river.size()
	river.insert(0, river[0] + (river[0] - river[1]).normalized() * 6000.0)
	river_w.insert(0, river_w[0])
	river.append(river[n] + (river[n] - river[n - 1]).normalized() * 6000.0)
	river_w.append(river_w[n])

	moses_at = on_ground(P_MOSES, LEDGE)
	var s := ray(P_SUN)
	sun_dir = s.normalized()

	# The ford: where the river comes nearest the line from the rock to the pyramid.
	var best := INF
	for i in range(1, river.size() - 2):
		var q := Geometry2D.get_closest_points_between_segments(river[i], river[i + 1], RAMP_TO, pyramid_at)
		var dd := q[0].distance_to(q[1])
		if dd < best:
			best = dd
			ford = q[0]

	var foot := pyramid_at + (ford - pyramid_at).normalized() * (pyramid_side * 0.5 + 8.0)
	route = [moses_at, RAMP_FROM, RAMP_TO, ford, foot]


# ---------------------------------------------------------------- the shape of the land

func _river_distance(p: Vector2) -> Vector2:
	## The distance to the river's middle, and the river's half-width there.
	var best := INF
	var half := 50.0
	for i in river.size() - 1:
		var c := Geometry2D.get_closest_point_to_segment(p, river[i], river[i + 1])
		var d := p.distance_to(c)
		if d < best:
			best = d
			var seg := river[i + 1] - river[i]
			var t := clampf((c - river[i]).dot(seg) / maxf(seg.length_squared(), 0.001), 0.0, 1.0)
			half = lerpf(river_w[i], river_w[i + 1], t) * 0.5
	return Vector2(best, half)


func _rock_height(p: Vector2) -> float:
	var poly := PackedVector2Array(ROCK)
	var inside := Geometry2D.is_point_in_polygon(p, poly)
	var edge := INF
	for i in poly.size():
		var c := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
		edge = minf(edge, p.distance_to(c))
	var top := LEDGE + noise_fine.get_noise_2d(p.x * 3.0, p.y * 3.0) * 0.6
	if inside:
		# A rise towards the back and the left, so the ledge reads as a ledge.
		return top + clampf(edge - 6.0, 0.0, 20.0) * 0.12 * smoothstep(-10.0, -60.0, p.x)
	# The cliff: a sheer fall, broken by noise, with a skirt of scree at its foot.
	var fall := 1.0 - smoothstep(0.0, 16.0 + noise.get_noise_2d(p.x * 8.0, p.y * 8.0) * 6.0, edge)
	var scree := 14.0 * smoothstep(4.0, 18.0, edge) * (1.0 - smoothstep(18.0, 70.0, edge))
	var cliff := maxf(top * pow(fall, 0.35), scree)
	# The way down, a spur from the back of the rock to the plain.
	var c2 := Geometry2D.get_closest_point_to_segment(p, RAMP_FROM, RAMP_TO)
	var t := RAMP_FROM.distance_to(c2) / RAMP_FROM.distance_to(RAMP_TO)
	var spur_top := lerpf(LEDGE - 2.0, 0.0, t)
	var spur := spur_top * (1.0 - smoothstep(14.0, 70.0, p.distance_to(c2)))
	return maxf(cliff, spur)


func height(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var h := noise.get_noise_2d(x, z) * 2.0
	# The desert the pyramid stands on, above the river plain, with dunes.
	var r := p.distance_to(pyramid_at)
	var plateau := plateau_h * (1.0 - smoothstep(pyramid_side * 0.9 + 120.0, pyramid_side * 0.9 + 420.0, r))
	plateau += (noise.get_noise_2d(x * 4.0, z * 4.0) * 5.0) * smoothstep(pyramid_side * 0.8, pyramid_side * 1.4, r) * smoothstep(0.0, 10.0, plateau)
	# The pyramid's own court is level.
	plateau = lerpf(plateau, plateau_h, 1.0 - smoothstep(pyramid_side * 0.6, pyramid_side * 0.9, r))
	h = maxf(h, plateau)
	# Far hills, so the horizon is a ridge line.
	var d := p.length()
	h += 260.0 * smoothstep(3500.0, 6500.0, d) * (0.6 + 0.6 * noise.get_noise_2d(x * 0.6, z * 0.6))
	# The rock and its way down.
	if absf(x) < 700.0 and absf(z) < 700.0:
		h = maxf(h, _rock_height(p))
	# The river cuts through everything.
	var rv := _river_distance(p)
	if rv.x < rv.y + 60.0:
		var bed := -4.0 * (1.0 - smoothstep(rv.y * 0.4, rv.y, rv.x))
		if p.distance_to(ford) < 24.0:
			bed = maxf(bed, -0.4)            # the ford: shallow enough to wade
		var bank := smoothstep(rv.y, rv.y + 60.0, rv.x)
		h = lerpf(minf(bed, 0.0), h, bank)
	return h


func _warp(u: float) -> float:
	# Grid lines dense near the rock and the way across, sparse far away.
	return TERRAIN_HALF * (0.07 * u + 0.93 * u * u * u)


func ground_height(x: float, z: float) -> float:
	## The height of the drawn land at a point, so feet meet the ground exactly.
	var n := TERRAIN_N
	var i := clampi(grid_xs.bsearch(x) - 1, 0, n - 1)
	var j := clampi(grid_xs.bsearch(z) - 1, 0, n - 1)
	var fx := clampf((x - grid_xs[i]) / (grid_xs[i + 1] - grid_xs[i]), 0.0, 1.0)
	var fz := clampf((z - grid_xs[j]) / (grid_xs[j + 1] - grid_xs[j]), 0.0, 1.0)
	var side := n + 1
	var h00 := grid_h[j * side + i]
	var h10 := grid_h[j * side + i + 1]
	var h01 := grid_h[(j + 1) * side + i]
	var h11 := grid_h[(j + 1) * side + i + 1]
	return lerpf(lerpf(h00, h10, fx), lerpf(h01, h11, fx), fz)


# ---------------------------------------------------------------- building

func key_basis() -> Basis:
	return Basis(Vector3.RIGHT, deg_to_rad(PITCH))


func painted(p: Vector2) -> bool:
	## Whether a point on the ground is shown by the painting, not built.
	return matte and p.distance_to(Vector2(eye.x, eye.z)) > PAINT_FROM


func surface(base: Color) -> Material:
	## A material for the land and the pyramid: the painting where it is
	## painted, the base colour where it is built.
	if not matte:
		return grey(base.r)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/matte.gdshader")
	m.set_shader_parameter("plate", plate)
	m.set_shader_parameter("heights", heights_tex)
	m.set_shader_parameter("heights_half", TERRAIN_HALF)
	m.set_shader_parameter("eye", eye)
	m.set_shader_parameter("key_inv", key_basis().inverse())
	m.set_shader_parameter("focal", FOCAL)
	m.set_shader_parameter("plate_size", PLATE_SIZE)
	m.set_shader_parameter("paint_from", PAINT_FROM)
	m.set_shader_parameter("paint_full", PAINT_FULL)
	m.set_shader_parameter("base_color", base)
	m.set_shader_parameter("exposure", EXPOSURE)
	m.set_shader_parameter("white", 6.0)
	m.set_shader_parameter("pyr_base", Vector3(pyramid_at.x, plateau_h, pyramid_at.y))
	m.set_shader_parameter("pyr_inv", Basis(Vector3.UP, pyramid_turn).inverse())
	m.set_shader_parameter("pyr_half", pyramid_side * 0.5)
	m.set_shader_parameter("pyr_h", pyramid_h)
	m.set_shader_parameter("debug", int(OS.get_environment("MATTE_DEBUG")) if OS.get_environment("MATTE_DEBUG") != "" else 0)
	return m


func pyramid_height(p: Vector2) -> float:
	## The height of the pyramid's faces above the ground at a point, or 0.
	var local := Basis(Vector3.UP, pyramid_turn).inverse() * Vector3(p.x - pyramid_at.x, 0.0, p.y - pyramid_at.y)
	var r := maxf(absf(local.x), absf(local.z)) / (pyramid_side * 0.5)
	return pyramid_h * maxf(1.0 - r, 0.0) if r < 1.0 else 0.0


func _bake_heights() -> void:
	## The land as a height map, for the matte to tell what the eye can see.
	## The pyramid is left out: the matte tests it as a shape.
	var n := HEIGHTS_SIZE
	var img := Image.create(n, n, false, Image.FORMAT_RF)
	for j in n:
		var z := (float(j) + 0.5) / n * 2.0 * TERRAIN_HALF - TERRAIN_HALF
		for i in n:
			var x := (float(i) + 0.5) / n * 2.0 * TERRAIN_HALF - TERRAIN_HALF
			var h := ground_height(x, z)
			img.set_pixel(i, j, Color(h, 0, 0))
	heights_tex = ImageTexture.create_from_image(img)


func grey(v: float, rough: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(v, v, v)
	m.roughness = rough
	return m


func build() -> void:
	_lay_out()
	_build_terrain()
	if matte:
		plate = load(PLATE)
		_bake_heights()
		($Land as MeshInstance3D).material_override = surface(Color(0.5, 0.5, 0.5))
	_build_water()
	_build_pyramid()
	_build_towns()
	_build_palms()
	_build_boats()
	_build_environment()


func _build_terrain() -> void:
	var n := TERRAIN_N
	var side := n + 1
	var xs := PackedFloat32Array()
	xs.resize(side)
	for i in side:
		xs[i] = _warp(float(i) / n * 2.0 - 1.0)
	var hs := PackedFloat32Array()
	hs.resize(side * side)
	for j in side:
		for i in side:
			hs[j * side + i] = height(xs[i], xs[j])
	grid_xs = xs
	grid_h = hs

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in side:
		for i in side:
			st.add_vertex(Vector3(xs[i], hs[j * side + i], xs[j]))
	for j in n:
		for i in n:
			var a := j * side + i
			st.add_index(a)
			st.add_index(a + 1)
			st.add_index(a + side)
			st.add_index(a + 1)
			st.add_index(a + side + 1)
			st.add_index(a + side)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "Land"
	mi.mesh = st.commit()
	mi.material_override = grey(0.5)
	add_child(mi)


func _build_water() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(TERRAIN_HALF * 2.0, TERRAIN_HALF * 2.0)
	var mi := MeshInstance3D.new()
	mi.name = "Water"
	mi.mesh = plane
	mi.position.y = WATER_Y
	# Still grey, but a mirror for the sky: the river is the brightest thing
	# on the plain in take A, because it carries the sunrise.
	var water := grey(0.75, 0.16)
	water.metallic = 0.85
	water.metallic_specular = 1.0
	mi.material_override = surface(Color(0.3, 0.3, 0.3)) if matte else water
	add_child(mi)


func _build_pyramid() -> void:
	# Four faces and a capstone, turned so that two faces show, as in the picture.
	var cap := CAPSTONE
	var body := _pyramid_mesh(pyramid_side, pyramid_h, 0.0, 1.0 - cap)
	var top := _pyramid_mesh(pyramid_side, pyramid_h, 1.0 - cap, 1.0)
	var node := Node3D.new()
	node.name = "Pyramid"
	node.position = Vector3(pyramid_at.x, plateau_h, pyramid_at.y)
	node.rotation.y = pyramid_turn
	add_child(node)
	for pair in [[body, surface(Color(0.78, 0.78, 0.78))], [top, surface(Color(0.95, 0.95, 0.95))]]:
		if pair[1] is ShaderMaterial:
			pair[1].set_shader_parameter("march", false)
		var mi := MeshInstance3D.new()
		mi.mesh = pair[0]
		mi.material_override = pair[1]
		node.add_child(mi)
	# The door, as a dark notch on the near face.
	var door := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(pyramid_side * 0.06, pyramid_h * 0.035, 3.0)
	door.mesh = bm
	door.material_override = grey(0.12)
	door.visible = not matte
	door.position = Vector3(0.0, pyramid_h * 0.0175, pyramid_side * 0.5 - 1.0)
	node.add_child(door)


func _pyramid_mesh(base: float, h: float, from: float, to: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)                 # flat faces: the edges stay sharp
	var c := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for k in 4:
		var a: Vector2 = c[k] * base * 0.5
		var b: Vector2 = c[(k + 1) % 4] * base * 0.5
		var a0 := Vector3(a.x * (1.0 - from), h * from, a.y * (1.0 - from))
		var b0 := Vector3(b.x * (1.0 - from), h * from, b.y * (1.0 - from))
		var a1 := Vector3(a.x * (1.0 - to), h * to, a.y * (1.0 - to))
		var b1 := Vector3(b.x * (1.0 - to), h * to, b.y * (1.0 - to))
		for v in [a0, b0, a1, b0, b1, a1]:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()


func _scatter_boxes(outline: Array, count: int, near_m: Vector2, tall_m: Vector2, rng: RandomNumberGenerator) -> Array[Transform3D]:
	var poly := PackedVector2Array()
	for px: Vector2 in outline:
		poly.append(on_ground(px, 0.0))
	var lo := poly[0]
	var hi := poly[0]
	for q in poly:
		lo = lo.min(q)
		hi = hi.max(q)
	var out: Array[Transform3D] = []
	var tries := 0
	while out.size() < count and tries < count * 30:
		tries += 1
		var p := Vector2(rng.randf_range(lo.x, hi.x), rng.randf_range(lo.y, hi.y))
		if not Geometry2D.is_point_in_polygon(p, poly):
			continue
		var rv := _river_distance(p)
		if rv.x < rv.y + 12.0:
			continue
		var g := height(p.x, p.y)
		if g > 6.0:
			continue
		var w := rng.randf_range(near_m.x, near_m.y)
		var d := rng.randf_range(near_m.x, near_m.y)
		var t := rng.randf_range(tall_m.x, tall_m.y)
		var basis := Basis(Vector3.UP, rng.randf() * 0.25).scaled(Vector3(w, t, d))
		if not painted(p):
			out.append(Transform3D(basis, Vector3(p.x, g + t * 0.5 - 0.3, p.y)))
	return out


func _multimesh(mesh: Mesh, xforms: Array[Transform3D], mat: Material, name_: String) -> void:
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


func _build_towns() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	var houses: Array[Transform3D] = []
	houses.append_array(_scatter_boxes(P_NEAR_TOWN, 700, Vector2(5.0, 12.0), Vector2(3.0, 8.0), rng))
	houses.append_array(_scatter_boxes(P_FAR_BANK_TOWN, 500, Vector2(6.0, 14.0), Vector2(3.0, 9.0), rng))
	houses.append_array(_scatter_boxes(P_FAR_TOWN, 500, Vector2(8.0, 18.0), Vector2(4.0, 10.0), rng))
	_multimesh(box, houses, grey(0.62), "Houses")


func _build_palms() -> void:
	# A grey palm: a trunk and a flat crown, made once and drawn many times.
	var st := SurfaceTool.new()
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.22
	trunk.bottom_radius = 0.35
	trunk.height = 11.0
	trunk.radial_segments = 6
	var crown := SphereMesh.new()
	crown.radius = 3.4
	crown.height = 2.2
	crown.radial_segments = 8
	crown.rings = 4
	st.append_from(trunk, 0, Transform3D(Basis(), Vector3(0, 5.5, 0)))
	st.append_from(crown, 0, Transform3D(Basis(), Vector3(0, 11.2, 0)))
	var palm := st.commit()

	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	var xforms: Array[Transform3D] = []
	for i in range(1, river.size() - 2):
		var a := river[i]
		var b := river[i + 1]
		var len := a.distance_to(b)
		var dir := (b - a) / maxf(len, 0.001)
		var side := Vector2(-dir.y, dir.x)
		var steps := int(len / 9.0)
		for k in steps:
			var t := float(k) / steps
			var c := a.lerp(b, t)
			var half := lerpf(river_w[i], river_w[i + 1], t) * 0.5
			for sgn in [-1.0, 1.0]:
				if rng.randf() > 0.55:
					continue
				var p: Vector2 = c + side * sgn * (half + rng.randf_range(6.0, 110.0)) + dir * rng.randf_range(-5.0, 5.0)
				if _river_distance(p).x < _river_distance(p).y + 4.0:
					continue
				var g := height(p.x, p.y)
				if g > 5.0:
					continue
				var s := rng.randf_range(0.8, 1.25)
				var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s))
				basis = Basis(Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized(), rng.randf_range(0.0, 0.12)) * basis
				if not painted(p):
					xforms.append(Transform3D(basis, Vector3(p.x, g - 0.2, p.y)))
	_multimesh(palm, xforms, grey(0.42), "Palms")


func _build_boats() -> void:
	var st := SurfaceTool.new()
	var hull := BoxMesh.new()
	hull.size = Vector3(2.4, 0.9, 10.0)
	var mast := CylinderMesh.new()
	mast.top_radius = 0.08
	mast.bottom_radius = 0.1
	mast.height = 9.0
	var sail := PrismMesh.new()
	sail.size = Vector3(0.1, 7.0, 6.0)
	st.append_from(hull, 0, Transform3D(Basis(), Vector3(0, 0.3, 0)))
	st.append_from(mast, 0, Transform3D(Basis(), Vector3(0, 5.0, 0)))
	st.append_from(sail, 0, Transform3D(Basis(), Vector3(0, 5.5, 1.2)))
	var boat := st.commit()
	var xforms: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for px: Vector2 in P_BOATS:
		var p := on_ground(px, WATER_Y)
		if not painted(p):
			xforms.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(p.x, WATER_Y, p.y)))
	_multimesh(boat, xforms, grey(0.55), "Boats")


func _build_environment() -> void:
	## The light of take A (job 12): the sun just up, behind the pyramid's
	## right shoulder, the air full of dust. The land itself stays grey.
	var noise_tex := NoiseTexture2D.new()
	noise_tex.width = 1024
	noise_tex.height = 1024
	noise_tex.seamless = true
	noise_tex.generate_mipmaps = true
	var cn := FastNoiseLite.new()
	cn.seed = 11
	cn.frequency = 0.006
	cn.fractal_octaves = 5
	noise_tex.noise = cn
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/first_light_sky.gdshader")
	sky_mat.set_shader_parameter("sun_dir", sun_dir)
	sky_mat.set_shader_parameter("cloud_noise", noise_tex)
	sky_mat.set_shader_parameter("energy", SKY_ENERGY)
	if matte:
		sky_mat.set_shader_parameter("plate", plate)
		sky_mat.set_shader_parameter("plate_on", 1.0)
		sky_mat.set_shader_parameter("key_inv", key_basis().inverse())
		sky_mat.set_shader_parameter("focal", FOCAL)
		sky_mat.set_shader_parameter("plate_size", PLATE_SIZE)
		sky_mat.set_shader_parameter("plate_exposure", EXPOSURE)
		sky_mat.set_shader_parameter("plate_white", 6.0)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_256

	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = AMBIENT
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = EXPOSURE
	env.tonemap_white = 6.0

	# Distance haze: far things take the colour of the sky behind them, warm
	# towards the sun, mauve away from it.
	env.fog_enabled = true
	env.fog_light_color = Color(0.52, 0.42, 0.42)
	env.fog_light_energy = 1.0
	env.fog_density = 0.00015
	env.fog_sun_scatter = 0.07
	env.fog_aerial_perspective = 0.65
	env.fog_sky_affect = 0.0
	env.fog_height = 40.0
	env.fog_height_density = 0.004

	# Dust in the near air, lit by the sun, which the pyramid and the rock
	# cut into shafts.
	env.volumetric_fog_density = 0.0003
	env.volumetric_fog_albedo = Color(0.95, 0.82, 0.68)
	env.volumetric_fog_anisotropy = 0.5
	env.volumetric_fog_length = 900.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_ambient_inject = 0.15
	env.volumetric_fog_sky_affect = 0.0

	env.glow_intensity = 0.35
	env.glow_strength = 1.0
	env.glow_bloom = 0.02
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = 1.2
	env.set_glow_level(1, 0.3)
	env.set_glow_level(2, 0.8)
	env.set_glow_level(3, 0.6)
	env.set_glow_level(4, 0.25)
	env.set_glow_level(5, 0.0)

	env.ssao_radius = 2.0
	env.ssao_intensity = 1.5

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	# The light comes from the sun's place in the picture, lifted a little:
	# a painter's cheat, so the plain is lit and not only grazed.
	var light_dir := Vector3(sun_dir.x, 0.0, sun_dir.z).normalized()
	light_dir.y = tan(asin(sun_dir.y) + deg_to_rad(LIGHT_LIFT))
	sun.look_at_from_position(Vector3.ZERO, -light_dir.normalized(), Vector3.UP)
	sun.light_energy = SUN_ENERGY
	sun.light_color = Color(1.0, 0.8, 0.6)
	sun.light_volumetric_fog_energy = 1.0
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 6000.0
	sun.directional_shadow_split_1 = 0.01
	sun.directional_shadow_split_2 = 0.05
	sun.directional_shadow_split_3 = 0.25
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = 0.1
	sun.shadow_normal_bias = 3.0
	add_child(sun)
	apply_parts()


func apply_parts() -> void:
	## Turns each part of the light on or off, to see what each one costs.
	env.fog_enabled = parts.haze
	env.volumetric_fog_enabled = parts.dust
	env.glow_enabled = parts.glow
	env.ssao_enabled = parts.ssao
	sun.shadow_enabled = parts.shadows


# ---------------------------------------------------------------- playing it

func start(view: bool) -> void:
	player = Player.new()
	player.name = "Player"
	add_child(player)
	player.world_radius = TERRAIN_HALF * 0.8
	player.setup(self, moses_at, pyramid_at)
	player.cam.far = 16000.0
	if view:
		player.frozen = true
		view_cam = make_view_camera()
		add_child(view_cam)
		view_cam.make_current()


func make_view_camera() -> Camera3D:
	## The camera of the key picture.
	var c := Camera3D.new()
	c.position = eye
	c.rotation = Vector3(deg_to_rad(PITCH), 0.0, 0.0)
	c.fov = rad_to_deg(2.0 * atan(PIC.y * 0.5 / FOCAL))
	c.near = 0.1
	c.far = 16000.0
	return c


func report() -> String:
	## The sizes and distances that make the picture, in words.
	var walk := 0.0
	for i in route.size() - 1:
		walk += route[i].distance_to(route[i + 1])
	var lines := [
		"pyramid: %.0f m high, %.0f m along each side, turned %.0f degrees, missing the picture by %.1f pixels" % [pyramid_h, pyramid_side, rad_to_deg(pyramid_turn), pyramid_fit_px],
		"pyramid: its middle %.0f m from the eye, on a plateau %.0f m above the river plain" % [pyramid_at.length(), plateau_h],
		"the eye: %.1f m above the rock, the rock %.0f m above the river plain" % [EYE, LEDGE],
		"Moses: %.1f m in front of the eye" % moses_at.length(),
		"the river where it is broad: %.0f m from the eye" % river[river.size() - 2].length(),
		"the ford: %.0f m from the eye" % ford.length(),
		"the way from Moses to the foot of the pyramid: %.0f m; %.1f minutes walking, %.1f running" % [walk, walk / 3.0 / 60.0, walk / 5.6 / 60.0],
		"the sun: %.1f degrees above the horizon" % rad_to_deg(asin(sun_dir.y)),
	]
	return "\n".join(lines)


func _camera_at(from: Vector3, to: Vector3, fov: float = 50.0) -> Camera3D:
	var c := Camera3D.new()
	c.fov = fov
	c.near = 0.1
	c.far = 16000.0
	add_child(c)
	c.look_at_from_position(from, to, Vector3.UP)
	return c


func take_pictures(dir: String) -> void:
	## Saves the picture's view and a few others, and the numbers, then returns.
	DirAccess.make_dir_recursive_absolute(dir)
	var py := Vector3(pyramid_at.x, plateau_h, pyramid_at.y)
	var foot := route[route.size() - 1]
	var foot3 := Vector3(foot.x, ground_height(foot.x, foot.y) + 1.7, foot.y)
	var ford3 := Vector3(ford.x, ground_height(ford.x, ford.y) + 1.7, ford.y)
	var mid := (Vector2(eye.x, eye.z) + pyramid_at) * 0.5
	var above := Camera3D.new()
	above.projection = Camera3D.PROJECTION_ORTHOGONAL
	above.size = pyramid_at.length() * 1.9
	above.far = 20000.0
	add_child(above)
	above.look_at_from_position(Vector3(mid.x, 6000.0, mid.y), Vector3(mid.x, 0.0, mid.y), Vector3.FORWARD)
	var shots := [
		["1_the_picture", view_cam if view_cam else make_view_camera()],
		["2_behind_moses", player.cam],
		["3_at_the_ford", _camera_at(ford3, py + Vector3(0, pyramid_h * 0.4, 0))],
		["4_at_the_foot", _camera_at(foot3, py + Vector3(0, pyramid_h * 0.55, 0), 70.0)],
		["5_back_to_the_rock", _camera_at(ford3, Vector3(eye.x, LEDGE, eye.z))],
		["6_from_above", above],
	]
	for shot in shots:
		var cam: Camera3D = shot[1]
		if not cam.is_inside_tree():
			add_child(cam)
		cam.make_current()
		if shot[0] == "6_from_above":
			# A map: a high light from one side, so the relief shows, and no haze.
			env.fog_enabled = false
			env.volumetric_fog_enabled = false
			sun.rotation = Vector3(-PI * 0.3, PI * 0.75, 0.0)
			sun.light_color = Color.WHITE
			sun.light_energy = 1.2
		for i in 30:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var path := dir.path_join("%s.png" % shot[0])
		get_viewport().get_texture().get_image().save_png(path)
		print("saved ", path)
	var f := FileAccess.open(dir.path_join("numbers.txt"), FileAccess.WRITE)
	f.store_string(report() + "\n")


func measure_cost() -> String:
	## How long a frame of the picture's view takes, with each part of the
	## light on and off: the average of 240 frames, after 60 to settle, with
	## vsync off so the clock measures the work.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var all := parts.duplicate()
	var cases := [["everything", {}]]
	for k in all.keys():
		cases.append(["without " + k, {k: false}])
	cases.append(["none of them", {"shadows": false, "haze": false, "dust": false, "glow": false, "ssao": false}])
	var lines: Array[String] = []
	var size := DisplayServer.window_get_size()
	lines.append("Time per frame at %dx%d, the picture's view, on %s:" % [size.x, size.y, RenderingServer.get_video_adapter_name()])
	for c in cases:
		parts = all.duplicate()
		for k in c[1]:
			parts[k] = c[1][k]
		apply_parts()
		for i in 60:
			await RenderingServer.frame_post_draw
		var t0 := Time.get_ticks_usec()
		for i in 240:
			await RenderingServer.frame_post_draw
		var ms := (Time.get_ticks_usec() - t0) / 240.0 / 1000.0
		lines.append("  %-20s %6.2f ms  (%3.0f frames a second)" % [c[0], ms, 1000.0 / ms])
	parts = all
	apply_parts()
	return "\n".join(lines)
