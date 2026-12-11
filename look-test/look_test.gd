extends Node3D
## Look test for Project Moses: the burning bush at dusk on Horeb.
##
## The whole scene is built in code so that it is plain text end to end:
## terrain, rocks, the bush, the fire, the sky and the lighting.
##
## Run with the window:      godot --path look-test
## Save screenshots and quit: godot --path look-test -- --shots=/some/folder
## Keys: 1, 2, 3 pick a camera view. Space toggles the slow camera drift. Esc quits.

const SUN_DIR := Vector3(0.55, -0.04, -0.83)
const TERRAIN_HALF := 450.0
const TERRAIN_N := 320

var noise_big := FastNoiseLite.new()
var noise_ridge := FastNoiseLite.new()
var noise_detail := FastNoiseLite.new()
var flicker := FastNoiseLite.new()

var shelf_h := 0.0
var bush_pos := Vector3.ZERO
var terrain_mat: ShaderMaterial
var cam: Camera3D
var fire_light: OmniLight3D
var fire_origin := Vector3.ZERO
var fire_base_energy := 7.0
var leaf_xforms: Array[Transform3D] = []

var time := 0.0
var views: Array[Dictionary] = []
var view_idx := 0
var drift := true
var shot_dir := ""


func _ready() -> void:
	_setup_noise()
	_build_environment()
	_build_terrain()
	_build_rocks()
	_build_bush()
	_build_fire()
	_build_figure()
	_build_camera()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shot_dir = a.substr(8)
	if shot_dir != "":
		drift = false
		_run_shots()


# ---------------------------------------------------------------- noise

func _setup_noise() -> void:
	noise_big.seed = 7
	noise_big.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise_big.frequency = 0.004
	noise_big.fractal_octaves = 4

	noise_ridge.seed = 21
	noise_ridge.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise_ridge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	noise_ridge.frequency = 0.011
	noise_ridge.fractal_octaves = 4

	noise_detail.seed = 33
	noise_detail.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise_detail.frequency = 0.09
	noise_detail.fractal_octaves = 3

	flicker.seed = 5
	flicker.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	flicker.frequency = 0.01

	shelf_h = _base_height(0.0, 0.0)
	bush_pos = Vector3(0.0, height(0.0, 0.0), 0.0)


func _noise_tex(s: int, freq: float, octaves: int, as_normal: bool, size: int = 512) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.seed = s
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_octaves = octaves
	var t := NoiseTexture2D.new()
	t.width = size
	t.height = size
	t.seamless = true
	t.generate_mipmaps = true
	t.as_normal_map = as_normal
	t.bump_strength = 8.0
	t.noise = n
	return t


# ---------------------------------------------------------------- terrain shape

func _base_height(x: float, z: float) -> float:
	# The mountain, behind the bush and a little to the left.
	var rp := sqrt(pow(x + 70.0, 2.0) + pow(z + 320.0, 2.0))
	var peak := 150.0 * exp(-pow(rp / 120.0, 1.4))
	peak *= 1.0 + 0.12 * noise_ridge.get_noise_2d(x * 0.5, z * 0.5)
	# A lower shoulder on the left that frames the middle distance.
	var rs := sqrt(pow(x + 170.0, 2.0) + pow(z + 90.0, 2.0))
	var shoulder := 42.0 * exp(-pow(rs / 95.0, 1.6))
	# A far ring of hills so the horizon is a ridge line, not an edge.
	var d := sqrt(x * x + z * z)
	var ring := 50.0 * smoothstep(250.0, 440.0, d) * (0.7 + 0.6 * noise_big.get_noise_2d(x * 2.0 + 500.0, z * 2.0))
	# The land falls away to the right into a valley.
	var fall := -0.07 * x - 0.02 * z
	var big := noise_big.get_noise_2d(x, z) * 14.0
	var mount := clampf((peak + shoulder + ring) / 50.0, 0.0, 1.6)
	var ridged := noise_ridge.get_noise_2d(x, z) * 14.0 * (0.15 + mount)
	return peak + shoulder + ring + fall + big + ridged


