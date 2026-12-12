extends Node
## First light over the town (job 30): one version of the town's light.
##
## The milestone's hour (decision records 15 and 24). The town lies east of the
## pyramids, so the sun rises behind the player. The streets are still in cool
## shadow, the tops of the walls catch the first gold, and above the roofs the
## east faces of the pyramids blaze. The town itself stays grey.
##
## Chosen with --light=first (the default). Job 29's plain light is
## --light=plain. Another version can be added as light_NAME.gd beside this
## one, with the same few functions, and chosen with --light=NAME, so versions
## can be shown side by side.
##
## How the shade in the streets is lit is chosen with --bounce=NAME:
##   none     the sky alone
##   ssil     screen-space indirect light: light bounced off what is on screen (the default)
##   sdfgi    Godot's signed-distance-field global illumination
##   voxelgi  a VoxelGI over the town, baked when the place is built
##   fill     a cheat: a second, soft light from above, with no shadows

const SKY_SHADER := "res://shaders/town_first_light_sky.gdshader"
const SUN_AZ := 108.0          # degrees from north: job 25, early February
const SUN_UP := 4.0            # degrees: about 20 minutes after sunrise
const SUN_ENERGY := 2.3
const SUN_COLOUR := Color(1.0, 0.74, 0.5)
const SKY_ENERGY := 0.85
const AMBIENT := 0.9
const SKY_LIGHT := Color(0.46, 0.46, 0.55)   # what lights the shade, with the sky shader's own colours
const SKY_SHARE := 0.3                       # how much of it comes from the sky shader
const HAZE := 0.00034          # per metre: two fifths of the light lost at 1.5 km, more than half at 2.5 km
const BOUNCES := ["none", "ssil", "sdfgi", "voxelgi", "fill"]
const SHADOW_MAP := 4096       # pixels a side for the sun's shadow maps; the project's 8192 costs a weaker card too much

var place: Node3D
var env: Environment
var sun: DirectionalLight3D
var sun_dir := Vector3.ZERO
var sky_mat: ShaderMaterial
var fill: DirectionalLight3D
var voxel: VoxelGI
var voxel_ms := 0
var smoke: Array[GPUParticles3D] = []
var bounce := "ssil"
var parts := {"shadows": true, "haze": true, "dust": true, "glow": true, "ssao": true, "smoke": true}


func build(p: Node3D) -> void:
	place = p
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--bounce="):
			bounce = arg.substr(9)
	if bounce not in BOUNCES:
		push_error("--bounce must be one of %s" % ", ".join(BOUNCES))
		bounce = "ssil"
	var az := deg_to_rad(SUN_AZ)
	var up := deg_to_rad(SUN_UP)
	sun_dir = Vector3(sin(az) * cos(up), sin(up), -cos(az) * cos(up))
	_build_sky()
	_build_air()
	_build_sun()
	_build_smoke()
	set_bounce(bounce)
	apply_parts()


func describe() -> String:
	var s := "the light: first light (job 30), the sun at %.0f degrees, %.0f degrees up; the streets lit by %s" % [SUN_AZ, SUN_UP, bounce]
	if voxel:
		s += "; VoxelGI baked in %d ms, %s" % [voxel_ms, str(voxel.data.get_bounds()) if voxel.data else "no data"]
	return s


