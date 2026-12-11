# Look test for Project Moses in Unreal Engine: the burning bush at dusk on Horeb.
# Imports the shapes and textures exported from the Unity look test and builds
# the level entirely by script.
#
#   UnrealEditor-Cmd MosesLook.uproject -run=pythonscript -script=Scripts/build_scene.py -AllowCommandletRendering
import json
import math
import os

import unreal

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC_MESH = os.path.join(ROOT, "source_rh")
SRC_TEX = os.path.join(ROOT, "source")
GAME = "/Game/Moses"
LEVEL = GAME + "/LookTest"
REIMPORT = os.environ.get("MOSES_REIMPORT", "0") == "1"

scene = json.load(open(os.path.join(SRC_TEX, "scene.json")))
tools = unreal.AssetToolsHelpers.get_asset_tools()
eal = unreal.EditorAssetLibrary
mel = unreal.MaterialEditingLibrary


def log(msg):
    unreal.log("MOSES " + str(msg))


def setp(obj, name, value):
    try:
        obj.set_editor_property(name, value)
        return True
    except Exception as e:  # property names drift between engine versions
        log("could not set %s on %s: %s" % (name, obj.get_class().get_name(), e))
        return False


def u2e(v):
    """Unity metres (x right, y up, z forward) to Unreal centimetres (X forward, Y right, Z up)."""
    return unreal.Vector(v[2] * 100.0, v[0] * 100.0, v[1] * 100.0)


def lin(r, g, b):
    """An sRGB colour, as used in the other two engines, to Unreal's linear colour."""
    return unreal.LinearColor(r ** 2.2, g ** 2.2, b ** 2.2, 1.0)


# ------------------------------------------------------------------ import

def import_file(path, dest, name):
    asset_path = "%s/%s" % (dest, name)
    if eal.does_asset_exist(asset_path) and not REIMPORT:
        return eal.load_asset(asset_path)
    task = unreal.AssetImportTask()
    task.filename = path
    task.destination_path = dest
    task.destination_name = name
    task.automated = True
    task.save = True
    task.replace_existing = True
    tools.import_asset_tasks([task])
    asset = eal.load_asset(asset_path)
    log("imported %s -> %s" % (os.path.basename(path), asset))
    return asset


def import_texture(name, normal=False, linear=False):
    tex = import_file(os.path.join(SRC_TEX, name + ".png"), GAME + "/Textures", name)
    if normal:
        setp(tex, "compression_settings", unreal.TextureCompressionSettings.TC_NORMALMAP)
        setp(tex, "srgb", False)
    elif linear:
        setp(tex, "srgb", False)
    return tex


# ------------------------------------------------------------------ materials

def new_material(name):
    path = "%s/Materials/%s" % (GAME, name)
    if eal.does_asset_exist(path):
        eal.delete_asset(path)
    return tools.create_asset(name, GAME + "/Materials", unreal.Material, unreal.MaterialFactoryNew())


def expr(mat, cls, x, y):
    return mel.create_material_expression(mat, cls, x, y)


def const(mat, value, x, y):
    e = expr(mat, unreal.MaterialExpressionConstant, x, y)
    e.set_editor_property("r", value)
    return e


def const3(mat, color, x, y):
    e = expr(mat, unreal.MaterialExpressionConstant3Vector, x, y)
    e.set_editor_property("constant", color)
    return e


def custom(mat, code, inputs, out_type, x, y):
    e = expr(mat, unreal.MaterialExpressionCustom, x, y)
    e.set_editor_property("code", code)
    e.set_editor_property("output_type", out_type)
    ins = []
    for n in inputs:
        ci = unreal.CustomInput()
        ci.set_editor_property("input_name", n)
        ins.append(ci)
    e.set_editor_property("inputs", ins)
    return e


def finish(mat):
    mel.recompile_material(mat)
    eal.save_loaded_asset(mat)
    return mat


def simple_lit(name, color, roughness, two_sided=False):
    mat = new_material(name)
    setp(mat, "two_sided", two_sided)
    mel.connect_material_property(const3(mat, color, -400, 0), "", unreal.MaterialProperty.MP_BASE_COLOR)
    mel.connect_material_property(const(mat, roughness, -400, 200), "", unreal.MaterialProperty.MP_ROUGHNESS)
    return finish(mat)