func height(x: float, z: float) -> float:
	var h := _base_height(x, z)
	# A nearly level shelf around the bush.
	var d := sqrt(x * x + z * z)
	var flat := 1.0 - smoothstep(14.0, 60.0, d)
	var shelf := shelf_h + noise_big.get_noise_2d(x * 6.0, z * 6.0) * 0.5
	h = lerpf(h, shelf, flat)
	return h + noise_detail.get_noise_2d(x, z) * 0.3


func _warp(u: float) -> float:
	# Grid lines are dense near the bush and sparse far away.
	return TERRAIN_HALF * (0.12 * u + 0.88 * u * u * u)


func _build_terrain() -> void:
	var n := TERRAIN_N
	var side := n + 1
	var xs := PackedFloat32Array()
	xs.resize(side)
	for i in side:
		xs[i] = _warp(float(i) / n * 2.0 - 1.0)

	var heights := PackedFloat32Array()
	heights.resize(side * side)
	for j in side:
		for i in side:
			heights[j * side + i] = height(xs[i], xs[j])

	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var tangents := PackedFloat32Array()
	verts.resize(side * side)
	normals.resize(side * side)
	uvs.resize(side * side)
	tangents.resize(side * side * 4)
	for j in side:
		var j0 := maxi(j - 1, 0)
		var j1 := mini(j + 1, n)
		for i in side:
			var i0 := maxi(i - 1, 0)
			var i1 := mini(i + 1, n)
			var k := j * side + i
			var dhdx := (heights[j * side + i1] - heights[j * side + i0]) / (xs[i1] - xs[i0])
			var dhdz := (heights[j1 * side + i] - heights[j0 * side + i]) / (xs[j1] - xs[j0])
			var nrm := Vector3(-dhdx, 1.0, -dhdz).normalized()
			var tan := (Vector3.RIGHT - nrm * nrm.x).normalized()
			verts[k] = Vector3(xs[i], heights[k], xs[j])
			normals[k] = nrm
			uvs[k] = Vector2(xs[i], xs[j]) * 0.1
			tangents[k * 4] = tan.x
			tangents[k * 4 + 1] = tan.y
			tangents[k * 4 + 2] = tan.z
			tangents[k * 4 + 3] = 1.0

	var idx := PackedInt32Array()
	idx.resize(n * n * 6)
	var q := 0
	for j in n:
		for i in n:
			var a := j * side + i
			var b := a + 1
			var c := a + side
			var d := c + 1
			idx[q] = a
			idx[q + 1] = b
			idx[q + 2] = c
			idx[q + 3] = b
			idx[q + 4] = d
			idx[q + 5] = c
			q += 6

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	terrain_mat = ShaderMaterial.new()
	terrain_mat.shader = load("res://shaders/terrain.gdshader")
	terrain_mat.set_shader_parameter("noise_tex", _noise_tex(101, 0.012, 5, false))
	terrain_mat.set_shader_parameter("normal_tex", _noise_tex(102, 0.02, 5, true))

	var mi := MeshInstance3D.new()
	mi.name = "Terrain"
	mi.mesh = mesh
	mi.material_override = terrain_mat
	add_child(mi)


# ---------------------------------------------------------------- rocks

func _make_rock_mesh(s: int) -> ArrayMesh:
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 20
	sphere.rings = 10
	var arr := sphere.get_mesh_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n := FastNoiseLite.new()
	n.seed = s
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = 1.0
	for i in verts.size():
		var dir := verts[i].normalized()
		var k := 1.0 + n.get_noise_3dv(dir * 1.2) * 0.5 + n.get_noise_3dv(dir * 3.7 + Vector3(9.0, 0.0, 0.0)) * 0.14
		var v := dir * k
		v.y *= 0.72
		verts[i] = v
	arr[Mesh.ARRAY_VERTEX] = verts
	var st := SurfaceTool.new()
	st.create_from_arrays(arr)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _rock_xform(rng: RandomNumberGenerator, x: float, z: float, s: float, sink: float = 0.25) -> Transform3D:
	var b := Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU))
	b = b.scaled(Vector3(s, s * rng.randf_range(0.65, 1.0), s))
	return Transform3D(b, Vector3(x, height(x, z) - s * sink, z))