func _build_sky() -> void:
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
	sky_mat.shader = load(SKY_SHADER)
	sky_mat.set_shader_parameter("sun_dir", sun_dir)
	sky_mat.set_shader_parameter("cloud_noise", noise_tex)
	sky_mat.set_shader_parameter("energy", SKY_ENERGY)
	sky_mat.set_shader_parameter("cloud_cover", 0.3)
	sky_mat.set_shader_parameter("belt_strength", 0.5)
	sky_mat.set_shader_parameter("belt_top", 0.15)
	sky_mat.set_shader_parameter("west_lift", 0.25)
	# The sun is up, so the sky overhead is a deep blue now, not night.
	sky_mat.set_shader_parameter("zenith_color", Color(0.08, 0.11, 0.23))
	sky_mat.set_shader_parameter("high_color", Color(0.15, 0.19, 0.32))
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	# The shade is lit by the sky, so the streets are cool. The sky shader is
	# painted night blue overhead, as take A is, but twenty minutes after sunrise
	# the real sky is bright: most of the light in the shade is a plain cool
	# blue-grey, and a third comes from the painted sky.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = SKY_LIGHT
	env.ambient_light_sky_contribution = SKY_SHARE
	env.ambient_light_energy = AMBIENT
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func _build_air() -> void:
	# Haze: by 1 to 2.5 km the air has taken a third to a half of the light, so
	# the pyramids sit back in it. It takes the colour of the sky behind each
	# thing, pink to the west, and is lit warm towards the sun.
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.78, 0.68, 0.64)
	env.fog_light_energy = 1.0
	env.fog_density = HAZE
	env.fog_sun_scatter = 0.12
	env.fog_aerial_perspective = 0.3
	env.fog_sky_affect = 0.0
	# A little more low over the fields, in the cold of the morning.
	env.fog_height = 19.0
	env.fog_height_density = 0.012
	# Dust in the near air, lit where the sun reaches it, above the roofs.
	env.volumetric_fog_density = 0.0012
	env.volumetric_fog_albedo = Color(0.95, 0.85, 0.75)
	env.volumetric_fog_anisotropy = 0.6
	env.volumetric_fog_length = 300.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_ambient_inject = 0.1
	env.volumetric_fog_sky_affect = 0.0
	# Bloom on the sun-struck faces.
	env.glow_intensity = 0.45
	env.glow_strength = 1.0
	env.glow_bloom = 0.02
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = 1.0
	env.set_glow_level(1, 0.3)
	env.set_glow_level(2, 0.8)
	env.set_glow_level(3, 0.6)
	env.set_glow_level(4, 0.25)
	env.ssao_radius = 1.5
	env.ssao_intensity = 1.6


func _build_sun() -> void:
	RenderingServer.directional_shadow_atlas_set_size(SHADOW_MAP, true)
	# Soften the edges with a medium filter, not the project's ultra: half the cost on every pixel.
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.look_at_from_position(Vector3.ZERO, -sun_dir, Vector3.UP)
	sun.light_energy = SUN_ENERGY
	sun.light_color = SUN_COLOUR
	sun.light_volumetric_fog_energy = 1.0
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 2600.0
	sun.directional_shadow_split_1 = 0.012
	sun.directional_shadow_split_2 = 0.05
	sun.directional_shadow_split_3 = 0.22
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = 0.08
	sun.shadow_normal_bias = 2.0
	add_child(sun)


func _build_smoke() -> void:
	## Smoke from the shared ovens and the potters' kilns: it rises out of the
	## shade of the street and turns gold where it climbs into the sun.
	var puff := GradientTexture2D.new()
	puff.fill = GradientTexture2D.FILL_RADIAL
	puff.fill_from = Vector2(0.5, 0.5)
	puff.fill_to = Vector2(1.0, 0.5)
	puff.width = 64
	puff.height = 64
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.8), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
	puff.gradient = g
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = puff
	mat.albedo_color = Color(0.78, 0.76, 0.74)
	mat.roughness = 1.0
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var quad := QuadMesh.new()
	quad.size = Vector2(3.2, 3.2)
	quad.material = mat
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.12, 0.6, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.08), Color(1, 1, 1, 0)])
	var fade_tex := GradientTexture1D.new()
	fade_tex.gradient = fade
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.35))
	grow.add_point(Vector2(1.0, 1.0))
	var grow_tex := CurveTexture.new()
	grow_tex.curve = grow
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.4
	pm.direction = Vector3.UP
	pm.spread = 14.0
	pm.initial_velocity_min = 0.45
	pm.initial_velocity_max = 0.8
	# A breath of north wind, as on most mornings: the smoke leans south as it climbs.
	pm.gravity = Vector3(-0.05, 0.05, 0.12)
	pm.damping_min = 0.02
	pm.damping_max = 0.05
	pm.scale_min = 0.8
	pm.scale_max = 1.3
	pm.scale_curve = grow_tex
	pm.color_ramp = fade_tex
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	for t: Dictionary in place.plan.things:
		if t.what not in ["Shared bread oven", "Potter's kiln"]:
			continue
		var w: Vector2 = place.to_world(t.a, t.b)
		var ps := GPUParticles3D.new()
		ps.name = "Smoke"
		ps.amount = 140 if t.what == "Shared bread oven" else 180
		ps.lifetime = 18.0
		ps.preprocess = 18.0
		ps.fixed_fps = 30
		ps.process_material = pm
		ps.draw_pass_1 = quad
		ps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ps.visibility_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 40, 40))
		ps.position = Vector3(w.x, place.terrain(w.x, w.y) + 1.0, -w.y)
		add_child(ps)
		smoke.append(ps)