def leaf_material():
    """Leaves use Unreal's foliage shading, so firelight behind a leaf shines through it."""
    mat = new_material("M_Leaf")
    setp(mat, "two_sided", True)
    setp(mat, "shading_model", unreal.MaterialShadingModel.MSM_TWO_SIDED_FOLIAGE)
    mel.connect_material_property(const3(mat, lin(0.13, 0.19, 0.06), -400, 0), "", unreal.MaterialProperty.MP_BASE_COLOR)
    mel.connect_material_property(const(mat, 0.7, -400, 200), "", unreal.MaterialProperty.MP_ROUGHNESS)
    mel.connect_material_property(const3(mat, lin(0.45, 0.5, 0.12), -400, 400), "", unreal.MaterialProperty.MP_SUBSURFACE_COLOR)
    return finish(mat)


def terrain_material(albedo, sand_normal):
    mat = new_material("M_Terrain")
    a = expr(mat, unreal.MaterialExpressionTextureSample, -500, 0)
    a.set_editor_property("texture", albedo)
    mel.connect_material_property(a, "RGB", unreal.MaterialProperty.MP_BASE_COLOR)
    uv = expr(mat, unreal.MaterialExpressionTextureCoordinate, -900, 300)
    uv.set_editor_property("u_tiling", 320.0)
    uv.set_editor_property("v_tiling", 320.0)
    n = expr(mat, unreal.MaterialExpressionTextureSample, -500, 300)
    n.set_editor_property("texture", sand_normal)
    n.set_editor_property("sampler_type", unreal.MaterialSamplerType.SAMPLERTYPE_NORMAL)
    mel.connect_material_expressions(uv, "", n, "UVs")
    mel.connect_material_property(n, "RGB", unreal.MaterialProperty.MP_NORMAL)
    mel.connect_material_property(const(mat, 0.93, -500, 600), "", unreal.MaterialProperty.MP_ROUGHNESS)
    return finish(mat)


ROCK_CODE = """
float3 p = WP / 290.0;
float3 w = pow(abs(N), 4.0);
w /= (w.x + w.y + w.z);
float3 cx = Texture2DSample(Tex, TexSampler, p.yz).rgb;
float3 cy = Texture2DSample(Tex, TexSampler, p.xz).rgb;
float3 cz = Texture2DSample(Tex, TexSampler, p.xy).rgb;
return cx * w.x + cy * w.y + cz * w.z;
"""


def rock_material(albedo):
    mat = new_material("M_Rock")
    wp = expr(mat, unreal.MaterialExpressionWorldPosition, -900, 0)
    nrm = expr(mat, unreal.MaterialExpressionVertexNormalWS, -900, 200)
    tex = expr(mat, unreal.MaterialExpressionTextureObject, -900, 400)
    tex.set_editor_property("texture", albedo)
    c = custom(mat, ROCK_CODE, ["WP", "N", "Tex"], unreal.CustomMaterialOutputType.CMOT_FLOAT3, -500, 100)
    mel.connect_material_expressions(wp, "", c, "WP")
    mel.connect_material_expressions(nrm, "", c, "N")
    mel.connect_material_expressions(tex, "", c, "Tex")
    mel.connect_material_property(c, "", unreal.MaterialProperty.MP_BASE_COLOR)
    mel.connect_material_property(const(mat, 0.9, -500, 500), "", unreal.MaterialProperty.MP_ROUGHNESS)
    return finish(mat)


