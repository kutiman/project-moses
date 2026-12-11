"""Builds the figure of Moses, the returning shepherd, in Blender (job 14).

Run it inside Blender (5.x), from the Scripting tab or the Python console:

    exec(open("/path/to/game/assets/figures/moses/build_moses.py").read())

Running it again replaces the figure it made before. Everything is made from
code: no sculpting, no outside models. Blender's axes: Z is up, he faces -Y,
and his right hand (the one with the staff) is on the -X side. He stands
1.86 m tall, with his feet on Z = 0.

What is made, in the collection "Moses", under the empty "Moses":
  body (skin modifier), head, beard, tunic, sleeves, belt, pouch,
  cloak, head cloth, head rope, sandals, and the staff as its own piece.
The cloak and the head cloth are shaped as if a wind blew from his right.
"""

import math

import bmesh
import bpy
from mathutils import Matrix, Vector, noise

FIGURE = "Moses"
WIND = Vector((1.0, 0.30, 0.0)).normalized()  # the way the wind blows the cloth


# ---------------------------------------------------------------- helpers

def lerp(a, b, t):
    return a + (b - a) * t


def interp(table, v):
    """Linear interpolation in a table of rows (v, a, b, ...)."""
    if v <= table[0][0]:
        return table[0][1:]
    for row0, row1 in zip(table, table[1:]):
        if v <= row1[0]:
            t = (v - row0[0]) / (row1[0] - row0[0])
            return tuple(lerp(a, b, t) for a, b in zip(row0[1:], row1[1:]))
    return table[-1][1:]


def lin(c):
    """An sRGB colour, as a linear one for the shader."""
    return tuple(x ** 2.2 for x in c) + (1.0,)


def grid_mesh(name, rows, closed_u=False, closed_v=False, cap_start=False,
              cap_end=False, weld=False):
    """A quad mesh from rows of points, with a UV map that follows the grid."""
    nv, nu = len(rows), len(rows[0])
    verts = [tuple(p) for row in rows for p in row]
    faces, face_uvs = [], []
    uc = nu if closed_u else nu - 1
    vc = nv if closed_v else nv - 1
    for j in range(vc):
        j2 = (j + 1) % nv
        for i in range(uc):
            i2 = (i + 1) % nu
            faces.append((j * nu + i, j * nu + i2, j2 * nu + i2, j2 * nu + i))
            u0, u1, v0, v1 = i / uc, (i + 1) / uc, j / vc, (j + 1) / vc
            face_uvs.append([(u0, v0), (u1, v0), (u1, v1), (u0, v1)])
    if cap_start:
        faces.append(tuple(reversed(range(nu))))
        face_uvs.append([(0.5, 0.5)] * nu)
    if cap_end:
        faces.append(tuple((nv - 1) * nu + i for i in range(nu)))
        face_uvs.append([(0.5, 0.5)] * nu)
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    uv = me.uv_layers.new(name="UVMap")
    for poly, uvs in zip(me.polygons, face_uvs):
        for k, li in enumerate(poly.loop_indices):
            uv.data[li].uv = uvs[k]
    if weld:
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
        bm.to_mesh(me)
        bm.free()
    for p in me.polygons:
        p.use_smooth = True
    me.update()
    return me


def tube_rows(pts, radii, seg=12, ref=Vector((1, 0, 0)), transport=True,
              closed=False):
    """Rings of points around a path. A radius is a number or (along ref, across)."""
    n = len(pts)
    tangents = []
    for k in range(n):
        if closed:
            t = pts[(k + 1) % n] - pts[k - 1]
        elif k == 0:
            t = pts[1] - pts[0]
        elif k == n - 1:
            t = pts[-1] - pts[-2]
        else:
            t = pts[k + 1] - pts[k - 1]
        tangents.append(t.normalized())
    nrm = (ref - tangents[0] * ref.dot(tangents[0])).normalized()
    rows = []
    for k in range(n):
        t = tangents[k]
        if k > 0:
            if transport:
                axis = tangents[k - 1].cross(t)
                if axis.length > 1e-8:
                    ang = tangents[k - 1].angle(t)
                    nrm = Matrix.Rotation(ang, 3, axis.normalized()) @ nrm
            else:
                nrm = (ref - t * ref.dot(t)).normalized()
        b = t.cross(nrm)
        r = radii[k]
        rx, ry = (r, r) if isinstance(r, (int, float)) else r
        row = []
        for i in range(seg):
            a = 2 * math.pi * i / seg
            row.append(pts[k] + nrm * (math.cos(a) * rx) + b * (math.sin(a) * ry))
        rows.append(row)
    return rows