func _add_multimesh(mesh: Mesh, xforms: Array[Transform3D], mat: Material, shadows: bool = true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _build_rocks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for variant in 3:
		var mesh := _make_rock_mesh(20 + variant)
		var xf: Array[Transform3D] = []
		# Scattered rocks, more of them small, larger ones far out.
		for i in 260:
			var r := 2.6 + pow(rng.randf(), 1.6) * 95.0
			var a := rng.randf() * TAU
			var s := 0.08 + pow(rng.randf(), 4.0) * 1.3
			if r > 40.0:
				s *= 2.4
			var rx := cos(a) * r
			var rz := sin(a) * r
			# Keep the ground by the bush and the camera's line of sight clear.
			if s > 0.12 and (r < 7.0 or (absf(rx - 2.5) < 4.0 and rz > 0.0 and rz < 32.0)):
				s = rng.randf_range(0.04, 0.11)
			xf.append(_rock_xform(rng, rx, rz, s))
		# Pebbles close to the bush and the camera.
		for i in 420:
			var r := 0.9 + pow(rng.randf(), 1.3) * 26.0
			var a := rng.randf() * TAU
			xf.append(_rock_xform(rng, cos(a) * r, sin(a) * r, rng.randf_range(0.02, 0.075), 0.1))
		_add_multimesh(mesh, xf, terrain_mat)

	# A few placed boulders for composition.
	var placed: Array[Transform3D] = []
	placed.append(_rock_xform(rng, -3.4, -2.2, 1.9))
	placed.append(_rock_xform(rng, 3.9, -1.3, 1.15))
	placed.append(_rock_xform(rng, -5.5, 1.5, 0.8))
	placed.append(_rock_xform(rng, 6.5, -6.0, 2.6))
	placed.append(_rock_xform(rng, -9.0, -8.0, 3.2))
	_add_multimesh(_make_rock_mesh(40), placed, terrain_mat)


# ---------------------------------------------------------------- the bush

func _ring(center: Vector3, dir: Vector3, radius: float, sides: int) -> PackedVector3Array:
	var up := Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT
	var a := dir.cross(up).normalized()
	var b := dir.cross(a).normalized()
	var out := PackedVector3Array()
	for i in sides:
		var ang := TAU * i / sides
		out.append(center + (a * cos(ang) + b * sin(ang)) * radius)
	return out


func _tube(st: SurfaceTool, r0: PackedVector3Array, r1: PackedVector3Array) -> void:
	var n := r0.size()
	for i in n:
		var j := (i + 1) % n
		st.add_vertex(r0[i])
		st.add_vertex(r1[i])
		st.add_vertex(r0[j])
		st.add_vertex(r0[j])
		st.add_vertex(r1[i])
		st.add_vertex(r1[j])


func _add_leaves(rng: RandomNumberGenerator, p: Vector3, count: int) -> void:
	for i in count:
		var off := Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.6, 1.0), rng.randf_range(-1.0, 1.0)) * 0.07
		var b := Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU))
		b = b.scaled(Vector3.ONE * rng.randf_range(0.7, 1.4))
		leaf_xforms.append(Transform3D(b, p + off))