# Each flame quad carries its number in the whole part of U, so one mesh can hold them all.
FLAME_CODE = """
float idx = floor(UV.x / 10.0);
float u = UV.x - idx * 10.0;
float y = 1.0 - UV.y;
float phase = frac(sin(idx * 12.9898 + 1.0) * 43758.5453);
float speed = 0.8 + 0.5 * frac(sin(idx * 78.233 + 2.0) * 12345.678);
float t = T * speed;
float vy = 1.0 - y;
float x = (u - 0.5) * 2.0;
float n1 = Texture2DSample(Tex, TexSampler, float2(u * 0.55 + phase * 3.7, vy * 0.45 + t * 0.55 + phase)).r;
float n2 = Texture2DSample(Tex, TexSampler, float2(u * 1.2 - phase * 1.3, vy * 0.9 + t * 1.0)).r;
float n = n1 * 0.65 + n2 * 0.35;
x += (n2 - 0.5) * 0.9 * y;
float prof = max(pow(y, 0.22) * pow(1.0 - y, 0.9) * 1.55, 0.001);
float body = 1.0 - abs(x) / (0.75 * prof);
float v = body + (n - 0.5) * 1.3 * (0.45 + y) - y * 0.35;
float a = smoothstep(0.0, 0.35, v) * 0.75 * smoothstep(0.0, 0.3, y);
float heat = saturate(v) * (1.0 - y * 0.7);
float3 edgeCol = float3(0.52, 0.01, 0.0002);
float3 midCol = float3(1.0, 0.21, 0.007);
float3 coreCol = float3(1.0, 0.85, 0.45);
float3 col = lerp(edgeCol, midCol, smoothstep(0.0, 0.35, heat));
col = lerp(col, coreCol, smoothstep(0.5, 0.95, heat));
return col * a * Intensity;
"""

EMBER_CODE = """
float ci = floor(UV.x / 10.0);
float u = UV.x - ci * 10.0;
float r = length(float2(u, UV.y) - 0.5) * 2.0;
float d = pow(saturate(1.0 - r), 3.0);
float life = ci / 9.0;
float3 c0 = float3(1.0, 0.79, 0.32);
float3 c1 = float3(1.0, 0.17, 0.013);
float3 c2 = float3(0.45, 0.013, 0.0);
float3 col = life < 0.55 ? lerp(c0, c1, life / 0.55) : lerp(c1, c2, (life - 0.55) / 0.45);
float alpha = life < 0.55 ? 1.0 : 1.0 - (life - 0.55) / 0.45;
return col * d * alpha * Intensity;
"""

STAR_CODE = """
float3 d = normalize(WP - CP);
float3 p = d * 300.0;
float3 ip = floor(p);
float3 fp = frac(p) - 0.5;
float3 q = frac(ip * 0.1031);
q += dot(q, q.zyx + 31.32);
float r = frac((q.x + q.y) * q.z);
float3 q2 = frac((ip + 7.0) * 0.1031);
q2 += dot(q2, q2.zyx + 31.32);
float b = frac((q2.x + q2.y) * q2.z);
float star = step(0.991, r) * (1.0 - smoothstep(0.0, 0.3, length(fp)));
float h = saturate(d.z);
float az = max(dot(normalize(d.xy + 0.00001), normalize(float2(0.83, 0.55))), 0.0);
float glow = pow(az, 4.0) * exp(-h * 3.0);
float vis = smoothstep(0.03, 0.4, h) * (1.0 - saturate(glow * 1.5));
return float3(0.9, 0.95, 1.0) * star * (0.25 + 2.4 * b * b * b) * vis * Intensity;
"""


def glow_material(name, code, intensity, noise=None, world=False):
    mat = new_material(name)
    setp(mat, "blend_mode", unreal.BlendMode.BLEND_ADDITIVE)
    setp(mat, "shading_model", unreal.MaterialShadingModel.MSM_UNLIT)
    setp(mat, "two_sided", True)
    k = const(mat, intensity, -900, 600)
    if world:
        inputs = ["WP", "CP", "Intensity"]
        c = custom(mat, code, inputs, unreal.CustomMaterialOutputType.CMOT_FLOAT3, -500, 100)
        wp = expr(mat, unreal.MaterialExpressionWorldPosition, -900, 0)
        cp = expr(mat, unreal.MaterialExpressionCameraPositionWS, -900, 200)
        mel.connect_material_expressions(wp, "", c, "WP")
        mel.connect_material_expressions(cp, "", c, "CP")
    else:
        inputs = ["UV", "T", "Intensity"] + (["Tex"] if noise else [])
        c = custom(mat, code, inputs, unreal.CustomMaterialOutputType.CMOT_FLOAT3, -500, 100)
        uv = expr(mat, unreal.MaterialExpressionTextureCoordinate, -900, 0)
        tm = expr(mat, unreal.MaterialExpressionTime, -900, 200)
        mel.connect_material_expressions(uv, "", c, "UV")
        mel.connect_material_expressions(tm, "", c, "T")
        if noise:
            tex = expr(mat, unreal.MaterialExpressionTextureObject, -900, 400)
            tex.set_editor_property("texture", noise)
            mel.connect_material_expressions(tex, "", c, "Tex")
    mel.connect_material_expressions(k, "", c, "Intensity")
    mel.connect_material_property(c, "", unreal.MaterialProperty.MP_EMISSIVE_COLOR)
    return finish(mat)