def ring_path(center, rx, ry, n=32, z_wave=0.0):
    cx, cy, cz = center
    return [Vector((cx + rx * math.sin(2 * math.pi * k / n),
                    cy + ry * math.cos(2 * math.pi * k / n),
                    cz + z_wave * math.cos(2 * math.pi * k / n)))
            for k in range(n)]


# ---------------------------------------------------------------- materials

def socket(node, identifier):
    for s in node.inputs:
        if s.identifier == identifier:
            return s
    for s in node.outputs:
        if s.identifier == identifier:
            return s
    raise KeyError(identifier)


def set_input(bsdf, name, value):
    if name in bsdf.inputs:
        bsdf.inputs[name].default_value = value


def material(name, dark, light, rough=0.9, scale=18.0, fine=0.0, sheen=0.0,
             dirt=None, stripes=None, grain=None, bump=0.0):
    """A cloth, skin or wood material made of noise, so it needs no image.

    dark, light: sRGB colours the noise moves between.
    dirt: (z_low, z_high, sRGB colour) darkens toward the ground.
    stripes: (count, sRGB colour) bands along the U of the UV map.
    grain: stretch the noise along Z, for wood.
    """
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    nt.links.new(bsdf.outputs[0], out.inputs[0])
    coord = nt.nodes.new("ShaderNodeTexCoord")

    vec = coord.outputs["Object"]
    if grain:
        mapping = nt.nodes.new("ShaderNodeMapping")
        mapping.inputs["Scale"].default_value = (grain, grain, 1.0)
        nt.links.new(coord.outputs["Object"], mapping.inputs["Vector"])
        vec = mapping.outputs["Vector"]
    tex = nt.nodes.new("ShaderNodeTexNoise")
    tex.inputs["Scale"].default_value = scale
    tex.inputs["Detail"].default_value = 8.0
    nt.links.new(vec, tex.inputs["Vector"])
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.35
    ramp.color_ramp.elements[0].color = lin(dark)
    ramp.color_ramp.elements[1].position = 0.65
    ramp.color_ramp.elements[1].color = lin(light)
    nt.links.new(tex.outputs["Fac"], ramp.inputs["Fac"])
    color = ramp.outputs["Color"]

    def multiply(a, b):
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.blend_type = "MULTIPLY"
        socket(mix, "Factor_Float").default_value = 1.0
        nt.links.new(a, socket(mix, "A_Color"))
        nt.links.new(b, socket(mix, "B_Color"))
        return socket(mix, "Result_Color")

    if stripes:
        count, stripe = stripes
        wave = nt.nodes.new("ShaderNodeTexWave")
        wave.wave_type = "BANDS"
        wave.bands_direction = "X"
        wave.wave_profile = "SIN"
        wave.inputs["Scale"].default_value = count
        wave.inputs["Distortion"].default_value = 1.0
        nt.links.new(coord.outputs["Object"], wave.inputs["Vector"])
        band = nt.nodes.new("ShaderNodeValToRGB")
        band.color_ramp.interpolation = "CONSTANT"
        band.color_ramp.elements[0].position = 0.0
        band.color_ramp.elements[0].color = (1, 1, 1, 1)
        band.color_ramp.elements[1].position = 0.80
        band.color_ramp.elements[1].color = tuple(
            a / b for a, b in zip(lin(stripe)[:3], lin(light)[:3])) + (1.0,)
        nt.links.new(wave.outputs["Fac"], band.inputs["Fac"])
        color = multiply(color, band.outputs["Color"])

    if dirt:
        z0, z1, tint = dirt
        sep = nt.nodes.new("ShaderNodeSeparateXYZ")
        nt.links.new(coord.outputs["Object"], sep.inputs[0])
        rng = nt.nodes.new("ShaderNodeMapRange")
        rng.inputs["From Min"].default_value = z0
        rng.inputs["From Max"].default_value = z1
        nt.links.new(sep.outputs["Z"], rng.inputs["Value"])
        dramp = nt.nodes.new("ShaderNodeValToRGB")
        dramp.color_ramp.elements[0].color = lin(tint)
        dramp.color_ramp.elements[1].color = (1, 1, 1, 1)
        nt.links.new(rng.outputs["Result"], dramp.inputs["Fac"])
        color = multiply(color, dramp.outputs["Color"])

    nt.links.new(color, bsdf.inputs["Base Color"])
    # The flat colour the game file falls back on (see export_glb).
    bsdf.inputs["Base Color"].default_value = lin(
        tuple((a + b) / 2 for a, b in zip(dark, light)))
    mat.diffuse_color = bsdf.inputs["Base Color"].default_value
    set_input(bsdf, "Roughness", rough)
    if sheen:
        set_input(bsdf, "Sheen Weight", sheen)
    if bump:
        fine_tex = nt.nodes.new("ShaderNodeTexNoise")
        fine_tex.inputs["Scale"].default_value = fine or 220.0
        fine_tex.inputs["Detail"].default_value = 4.0
        nt.links.new(vec, fine_tex.inputs["Vector"])
        bmp = nt.nodes.new("ShaderNodeBump")
        bmp.inputs["Strength"].default_value = bump
        bmp.inputs["Distance"].default_value = 0.002
        nt.links.new(fine_tex.outputs["Fac"], bmp.inputs["Height"])
        nt.links.new(bmp.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def make_materials():
    return {
        "wool": material("Moses wool cloak", (0.73, 0.66, 0.54), (0.80, 0.74, 0.61),
                         rough=1.0, scale=35.0, sheen=0.4, bump=0.25, fine=260.0,
                         dirt=(0.25, 0.95, (0.60, 0.52, 0.42))),
        "tunic": material("Moses tunic", (0.44, 0.36, 0.25), (0.52, 0.43, 0.30),
                          rough=1.0, scale=40.0, sheen=0.2, bump=0.15,
                          dirt=(0.42, 0.75, (0.72, 0.64, 0.54))),
        "headcloth": material("Moses head cloth", (0.74, 0.68, 0.56), (0.86, 0.80, 0.68),
                              rough=1.0, scale=30.0, sheen=0.3, bump=0.1,
                              stripes=(5.0, (0.42, 0.30, 0.20))),
        "skin": material("Moses skin", (0.56, 0.37, 0.26), (0.62, 0.42, 0.30),
                         rough=0.6, scale=12.0),
        "beard": material("Moses beard", (0.48, 0.45, 0.41), (0.60, 0.57, 0.52),
                          rough=0.9, scale=60.0, bump=0.4, fine=400.0),
        "leather": material("Moses leather", (0.28, 0.18, 0.10), (0.42, 0.28, 0.17),
                            rough=0.7, scale=25.0, bump=0.1),
        "rope": material("Moses rope", (0.25, 0.18, 0.11), (0.40, 0.30, 0.20),
                         rough=0.9, scale=80.0, bump=0.3),
        "wood": material("Moses staff wood", (0.24, 0.17, 0.11), (0.45, 0.34, 0.23),
                         rough=0.75, scale=6.0, grain=8.0, bump=0.2),
    }


# ---------------------------------------------------------------- the parts

def body_mesh():
    """The body as a skin-modifier skeleton: only the hands, calves, feet and
    neck show, so it is kept simple."""
    names, cos, radii, edges = {}, [], [], []

    def node(name, co, r, parent=None):
        names[name] = len(cos)
        cos.append(Vector(co))
        radii.append(r if isinstance(r, tuple) else (r, r))
        if parent:
            edges.append((names[parent], names[name]))

    node("pelvis", (0, 0.0, 0.95), (0.135, 0.10))
    node("belly", (0, 0.0, 1.10), (0.125, 0.095), "pelvis")
    node("chest", (0, 0.0, 1.30), (0.15, 0.105), "belly")
    node("upper", (0, 0.005, 1.43), (0.14, 0.095), "chest")
    node("neck", (0, -0.005, 1.55), 0.055, "upper")
    node("neck2", (0, -0.012, 1.64), 0.05, "neck")

    # Left arm (+X): hangs a little forward, the hand open.
    node("shL", (0.17, 0.0, 1.445), 0.058, "upper")
    node("elL", (0.245, 0.02, 1.18), 0.043, "shL")
    node("wrL", (0.275, -0.06, 0.94), (0.031, 0.024), "elL")
    node("palmL", (0.285, -0.075, 0.87), (0.042, 0.018), "wrL")
    node("fingL", (0.29, -0.08, 0.79), (0.034, 0.014), "palmL")
    node("thumbL", (0.27, -0.105, 0.86), 0.013, "palmL")
    node("thumbL2", (0.268, -0.115, 0.83), 0.011, "thumbL")

    # Right arm (-X): forearm forward, the fist around the staff.
    node("shR", (-0.17, 0.0, 1.445), 0.058, "upper")
    node("elR", (-0.255, 0.03, 1.18), 0.043, "shR")
    node("wrR", (-0.315, -0.15, 1.10), (0.031, 0.026), "elR")
    node("fistR", (-0.338, -0.208, 1.10), (0.043, 0.04), "wrR")

    for s, side in ((1, "L"), (-1, "R")):
        node("hip" + side, (0.09 * s, 0.0, 0.90), 0.085, "pelvis")
        node("knee" + side, (0.105 * s, -0.015, 0.50), 0.055, "hip" + side)
        node("calf" + side, (0.11 * s, 0.012, 0.36), 0.056, "knee" + side)
        node("ankle" + side, (0.115 * s, 0.02, 0.085), 0.034, "calf" + side)
        node("heel" + side, (0.115 * s, 0.045, 0.04), 0.035, "ankle" + side)
        node("ball" + side, (0.125 * s, -0.10, 0.035), (0.042, 0.022), "ankle" + side)
        node("toe" + side, (0.135 * s, -0.165, 0.03), (0.038, 0.018), "ball" + side)

    me = bpy.data.meshes.new("Moses body")
    me.from_pydata([tuple(c) for c in cos], edges, [])
    bm = bmesh.new()
    bm.from_mesh(me)
    layer = bm.verts.layers.skin.verify()
    bm.verts.ensure_lookup_table()
    for v, r in zip(bm.verts, radii):
        v[layer].radius = r
        v[layer].use_root = False
    bm.verts[names["pelvis"]][layer].use_root = True
    bm.to_mesh(me)
    bm.free()
    return me


def head_mesh():
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=16, radius=1.0)
    for v in bm.verts:
        x, y, z = v.co
        # a plain head: a little nose and brow, no face is made (job 14)
        nose = max(0.0, 1.0 - ((x / 0.18) ** 2 + ((z + 0.05) / 0.25) ** 2)) if y < -0.8 else 0.0
        v.co = Vector((x * 0.088, y * (0.105 + 0.02 * nose), z * 0.115)) + Vector((0, -0.012, 1.73))
    me = bpy.data.meshes.new("Moses head")
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = True
    return me