func set_bounce(name: String) -> void:
	bounce = name
	env.ssil_enabled = name == "ssil"
	env.ssil_radius = 6.0
	env.ssil_intensity = 1.6
	env.ssil_sharpness = 0.9
	env.ssil_normal_rejection = 1.0
	env.sdfgi_enabled = name == "sdfgi"
	env.sdfgi_use_occlusion = true
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = 0.25
	env.sdfgi_bounce_feedback = 0.5
	env.sdfgi_energy = 1.0
	if name == "voxelgi" and voxel == null:
		_bake_voxels()
	if voxel:
		voxel.visible = name == "voxelgi"
	if name == "fill" and fill == null:
		# The cheat: what the sunlit wall tops and roofs throw down into the street,
		# as one soft warm light from high up on the far side of the sun.
		fill = DirectionalLight3D.new()
		fill.name = "Bounce"
		var az := deg_to_rad(SUN_AZ + 180.0)
		var up := deg_to_rad(55.0)
		var from := Vector3(sin(az) * cos(up), sin(up), -cos(az) * cos(up))
		fill.look_at_from_position(Vector3.ZERO, -from, Vector3.UP)
		fill.light_color = Color(1.0, 0.78, 0.6)
		fill.light_energy = 0.35
		fill.light_specular = 0.0
		fill.shadow_enabled = false
		add_child(fill)
	if fill:
		fill.visible = name == "fill"


func _bake_voxels() -> void:
	var t0 := Time.get_ticks_msec()
	voxel = VoxelGI.new()
	voxel.name = "TownGI"
	voxel.subdiv = VoxelGI.SUBDIV_512
	voxel.size = Vector3(360.0, 30.0, 200.0)
	var c: Vector3 = place.l3(-18.0, 0.0, place.street + 6.0)
	voxel.transform = Transform3D(place.town_basis(), c)
	add_child(voxel)
	# VoxelGI bakes ordinary meshes only, and the houses are MultiMeshes: give it
	# one mesh of all the boxes while it bakes, then take that away.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var box := BoxMesh.new()
	for child in place.get_children():
		if child is MultiMeshInstance3D and child.name in ["Houses", "Parapets", "Walls", "Stair"]:
			var mm: MultiMesh = child.multimesh
			for i in mm.instance_count:
				st.append_from(box, 0, mm.get_instance_transform(i))
	var stand_in := MeshInstance3D.new()
	stand_in.mesh = st.commit()
	stand_in.material_override = place.grey(0.6)
	place.add_child(stand_in)
	voxel.bake()
	stand_in.queue_free()
	voxel_ms = Time.get_ticks_msec() - t0


func apply_parts() -> void:
	sun.shadow_enabled = parts.shadows
	env.fog_enabled = parts.haze
	env.volumetric_fog_enabled = parts.dust
	env.glow_enabled = parts.glow
	env.ssao_enabled = parts.ssao
	for s in smoke:
		s.visible = parts.smoke