func _branch(st: SurfaceTool, rng: RandomNumberGenerator, start: Vector3, dir: Vector3, length: float, radius: float, depth: int) -> void:
	var segs := 4
	var p := start
	var d := dir
	var ring0 := _ring(p, d, radius, 5)
	for s in segs:
		var rr := radius * lerpf(1.0, 0.68, float(s + 1) / segs)
		var bend := Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.3, 0.6), rng.randf_range(-1.0, 1.0))
		d = (d + bend * 0.3).normalized()
		p += d * (length / segs)
		var ring1 := _ring(p, d, rr, 5)
		_tube(st, ring0, ring1)
		ring0 = ring1
		if depth >= 2:
			_add_leaves(rng, p, 2 + depth * 2)
	if depth < 4:
		var kids := rng.randi_range(2, 3)
		for k in kids:
			var axis := d.cross(Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)))
			if axis.length() < 0.01:
				axis = Vector3.RIGHT
			var nd := d.rotated(axis.normalized(), deg_to_rad(rng.randf_range(22.0, 52.0)))
			nd = (nd + Vector3.UP * 0.25).normalized()
			_branch(st, rng, p, nd, length * rng.randf_range(0.62, 0.8), radius * 0.66, depth + 1)
	else:
		_add_leaves(rng, p, 12)


func _build_bush() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stems := 7
	for i in stems:
		var ang := TAU * i / stems + rng.randf_range(-0.3, 0.3)
		var dir := Vector3(cos(ang) * 0.6, 1.0, sin(ang) * 0.6).normalized()
		var base := bush_pos + Vector3(cos(ang) * 0.07, -0.05, sin(ang) * 0.07)
		_branch(st, rng, base, dir, rng.randf_range(0.5, 0.75), 0.036, 0)
	st.generate_normals()

	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.2, 0.15, 0.1)
	bark.roughness = 0.9
	bark.cull_mode = BaseMaterial3D.CULL_DISABLED

	var mi := MeshInstance3D.new()
	mi.name = "Bush"
	mi.mesh = st.commit()
	mi.material_override = bark
	add_child(mi)

	# Leaves: still green in the middle of the fire.
	var leaf_arrays := []
	leaf_arrays.resize(Mesh.ARRAY_MAX)
	leaf_arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.022, 0.0, 0.0), Vector3(0.0, 0.009, 0.004), Vector3(0.022, 0.0, 0.0), Vector3(0.0, -0.009, 0.004)])
	leaf_arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	leaf_arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var leaf := ArrayMesh.new()
	leaf.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, leaf_arrays)
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.13, 0.19, 0.06)
	leaf_mat.roughness = 0.7
	leaf_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaf_mat.backlight_enabled = true
	leaf_mat.backlight = Color(0.35, 0.42, 0.12)
	_add_multimesh(leaf, leaf_xforms, leaf_mat)


# ---------------------------------------------------------------- the fire