def beard_mesh():
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=12, radius=1.0)
    for v in bm.verts:
        x, y, z = v.co
        taper = 1.0 - 0.45 * max(0.0, -z)
        v.co = Vector((x * 0.058 * taper, y * 0.045 * taper - 0.015 * max(0.0, -z),
                       z * 0.08)) + Vector((0, -0.088, 1.62))
    me = bpy.data.meshes.new("Moses beard")
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = True
    return me


def tunic_mesh():
    table = [  # z, half width, half depth
        (1.535, 0.110, 0.078), (1.47, 0.205, 0.118), (1.30, 0.198, 0.128),
        (1.15, 0.180, 0.126), (1.06, 0.168, 0.122), (0.95, 0.190, 0.136),
        (0.75, 0.218, 0.152), (0.55, 0.236, 0.166), (0.44, 0.246, 0.176)]
    pts, radii = [], []
    for z, rx, ry in table:
        pts.append(Vector((0, 0, z)))
        radii.append((rx, ry))
    rows = tube_rows(pts, radii, seg=28, ref=Vector((1, 0, 0)), transport=False)
    for row in rows:
        for p in row:
            if p.z < 1.0:
                sway = ((1.0 - p.z) / 0.56) ** 2
                p.x += 0.03 * sway
            if p.z < 0.5:
                p.z += 0.018 * noise.noise(Vector((p.x * 12, p.y * 12, 0.5)))
    return grid_mesh("Moses tunic", rows, closed_u=True)