# ------------------------------------------------------------------ camera-facing quads

def fmt(v):
    """A Unity-space point as an OBJ vertex line in the convention Unreal's importer expects."""
    return "v %.3f %.3f %.3f\n" % (v[2] * 100.0, -v[0] * 100.0, v[1] * 100.0)


def write_quads(path, quads):
    """quads: list of (centre_base, half_width, height, u_offset, camera_pos), all in Unity space."""
    with open(path, "w") as f:
        f.write("o quads\n")
        for base, hw, h, uoff, cam in quads:
            fx, fz = cam[0] - base[0], cam[2] - base[2]
            ln = math.sqrt(fx * fx + fz * fz) or 1.0
            rx, rz = fz / ln, -fx / ln
            for cu, cv in ((0, 0), (1, 0), (1, 1), (0, 1)):
                s = (cu - 0.5) * 2.0 * hw
                f.write(fmt((base[0] + rx * s, base[1] + cv * h, base[2] + rz * s)))
        for base, hw, h, uoff, cam in quads:
            for cu, cv in ((0, 0), (1, 0), (1, 1), (0, 1)):
                f.write("vt %.4f %.4f\n" % (cu + uoff, cv))
        for i in range(len(quads)):
            b = i * 4 + 1
            f.write("f %d/%d %d/%d %d/%d\n" % (b, b, b + 1, b + 1, b + 2, b + 2))
            f.write("f %d/%d %d/%d %d/%d\n" % (b, b, b + 2, b + 2, b + 3, b + 3))


def ember_life(color):
    g = color[1] / 255.0
    if g >= 0.45:
        return (0.9 - g) / 0.45 * 0.55
    return 0.55 + (0.45 - g) / 0.33 * 0.45


def build_view_meshes(i, view):
    cam = view["pos"]
    flames = []
    for k, fl in enumerate(scene["flames"]):
        flames.append((fl["base"], fl["width"] * 0.5, fl["height"], k * 10.0, cam))
    embers = []
    for e in scene["embers"]:
        s = max(e["size"], 0.004)
        p = e["pos"]
        ci = int(round(min(max(ember_life(e["color"]), 0.0), 1.0) * 9))
        embers.append(((p[0], p[1] - s * 0.5, p[2]), s * 0.5, s, ci * 10.0, cam))
    fpath = os.path.join(SRC_MESH, "flames_view%d.obj" % i)
    epath = os.path.join(SRC_MESH, "embers_view%d.obj" % i)
    write_quads(fpath, flames)
    write_quads(epath, embers)
    global REIMPORT
    keep = REIMPORT
    REIMPORT = True
    fm = import_file(fpath, GAME + "/Meshes", "flames_view%d" % i)
    em = import_file(epath, GAME + "/Meshes", "embers_view%d" % i)
    REIMPORT = keep
    return fm, em


# ------------------------------------------------------------------ level

def full_detail(mesh):
    """Unreal switches Nanite on at import, and on this Mac it then draws only the
    simplified stand-in (about 1 triangle in 100). Turn it off so every engine
    draws the same shapes."""
    ns = mesh.get_editor_property("nanite_settings")
    if not ns.get_editor_property("enabled"):
        return
    ns.set_editor_property("enabled", False)
    sub = unreal.get_editor_subsystem(unreal.StaticMeshEditorSubsystem)
    if sub:
        sub.set_nanite_settings(mesh, ns, True)
    else:
        mesh.set_editor_property("nanite_settings", ns)
    eal.save_loaded_asset(mesh)
    log("nanite off for %s: now %d triangles" % (mesh.get_name(), mesh.get_num_triangles(0)))


def place(mesh, material, label, shadows=True):
    actors = unreal.get_editor_subsystem(unreal.EditorActorSubsystem)
    full_detail(mesh)
    if material is not None:
        mesh.set_material(0, material)
        eal.save_loaded_asset(mesh)
    a = actors.spawn_actor_from_object(mesh, unreal.Vector(0, 0, 0), unreal.Rotator(0, 0, 0))
    a.set_actor_label(label)
    comp = a.static_mesh_component
    if material is not None:
        comp.set_material(0, material)
    if not shadows:
        setp(comp, "cast_shadow", False)
        setp(comp, "affect_distance_field_lighting", False)
        setp(comp, "affect_dynamic_indirect_lighting", False)
    return a