func _build_fire() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77

	# Tongues of flame.
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 1.0)
	quad.center_offset = Vector3(0.0, 0.5, 0.0)
	var flame_mat := ShaderMaterial.new()
	flame_mat.shader = load("res://shaders/flame.gdshader")
	flame_mat.set_shader_parameter("noise_tex", _noise_tex(201, 0.018, 4, false, 256))

	var count := 16
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = count
	for i in count:
		var r := sqrt(rng.randf()) * 0.75
		var a := rng.randf() * TAU
		var y := rng.randf_range(0.05, 0.9) * (1.0 - r * 0.5)
		var w := rng.randf_range(0.32, 0.62)
		var h := rng.randf_range(0.9, 1.9) * (1.0 - r * 0.4)
		var xf := Transform3D(Basis().scaled(Vector3(w, h, w)), bush_pos + Vector3(cos(a) * r, y, sin(a) * r))
		mm.set_instance_transform(i, xf)
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf_range(0.8, 1.3), 0.0, 0.0))
	var flames := MultiMeshInstance3D.new()
	flames.name = "Flames"
	flames.multimesh = mm
	flames.material_override = flame_mat
	flames.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flames.custom_aabb = AABB(bush_pos + Vector3(-3.0, -1.0, -3.0), Vector3(6.0, 6.0, 6.0))
	add_child(flames)

	# Embers rising on the evening wind.
	var dot_grad := Gradient.new()
	dot_grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	dot_grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	dot_grad.add_point(0.18, Color(1.0, 1.0, 1.0, 0.45))
	dot_grad.add_point(0.45, Color(1.0, 1.0, 1.0, 0.08))
	var dot := GradientTexture2D.new()
	dot.gradient = dot_grad
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.width = 32
	dot.height = 32

	var ember_mat := StandardMaterial3D.new()
	ember_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ember_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ember_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	ember_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	ember_mat.vertex_color_use_as_albedo = true
	ember_mat.albedo_color = Color(3.0, 1.9, 0.9)
	ember_mat.albedo_texture = dot
	var ember_quad := QuadMesh.new()
	ember_quad.size = Vector2(0.03, 0.03)
	ember_quad.material = ember_mat

	var ramp_grad := Gradient.new()
	ramp_grad.set_color(0, Color(1.0, 0.9, 0.6, 1.0))
	ramp_grad.set_color(1, Color(0.7, 0.12, 0.0, 0.0))
	ramp_grad.add_point(0.55, Color(1.0, 0.45, 0.12, 1.0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = ramp_grad

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.6
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 40.0
	pm.initial_velocity_min = 0.4
	pm.initial_velocity_max = 2.2
	pm.gravity = Vector3(0.18, 0.55, 0.05)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 1.2
	pm.turbulence_noise_scale = 2.5
	pm.turbulence_influence_min = 0.03
	pm.turbulence_influence_max = 0.14
	pm.scale_min = 0.4
	pm.scale_max = 1.3
	pm.color_ramp = ramp

	var embers := GPUParticles3D.new()
	embers.name = "Embers"
	embers.amount = 280
	embers.lifetime = 5.0
	embers.preprocess = 5.0
	embers.randomness = 1.0
	embers.process_material = pm
	embers.draw_pass_1 = ember_quad
	embers.position = bush_pos + Vector3(0.0, 0.8, 0.0)
	embers.visibility_aabb = AABB(Vector3(-10.0, -2.0, -10.0), Vector3(20.0, 24.0, 20.0))
	embers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(embers)

	# The fire as a light. It sits inside the bush, so the branches throw
	# long moving shadows out across the ground.
	fire_origin = bush_pos + Vector3(0.0, 0.85, 0.0)
	fire_light = OmniLight3D.new()
	fire_light.name = "FireLight"
	fire_light.position = fire_origin
	fire_light.light_color = Color(1.0, 0.56, 0.22)
	fire_light.light_energy = fire_base_energy
	fire_light.omni_range = 38.0
	fire_light.omni_attenuation = 1.4
	fire_light.shadow_enabled = true
	fire_light.light_size = 0.35
	fire_light.light_volumetric_fog_energy = 0.35
	add_child(fire_light)


# ---------------------------------------------------------------- the shepherd

func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, scl: Vector3 = Vector3.ONE, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	parent.add_child(mi)


func _build_figure() -> void:
	# A placeholder for scale and story: a robed shepherd seen from behind,
	# barefoot, his sandals set down beside him. No face is modelled.
	var root := Node3D.new()
	root.name = "Shepherd"
	var fx := -1.9
	var fz := 4.6
	root.position = Vector3(fx, height(fx, fz) - 0.02, fz)
	add_child(root)
	root.look_at(Vector3(bush_pos.x, root.position.y, bush_pos.z), Vector3.UP)

	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.3, 0.25, 0.2)
	cloth.roughness = 1.0
	var cloak := StandardMaterial3D.new()
	cloak.albedo_color = Color(0.23, 0.12, 0.09)
	cloak.roughness = 1.0
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.17, 0.12, 0.08)
	wood.roughness = 0.9

	var robe := CylinderMesh.new()
	robe.top_radius = 0.15
	robe.bottom_radius = 0.27
	robe.height = 1.36
	robe.radial_segments = 24
	_part(root, robe, cloth, Vector3(0.0, 0.68, 0.0), Vector3(1.0, 1.0, 0.8))

	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	_part(root, ball, cloak, Vector3(0.0, 1.36, 0.0), Vector3(0.48, 0.24, 0.32))
	_part(root, ball, cloth, Vector3(0.0, 1.59, 0.0), Vector3(0.21, 0.23, 0.22))
	# Head cloth, falling to the shoulders at the back.
	_part(root, ball, cloak, Vector3(0.0, 1.61, 0.02), Vector3(0.25, 0.25, 0.26))
	var drape := CylinderMesh.new()
	drape.top_radius = 0.12
	drape.bottom_radius = 0.19
	drape.height = 0.34
	_part(root, drape, cloak, Vector3(0.0, 1.42, 0.05), Vector3(1.0, 1.0, 0.7))
	# A cloak over the back.
	var back := CylinderMesh.new()
	back.top_radius = 0.2
	back.bottom_radius = 0.27
	back.height = 0.95
	_part(root, back, cloak, Vector3(0.0, 0.9, 0.05), Vector3(1.0, 1.0, 0.75))

	# The arm that holds the staff, and the staff.
	var arm := CapsuleMesh.new()
	arm.radius = 0.055
	arm.height = 0.55
	_part(root, arm, cloth, Vector3(0.25, 1.17, -0.07), Vector3.ONE, Vector3(25.0, 0.0, 22.0))
	var staff := CylinderMesh.new()
	staff.top_radius = 0.016
	staff.bottom_radius = 0.02
	staff.height = 1.9
	staff.radial_segments = 8
	_part(root, staff, wood, Vector3(0.36, 0.94, -0.16), Vector3.ONE, Vector3(-3.0, 0.0, -2.0))

	# Sandals, taken off.
	var sandal := BoxMesh.new()
	sandal.size = Vector3(0.095, 0.02, 0.25)
	_part(root, sandal, wood, Vector3(-0.42, 0.03, 0.12), Vector3.ONE, Vector3(0.0, 18.0, 0.0))
	_part(root, sandal, wood, Vector3(-0.55, 0.03, 0.02), Vector3.ONE, Vector3(0.0, -25.0, 0.0))