def sleeve_mesh(side):
    s = 1 if side == "L" else -1
    if s > 0:
        el, wr = Vector((0.245, 0.02, 1.18)), Vector((0.275, -0.06, 0.94))
    else:
        el, wr = Vector((-0.255, 0.03, 1.18)), Vector((-0.315, -0.15, 1.10))
    pts = [Vector((0.15 * s, 0.0, 1.47)), Vector((0.205 * s, 0.01, 1.38)), el,
           el.lerp(wr, 0.55)]
    rows = tube_rows(pts, [0.072, 0.068, 0.058, 0.052], seg=14)
    return grid_mesh("Moses sleeve " + side, rows, closed_u=True)


def belt_mesh():
    path = ring_path((0, 0.0, 1.06), 0.176, 0.131, n=36, z_wave=-0.006)
    rows = tube_rows(path, [(0.024, 0.007)] * len(path), seg=8,
                     ref=Vector((0, 0, 1)), transport=False, closed=True)
    return grid_mesh("Moses belt", rows, closed_u=True, closed_v=True)


def box_mesh(name, center, half, rot_z=0.0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    m = Matrix.Translation(center) @ Matrix.Rotation(rot_z, 4, "Z") @ Matrix.Diagonal(
        Vector(half + (1.0,)))
    bmesh.ops.transform(bm, matrix=m, verts=bm.verts)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    return me


def cloak_mesh():
    """The mantle: hangs from the shoulders to the calves, open in front,
    folded, and pulled toward his left by the wind."""
    prof = [  # v, r, z, depth scale, width scale
        (0.00, 0.085, 1.590, 0.95, 1.00),
        (0.06, 0.128, 1.560, 0.80, 0.96),
        (0.13, 0.200, 1.505, 0.64, 0.98),
        (0.20, 0.270, 1.435, 0.58, 1.04),
        (0.32, 0.300, 1.250, 0.56, 1.08),
        (0.48, 0.312, 1.020, 0.58, 1.08),
        (0.66, 0.322, 0.760, 0.62, 1.08),
        (0.84, 0.330, 0.500, 0.64, 1.04),
        (1.00, 0.336, 0.270, 0.66, 1.02)]
    edge_left = [(0.0, 160.0), (0.15, 150.0), (0.40, 122.0), (1.0, 118.0)]
    edge_right = [(0.0, 160.0), (0.15, 150.0), (0.40, 115.0), (1.0, 112.0)]
    nu, nv = 64, 36
    rows = []
    for j in range(nv):
        v = j / (nv - 1)
        r, z, sy, sx = interp(prof, v)
        a_left = math.radians(interp(edge_left, v)[0])
        a_right = -math.radians(interp(edge_right, v)[0])
        row = []
        for i in range(nu):
            th = lerp(a_right, a_left, i / (nu - 1))  # 0 is his back, + his left
            s, c = math.sin(th), math.cos(th)
            lee = max(0.0, s)
            rr = r * (1 + 0.10 * v ** 1.5 * lee - 0.10 * v * max(0.0, -s))
            # vertical folds, deeper toward the hem
            # rounded crests outward, sharp creases inward, uneven in width
            ph = th * 8.0 + 0.9 * noise.noise(Vector((th * 2.0, 0.5, 1.7))) + v * 0.8
            crease = 2.0 * abs(math.sin(ph)) - 1.0
            fold = (0.65 * crease
                    + 0.20 * math.sin(th * 19.0 + 2.1 + v * 3.0)
                    + 0.15 * math.sin(th * 3.0 + 0.7))
            rr += 0.045 * min(1.0, v * 1.4) ** 1.2 * fold
            rr += 0.012 * v * noise.noise(Vector((th * 1.5, v * 3.0, 0.3)))
            x, y = rr * s * sx, rr * c * sy
            shift = 0.10 * v ** 1.7
            x += WIND.x * shift
            y += WIND.y * shift
            # the free edge on his left is lifted and pulled out by the wind
            e = max(0.0, min(1.0, (th - 0.6) / (a_left - 0.6))) if th > 0.6 else 0.0
            e = e * e * (3 - 2 * e)
            flap = 0.20 * v ** 1.2 * e
            x += 0.85 * flap
            y += 0.55 * flap
            zz = z + 0.06 * v ** 2.2 * lee ** 1.5 + 0.10 * v ** 1.5 * e
            zz += 0.012 * v * math.sin(th * 5 + 1.0)
            row.append(Vector((x, y, zz)))
        rows.append(row)
    return grid_mesh("Moses cloak", rows)


def headcloth_mesh():
    """The head cloth: over the crown, open for the face, falling over the
    neck and onto the cloak behind."""
    prof = [  # v, r, z, width scale, depth scale
        (0.00, 0.000, 1.868, 0.85, 1.00),
        (0.10, 0.062, 1.858, 0.85, 1.00),
        (0.22, 0.106, 1.815, 0.86, 1.00),
        (0.35, 0.126, 1.752, 0.87, 1.00),
        (0.48, 0.128, 1.690, 0.88, 1.00),
        (0.62, 0.132, 1.620, 0.95, 0.98),
        (0.80, 0.182, 1.535, 1.12, 0.92),
        (1.00, 0.232, 1.452, 1.17, 0.88)]
    opening = [(0.0, 180.0), (0.26, 180.0), (0.27, 148.0), (1.0, 140.0)]
    nu, nv = 36, 24
    rows = []
    for j in range(nv):
        v = j / (nv - 1)
        r, z, sx, sy = interp(prof, v)
        a = math.radians(interp(opening, v)[0])
        row = []
        for i in range(nu):
            th = lerp(-a, a, i / (nu - 1))
            s, c = math.sin(th), math.cos(th)
            rr = r + (0.003 + 0.016 * v) * math.sin(th * 7 + v * 3) * min(1.0, v * 3)
            x = rr * s * sx + WIND.x * 0.03 * v ** 2
            y = -0.012 + 0.02 * v + rr * c * sy + WIND.y * 0.03 * v ** 2
            # shorter in front, by the face; longest down his back
            zz = z + 0.07 * v ** 2 * max(0.0, -c) - 0.20 * v ** 2.5 * max(0.0, c) ** 1.5
            row.append(Vector((x, y, zz)))
        rows.append(row)
    return grid_mesh("Moses head cloth", rows, weld=True)


def rope_mesh():
    rows = []
    for z, rx, ry in ((1.800, 0.104, 0.121), (1.779, 0.109, 0.126)):
        path = ring_path((0, -0.012 + 0.006, z), rx, ry, n=32)
        rows.append(tube_rows(path, [0.0105] * len(path), seg=8,
                              ref=Vector((0, 0, 1)), transport=False, closed=True))
    meshes = [grid_mesh("Moses head rope", r, closed_u=True, closed_v=True) for r in rows]
    bm = bmesh.new()
    for me in meshes:
        bm.from_mesh(me)
    out = bpy.data.meshes.new("Moses head rope")
    bm.to_mesh(out)
    bm.free()
    for me in meshes:
        bpy.data.meshes.remove(me)
    for p in out.polygons:
        p.use_smooth = True
    return out


def sandal_mesh(side):
    s = 1 if side == "L" else -1
    bm = bmesh.new()
    # the sole
    sole = box_mesh("tmp", (0.123 * s, -0.055, 0.009), (0.048, 0.135, 0.009),
                    rot_z=-0.06 * s)
    bm.from_mesh(sole)
    bpy.data.meshes.remove(sole)
    # straps: round the ankle, and over the instep
    for center, rx, ry, zw in (((0.115 * s, 0.022, 0.085), 0.040, 0.040, 0.0),
                               ((0.125 * s, -0.08, 0.035), 0.050, 0.026, 0.0)):
        path = ring_path(center, rx, ry, n=16, z_wave=zw)
        rows = tube_rows(path, [(0.010, 0.004)] * len(path), seg=6,
                         ref=Vector((0, 0, 1)), transport=False, closed=True)
        me = grid_mesh("tmp", rows, closed_u=True, closed_v=True)
        bm.from_mesh(me)
        bpy.data.meshes.remove(me)
    out = bpy.data.meshes.new("Moses sandal " + side)
    bm.to_mesh(out)
    bm.free()
    return out


def staff_mesh():
    """The staff, its own piece so it can be put down. Origin at its foot."""
    base = Vector((-0.372, -0.262, 0.0))
    grip = Vector((-0.338, -0.208, 1.10))
    step = (grip - base) / 1.10
    n, top = 34, 2.0
    pts, radii = [], []
    for k in range(n):
        z = top * k / (n - 1)
        p = base + step * z
        free = min(1.0, abs(z - 1.10) / 0.3)  # straight where the hand holds it
        p.x += 0.012 * free * noise.noise(Vector((z * 1.7, 0.1, 0.0)))
        p.y += 0.012 * free * noise.noise(Vector((z * 1.7, 5.3, 0.0)))
        r = 0.020 + 0.005 * (z / top) + 0.003 * noise.noise(Vector((z * 6.0, 2.0, 0.0)))
        if z > top - 0.12:  # the knot at the head
            t = (z - (top - 0.12)) / 0.12
            r += 0.012 * math.sin(t * math.pi) + 0.004
            p.y -= 0.03 * t * t
        if k == n - 1:
            r *= 0.55
        pts.append(p - base)
        radii.append(r)
    rows = tube_rows(pts, radii, seg=10, ref=Vector((1, 0, 0)))
    return grid_mesh("Moses staff", rows, closed_u=True, cap_start=True, cap_end=True), base


# ---------------------------------------------------------------- assembly

def clear_old():
    coll = bpy.data.collections.get(FIGURE)
    if coll:
        for o in list(coll.all_objects):
            me = o.data if o.type == "MESH" else None
            bpy.data.objects.remove(o, do_unlink=True)
            if me and me.users == 0:
                bpy.data.meshes.remove(me)
        bpy.data.collections.remove(coll)
    for me in list(bpy.data.meshes):
        if me.name.startswith("Moses") and me.users == 0:
            bpy.data.meshes.remove(me)


def build():
    clear_old()
    coll = bpy.data.collections.new(FIGURE)
    bpy.context.scene.collection.children.link(coll)
    mats = make_materials()

    root = bpy.data.objects.new(FIGURE, None)
    root.empty_display_type = "PLAIN_AXES"
    root.empty_display_size = 0.3
    coll.objects.link(root)

    def part(name, me, mat, mods=(), origin=None):
        ob = bpy.data.objects.new(name, me)
        coll.objects.link(ob)
        me.materials.clear()
        me.materials.append(mats[mat])
        if origin is not None:
            ob.location = origin
        ob.parent = root
        for kind, settings in mods:
            m = ob.modifiers.new(kind.title(), kind)
            for k, val in settings.items():
                setattr(m, k, val)
        return ob

    sub1 = ("SUBSURF", {"levels": 1, "render_levels": 2})
    sub0 = ("SUBSURF", {"levels": 0, "render_levels": 2})
    part("Moses body", body_mesh(), "skin",
         [("SKIN", {"use_smooth_shade": True, "branch_smoothing": 0.6}), sub1])
    part("Moses head", head_mesh(), "skin")
    part("Moses beard", beard_mesh(), "beard")
    part("Moses tunic", tunic_mesh(), "tunic",
         [("SOLIDIFY", {"thickness": 0.006, "offset": 1.0}), sub1])
    for side in "LR":
        part("Moses sleeve " + side, sleeve_mesh(side), "tunic",
             [("SOLIDIFY", {"thickness": 0.005, "offset": 1.0}), sub1])
    part("Moses belt", belt_mesh(), "leather", [sub1])
    part("Moses pouch", box_mesh("Moses pouch", (0.165, -0.085, 0.975),
                                 (0.045, 0.02, 0.05), rot_z=-0.55), "leather",
         [("BEVEL", {"width": 0.012, "segments": 2})])
    part("Moses belt end", box_mesh("Moses belt end", (-0.045, -0.128, 0.95),
                                    (0.014, 0.004, 0.10), rot_z=0.1), "leather")
    part("Moses cloak", cloak_mesh(), "wool",
         [("SOLIDIFY", {"thickness": 0.012, "offset": 0.0}), sub0])
    part("Moses head cloth", headcloth_mesh(), "headcloth",
         [("SOLIDIFY", {"thickness": 0.006, "offset": 1.0}), sub0])
    part("Moses head rope", rope_mesh(), "rope")
    for side in "LR":
        part("Moses sandal " + side, sandal_mesh(side), "leather",
             [("BEVEL", {"width": 0.004, "segments": 1})])
    staff_me, base = staff_mesh()
    part("Moses staff", staff_me, "wood", [sub1], origin=base)
    return coll


def stats():
    dg = bpy.context.evaluated_depsgraph_get()
    total = 0
    lines = []
    for ob in bpy.data.collections[FIGURE].objects:
        if ob.type != "MESH":
            continue
        me = ob.evaluated_get(dg).to_mesh()
        tris = sum(len(p.vertices) - 2 for p in me.polygons)
        ob.evaluated_get(dg).to_mesh_clear()
        total += tris
        lines.append(f"{ob.name}: {tris}")
    return total, lines


def export_glb(path):
    """Write the figure as one .glb. The noise materials are not part of
    glTF, so for the file each material falls back to its flat colour."""
    saved = []
    for mat in {s.material for ob in bpy.data.collections[FIGURE].objects
                if ob.type == "MESH" for s in ob.material_slots}:
        bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        for link in list(mat.node_tree.links):
            if link.to_socket in (bsdf.inputs["Base Color"], bsdf.inputs["Normal"]):
                saved.append((mat, link.from_socket, link.to_socket))
                mat.node_tree.links.remove(link)
    try:
        for ob in bpy.context.view_layer.objects:
            ob.select_set(ob.name in bpy.data.collections[FIGURE].all_objects)
        bpy.ops.export_scene.gltf(filepath=path, use_selection=True,
                                  export_apply=True, export_yup=True)
    finally:
        for mat, a, b in saved:
            mat.node_tree.links.new(a, b)


if __name__ == "__main__":
    build()
    total, lines = stats()
    print("Moses built:", total, "triangles")
    print("\n".join(lines))