def spawn(cls, label, loc=None, rot=None):
    actors = unreal.get_editor_subsystem(unreal.EditorActorSubsystem)
    a = actors.spawn_actor_from_class(cls, loc or unreal.Vector(0, 0, 0), rot or unreal.Rotator(0, 0, 0))
    a.set_actor_label(label)
    return a


def build():
    les = unreal.get_editor_subsystem(unreal.LevelEditorSubsystem)
    if eal.does_asset_exist(LEVEL):
        les.load_level(LEVEL)
        actors = unreal.get_editor_subsystem(unreal.EditorActorSubsystem)
        for a in actors.get_all_level_actors():
            if a.get_class().get_name() not in ("WorldSettings", "Brush", "DefaultPhysicsVolume", "WorldDataLayers", "WorldPartitionMiniMap"):
                actors.destroy_actor(a)
    else:
        les.new_level(LEVEL)

    # Textures and materials.
    t_terrain = import_texture("terrain_albedo")
    t_sand_n = import_texture("sand_normal", normal=True)
    t_rock = import_texture("rock_albedo")
    t_noise = import_texture("flame_noise", linear=True)

    m_terrain = terrain_material(t_terrain, t_sand_n)
    m_rock = rock_material(t_rock)
    m_bark = simple_lit("M_Bark", lin(0.2, 0.15, 0.1), 0.9, True)
    m_leaf = leaf_material()
    m_cloth = simple_lit("M_Cloth", lin(0.3, 0.25, 0.2), 0.95, True)
    m_cloak = simple_lit("M_Cloak", lin(0.23, 0.12, 0.09), 0.95, True)
    m_staff = simple_lit("M_Staff", lin(0.17, 0.12, 0.08), 0.85, True)
    m_flame = glow_material("M_Flame", FLAME_CODE, 4.0, noise=t_noise)
    m_ember = glow_material("M_Ember", EMBER_CODE, 6.0)
    m_star = glow_material("M_Stars", STAR_CODE, 1.0, world=True)

    # The land, the rocks, the bush and the shepherd: the same shapes as in the other engines.
    for name, mat in (("terrain", m_terrain), ("rock", m_rock), ("bark", m_bark), ("leaf", m_leaf),
                      ("cloth", m_cloth), ("cloak", m_cloak), ("staff", m_staff)):
        mesh = import_file(os.path.join(SRC_MESH, name + ".obj"), GAME + "/Meshes", name)
        place(mesh, mat, name.capitalize())

    # Flames and embers, one set per camera view because the quads face the camera.
    for i, view in enumerate(scene["views"]):
        fm, em = build_view_meshes(i, view)
        place(fm, m_flame, "Flames_View%d" % i, shadows=False)
        place(em, m_ember, "Embers_View%d" % i, shadows=False)

    # Stars: a huge dome around the scene.
    sphere = eal.load_asset("/Engine/BasicShapes/Sphere")
    dome = place(sphere, None, "Stars", shadows=False)
    dome.static_mesh_component.set_material(0, m_star)
    dome.set_actor_scale3d(unreal.Vector(40000, 40000, 40000))

    # The sky: a real atmosphere lit by a sun that is just below the horizon.
    sd = scene["sun_dir"]
    toward_sun = unreal.Vector(sd[2], sd[0], sd[1])
    sun_rot = unreal.MathLibrary.make_rot_from_x(unreal.Vector(-toward_sun.x, -toward_sun.y, -toward_sun.z))
    sun = spawn(unreal.DirectionalLight, "Sun", rot=sun_rot)
    sc = sun.get_component_by_class(unreal.DirectionalLightComponent)
    setp(sc, "intensity", 110.0)
    setp(sc, "atmosphere_sun_light", True)
    setp(sc, "mobility", unreal.ComponentMobility.MOVABLE)

    spawn(unreal.SkyAtmosphere, "SkyAtmosphere")

    # Two faint shadowless fills, as in the other engines: the last warm light
    # from where the sun set, and cool light from the sky overhead.
    def fill(label, toward, color, lux):
        rot = unreal.MathLibrary.make_rot_from_x(unreal.Vector(-toward[2], -toward[0], -toward[1]))
        a = spawn(unreal.DirectionalLight, label, rot=rot)
        c = a.get_component_by_class(unreal.DirectionalLightComponent)
        setp(c, "mobility", unreal.ComponentMobility.MOVABLE)
        setp(c, "intensity", lux)
        setp(c, "light_color", color)
        setp(c, "cast_shadows", False)
        setp(c, "atmosphere_sun_light", False)
        setp(c, "volumetric_scattering_intensity", 0.0)

    fill("Afterglow", (sd[0], 0.07, sd[2]), unreal.Color(b=77, g=133, r=255, a=255), 0.5)
    fill("SkyFill", (0.2, 1.0, -0.3), unreal.Color(b=255, g=140, r=102, a=255), 0.6)

    sky = spawn(unreal.SkyLight, "SkyLight")
    kc = sky.get_component_by_class(unreal.SkyLightComponent)
    setp(kc, "mobility", unreal.ComponentMobility.MOVABLE)
    setp(kc, "real_time_capture", True)
    setp(kc, "intensity", 2.5)

    fog = spawn(unreal.ExponentialHeightFog, "Fog", loc=u2e([0, scene["bush"][1] - 20, 0]))
    fc = fog.get_component_by_class(unreal.ExponentialHeightFogComponent)
    setp(fc, "fog_density", 0.004)
    setp(fc, "fog_height_falloff", 0.05)
    setp(fc, "enable_volumetric_fog", True)
    # Unreal's fog glows with a fixed colour of its own unless told otherwise; keep it a dim dusk violet.
    setp(fc, "fog_inscattering_luminance", unreal.LinearColor(0.004, 0.005, 0.012, 1.0))

    # The fire as a light, inside the bush, so the branches throw shadows.
    fire = spawn(unreal.PointLight, "FireLight", loc=u2e(scene["fire_light"]))
    pc = fire.get_component_by_class(unreal.PointLightComponent)
    setp(pc, "mobility", unreal.ComponentMobility.MOVABLE)
    setp(pc, "intensity_units", unreal.LightUnits.CANDELAS)
    setp(pc, "intensity", 70.0)
    setp(pc, "light_color", unreal.Color(b=56, g=143, r=255, a=255))
    setp(pc, "attenuation_radius", 3800.0)
    setp(pc, "source_radius", 12.0)
    setp(pc, "cast_shadows", True)
    setp(pc, "volumetric_scattering_intensity", 1.0)

    # Exposure and bloom, fixed so the three views match.
    ppv = spawn(unreal.PostProcessVolume, "PostProcess")
    setp(ppv, "unbound", True)
    s = ppv.get_editor_property("settings")
    for name, value in (
        ("override_auto_exposure_method", True),
        ("auto_exposure_method", unreal.AutoExposureMethod.AEM_MANUAL),
        ("override_auto_exposure_bias", True),
        ("auto_exposure_bias", 0.0),
        ("override_auto_exposure_apply_physical_camera_exposure", True),
        ("auto_exposure_apply_physical_camera_exposure", False),
        ("override_bloom_intensity", True),
        ("bloom_intensity", 0.6),
        ("override_vignette_intensity", True),
        ("vignette_intensity", 0.25),
    ):
        setp(s, name, value)
    setp(ppv, "settings", s)

    # The three camera views. Unreal's field of view is horizontal; the others' is vertical.
    for i, view in enumerate(scene["views"]):
        pos = u2e(view["pos"])
        rot = unreal.MathLibrary.find_look_at_rotation(pos, u2e(view["target"]))
        cam = spawn(unreal.CameraActor, "View%d" % i, loc=pos, rot=rot)
        cc = cam.get_component_by_class(unreal.CameraComponent)
        hfov = math.degrees(2.0 * math.atan(math.tan(math.radians(view["fov"]) / 2.0) * 16.0 / 9.0))
        setp(cc, "field_of_view", hfov)
        setp(cc, "aspect_ratio", 16.0 / 9.0)
        setp(cc, "constrain_aspect_ratio", True)

    les.save_current_level()
    eal.save_directory(GAME)
    log("build done")


try:
    build()
except Exception as e:
    import traceback
    log("FAILED: " + traceback.format_exc())