# ---------------------------------------------------------------- sky, light, air

func _build_environment() -> void:
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/sky.gdshader")
	sky_mat.set_shader_parameter("sun_dir", SUN_DIR)
	sky_mat.set_shader_parameter("cloud_noise", _noise_tex(11, 0.006, 5, false))
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_256

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.2
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 8.0
	env.tonemap_exposure = 1.25

	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_strength = 1.0
	env.glow_bloom = 0.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = 1.3
	env.set_glow_level(1, 0.5)
	env.set_glow_level(2, 1.0)
	env.set_glow_level(3, 0.7)
	env.set_glow_level(4, 0.4)
	env.set_glow_level(5, 0.0)

	env.sdfgi_enabled = true
	env.sdfgi_cascades = 6
	env.sdfgi_min_cell_size = 0.2
	env.sdfgi_use_occlusion = true
	env.sdfgi_bounce_feedback = 0.5
	env.sdfgi_energy = 1.0
	env.sdfgi_read_sky_light = true

	env.ssao_enabled = true
	env.ssao_radius = 1.5
	env.ssao_intensity = 2.0
	env.ssil_enabled = true

	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.004
	env.volumetric_fog_albedo = Color(0.6, 0.66, 0.85)
	env.volumetric_fog_anisotropy = 0.5
	env.volumetric_fog_length = 160.0
	env.volumetric_fog_gi_inject = 1.0
	env.volumetric_fog_ambient_inject = 0.3
	env.volumetric_fog_sky_affect = 0.0

	env.fog_enabled = true
	env.fog_light_color = Color(0.09, 0.1, 0.19)
	env.fog_light_energy = 1.0
	env.fog_sun_scatter = 0.12
	env.fog_density = 0.0012
	env.fog_aerial_perspective = 0.75
	env.fog_sky_affect = 0.0

	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 1.1

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	# The afterglow: a weak, warm light from where the sun went down.
	var glow := DirectionalLight3D.new()
	glow.name = "Afterglow"
	var toward_sun := Vector3(SUN_DIR.x, 0.07, SUN_DIR.z).normalized()
	glow.basis = Basis.looking_at(-toward_sun, Vector3.UP)
	glow.light_color = Color(1.0, 0.52, 0.3)
	glow.light_energy = 0.2
	glow.shadow_enabled = true
	glow.directional_shadow_max_distance = 400.0
	glow.light_volumetric_fog_energy = 0.12
	add_child(glow)

	# The last light of the sky: a faint, cool fill from above that gives
	# the mountain and the rocks their shape.
	var fill := DirectionalLight3D.new()
	fill.name = "SkyFill"
	fill.basis = Basis.looking_at(-Vector3(-0.5, 0.7, 0.5).normalized(), Vector3.UP)
	fill.light_color = Color(0.4, 0.55, 1.0)
	fill.light_energy = 0.3
	fill.shadow_enabled = true
	fill.directional_shadow_max_distance = 300.0
	fill.light_volumetric_fog_energy = 0.0
	add_child(fill)


# ---------------------------------------------------------------- camera

func _on_ground(x: float, z: float, above: float) -> Vector3:
	return Vector3(x, height(x, z) + above, z)


func _build_camera() -> void:
	# 0: the bush with the land behind it. 1: wide, the mountain over the bush. 2: close.
	views.append({"pos": _on_ground(2.8, 10.5, 1.05), "target": bush_pos + Vector3(-0.6, 1.9, 0.0), "fov": 42.0})
	views.append({"pos": _on_ground(4.0, 17.0, 1.0), "target": bush_pos + Vector3(-6.0, 11.0, -40.0), "fov": 52.0})
	views.append({"pos": _on_ground(1.3, 3.4, 0.9), "target": bush_pos + Vector3(0.0, 0.95, 0.0), "fov": 38.0})
	cam = Camera3D.new()
	cam.near = 0.05
	cam.far = 3000.0
	add_child(cam)
	cam.make_current()
	_apply_view(0)


func _apply_view(i: int) -> void:
	view_idx = i
	var v: Dictionary = views[i]
	var pos: Vector3 = v["pos"]
	var target: Vector3 = v["target"]
	var fov: float = v["fov"]
	cam.fov = fov
	cam.look_at_from_position(pos, target, Vector3.UP)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				_apply_view(0)
			KEY_2:
				_apply_view(1)
			KEY_3:
				_apply_view(2)
			KEY_SPACE:
				drift = not drift
			KEY_ESCAPE:
				get_tree().quit()


func _process(delta: float) -> void:
	time += delta

	# The fire breathes.
	var f := flicker.get_noise_1d(time * 400.0)
	var f2 := flicker.get_noise_1d(time * 1500.0 + 99.0)
	fire_light.light_energy = fire_base_energy * (1.0 + 0.18 * f + 0.08 * f2)
	var jx := flicker.get_noise_1d(time * 300.0 + 10.0)
	var jz := flicker.get_noise_1d(time * 300.0 + 50.0)
	fire_light.position = fire_origin + Vector3(jx, 0.0, jz) * 0.05

	if drift:
		var v: Dictionary = views[view_idx]
		var pos: Vector3 = v["pos"]
		var target: Vector3 = v["target"]
		var sway := Vector3(sin(time * 0.11) * 0.5, sin(time * 0.07) * 0.08, cos(time * 0.09) * 0.4)
		cam.look_at_from_position(pos + sway, target, Vector3.UP)


# ---------------------------------------------------------------- screenshots

func _run_shots() -> void:
	DirAccess.make_dir_recursive_absolute(shot_dir)
	for i in views.size():
		_apply_view(i)
		var frames := 240 if i == 0 else 90
		for f in frames:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var path := shot_dir.path_join("shot_%d.png" % i)
		img.save_png(path)
		print("saved ", path)
	get_tree().quit()
