#!/usr/bin/env python3
"""Make the ground below Giza for job 25: height.png, and the numbers in ground.md.

Plain Python 3, no extra packages. It reads two SRTM tiles (public domain):

    https://s3.amazonaws.com/elevation-tiles-prod/skadi/N29/N29E031.hgt.gz
    https://s3.amazonaws.com/elevation-tiles-prod/skadi/N30/N30E031.hgt.gz

Unzip them into one folder and run:

    python3 make_ground.py /path/to/that/folder

It writes height.png next to this file and prints the numbers ground.md quotes:
where each pyramid stands, how high it rises from each town spot, and the sun.

Every choice that is a guess is named in GUESSES below and in ground.md.
"""
import array, json, math, os, struct, sys, zlib

HERE = os.path.dirname(os.path.abspath(__file__))

# --- The frame -------------------------------------------------------------
# x is metres east, y metres north, of the middle of the Great Pyramid's base.
# Its latitude and longitude: Wikipedia, "Great Pyramid of Giza" (29°58'45.03"N 31°08'03.69"E).
LAT0, LON0 = 29.979175, 31.134358
M_PER_DEG_LAT = 110852.0  # WGS84 at 30° N
M_PER_DEG_LON = 96486.0

# The height map covers 8,192 m by 8,192 m: 2.5 km west of the Great Pyramid
# to 5.7 km east of it, and 4.1 km either side north and south.
X_MIN, X_MAX = -2500.0, 5692.0
Y_MIN, Y_MAX = -4096.0, 4096.0
SIZE = 1025                      # pixels a side: 8.0 m a pixel
METRES_PER_UNIT = 1.0 / 400.0    # a pixel's value / 400 = metres above sea level

# --- Guesses ---------------------------------------------------------------
GUESSES = dict(
    # The valley floor around 1250 BC, at the latitude of the Great Pyramid.
    # Today's floodplain is 18-19 m (Sheisha et al. 2022, cores G1 and G4).
    # Silt has built it up by about a metre in a thousand years, so about
    # 3 m since Ramesses II. A guess.
    valley_floor_m=15.5,
    valley_fall_per_km_north=0.1,     # the Nile falls about 10 cm a km here
    levee_rise_m=1.5,                 # the land rises toward the river's banks
    levee_from_x=3300.0, levee_to_x=4900.0,
    # The main Nile channel. Today it runs about 8 km east of the Great Pyramid.
    # It has moved east since antiquity; a channel about 5 km east is a guess.
    river_x=5300.0, river_half_width=260.0, river_bed_m=4.0,
    # Where the smoothed modern surface is below 27 m it is valley (and the
    # buildings on it are taken away); above 40 m it is desert, kept as SRTM.
    valley_below_m=27.0, desert_above_m=40.0,
    always_valley_east_of_x=2400.0,
    # North of the plateau a block of modern buildings reads as a hill; it is valley.
    always_valley_north_east_of=(200.0, 900.0),
    # SRTM is noisy on bare desert (a few metres, pixel to pixel). It is
    # softened over about 40 m, and pits from modern quarrying are filled.
    desert_soften_px=2,
)

# The three great pyramids are taken out of the height map (SRTM blurs them
# into hills) and their footprints flattened to the ground they stand on.
# Their numbers come from monuments.json.
MONUMENTS = json.load(open(os.path.join(HERE, "monuments.json"), encoding="utf-8"))
BY_ID = {m["id"]: m for m in MONUMENTS["monuments"]}


def side(m):
    b = m["base"]
    return max(b) if isinstance(b, list) else b


PYRAMIDS = {k: dict(x=BY_ID[k]["x"], y=BY_ID[k]["y"], side=side(BY_ID[k]),
                    base=BY_ID[k]["ground"], height=BY_ID[k]["height"])
            for k in ("khufu", "khafre", "menkaure")}

# Where the town could stand: the middle of each spot. See ground.md.
# The director chose A, the Sphinx road (decision record 24).
CHOSEN = "A"
SPOTS = {
    "A": dict(name="The Sphinx road", x=1100.0, y=-440.0),
    "B": dict(name="Under the Great Pyramid", x=1100.0, y=350.0),
    "C": dict(name="By the Wall of the Crow", x=1000.0, y=-1000.0),
}
EYE = 1.6           # the eye of a man standing in the street, metres
LATITUDE = 29.979
OBLIQUITY_1250_BC = 23.86   # the tilt of the earth's axis then (23.44 today)


def load_tiles(folder):
    tiles = {}
    for lat in (29, 30):
        path = os.path.join(folder, "N%02dE031.hgt" % lat)
        a = array.array("h")
        with open(path, "rb") as f:
            a.frombytes(f.read())
        if sys.byteorder == "little":
            a.byteswap()
        tiles[lat] = a
    return tiles


def make_srtm(tiles):
    n = 3601

    def at(lat, lon):
        t = int(math.floor(lat))
        a = tiles[t]
        r = (t + 1 - lat) * 3600.0
        c = (lon - 31.0) * 3600.0
        r0, c0 = int(r), int(c)
        fr, fc = r - r0, c - c0
        v00 = a[r0 * n + c0]; v01 = a[r0 * n + c0 + 1]
        v10 = a[(r0 + 1) * n + c0]; v11 = a[(r0 + 1) * n + c0 + 1]
        return (v00 * (1 - fr) * (1 - fc) + v01 * (1 - fr) * fc
                + v10 * fr * (1 - fc) + v11 * fr * fc)

    def h(x, y):
        return at(LAT0 + y / M_PER_DEG_LAT, LON0 + x / M_PER_DEG_LON)
    return h


def smoothstep(e0, e1, v):
    t = min(1.0, max(0.0, (v - e0) / (e1 - e0)))
    return t * t * (3 - 2 * t)


def box_blur(grid, n, r):
    out = [0.0] * (n * n)
    tmp = [0.0] * (n * n)
    for j in range(n):
        row = grid[j * n:(j + 1) * n]
        pre = [0.0]
        for v in row:
            pre.append(pre[-1] + v)
        for i in range(n):
            a, b = max(0, i - r), min(n, i + r + 1)
            tmp[j * n + i] = (pre[b] - pre[a]) / (b - a)
    for i in range(n):
        col = [tmp[j * n + i] for j in range(n)]
        pre = [0.0]
        for v in col:
            pre.append(pre[-1] + v)
        for j in range(n):
            a, b = max(0, j - r), min(n, j + r + 1)
            out[j * n + i] = (pre[b] - pre[a]) / (b - a)
    return out


def valley_floor(x, y):
    g = GUESSES
    f = g["valley_floor_m"] - g["valley_fall_per_km_north"] * y / 1000.0
    f += g["levee_rise_m"] * smoothstep(g["levee_from_x"], g["levee_to_x"], x)
    d = abs(x - g["river_x"])
    if d < g["river_half_width"] + 120:
        bank = f
        t = smoothstep(g["river_half_width"] - 40, g["river_half_width"] + 120, d)
        f = g["river_bed_m"] * (1 - t) + bank * t
    return f


def build(h_srtm):
    n = SIZE
    step = (X_MAX - X_MIN) / (n - 1)
    xs = [X_MIN + i * step for i in range(n)]
    ys = [Y_MAX - j * step for j in range(n)]   # row 0 is the north edge
    s = [h_srtm(x, y) for y in ys for x in xs]
    sm = box_blur(s, n, 19)                      # about 150 m each way
    soft = box_blur(s, n, GUESSES["desert_soften_px"])
    g = GUESSES
    out = [0.0] * (n * n)
    for j, y in enumerate(ys):
        for i, x in enumerate(xs):
            k = j * n + i
            w = 1.0 - smoothstep(g["valley_below_m"], g["desert_above_m"], sm[k])
            nx, ny = g["always_valley_north_east_of"]
            if x > g["always_valley_east_of_x"] or (x > nx and y > ny):
                w = 1.0
            floor = valley_floor(x, y)
            v = w * floor + (1 - w) * max(soft[k], floor)
            for p in PYRAMIDS.values():
                half = p["side"] / 2 + 20.0
                d = max(abs(x - p["x"]), abs(y - p["y"])) - half
                if d < 100.0:
                    t = smoothstep(0.0, 100.0, d)
                    v = p["base"] * (1 - t) + v * t
            out[k] = v
    return xs, ys, out


def write_png16(path, n, values):
    raw = bytearray()
    for j in range(n):
        raw.append(0)
        for i in range(n):
            u = int(round(values[j * n + i] / METRES_PER_UNIT))
            raw += struct.pack(">H", max(0, min(65535, u)))

    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", n, n, 16, 0, 0, 0, 0))
    png += chunk(b"tEXt", b"Comment\x00Ground below Giza c. 1250 BC. metres = value / 400. "
                 b"x from -2500 to 5692 m, y from -4096 to 4096 m, around the Great Pyramid. "
                 b"From SRTM (public domain); see world/giza-town/ground.md")
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def sampler(xs, ys, grid):
    n = len(xs)
    step = xs[1] - xs[0]

    def h(x, y):
        fi = (x - X_MIN) / step
        fj = (Y_MAX - y) / step
        i0, j0 = int(fi), int(fj)
        i0 = max(0, min(n - 2, i0)); j0 = max(0, min(n - 2, j0))
        a, b = fi - i0, fj - j0
        return (grid[j0 * n + i0] * (1 - a) * (1 - b) + grid[j0 * n + i0 + 1] * a * (1 - b)
                + grid[(j0 + 1) * n + i0] * (1 - a) * b + grid[(j0 + 1) * n + i0 + 1] * a * b)
    return h


def views(h):
    """From each spot: distance, bearing and rise of each pyramid, and how
    much of each is hidden by the ground in between (not by houses)."""
    rows = []
    for sid, sp in SPOTS.items():
        ground = h(sp["x"], sp["y"])
        eye = ground + EYE
        for pid, p in PYRAMIDS.items():
            dx, dy = p["x"] - sp["x"], p["y"] - sp["y"]
            d = math.hypot(dx, dy)
            bearing = math.degrees(math.atan2(dx, dy)) % 360
            top = p["base"] + p["height"]
            rise = math.degrees(math.atan2(top - eye, d))
            near = d - p["side"] / 2.0
            steepest = -90.0
            for k in range(1, 600):
                t = k / 600.0
                if d * t >= near:
                    break
                a = math.degrees(math.atan2(h(sp["x"] + dx * t, sp["y"] + dy * t) - eye, d * t))
                steepest = max(steepest, a)
            hidden = max(0.0, eye + math.tan(math.radians(steepest)) * near - p["base"])
            wide = math.degrees(2 * math.atan2(p["side"] / 2.0, d))
            rows.append(dict(spot=sid, ground=ground, pyramid=pid, distance=d, bearing=bearing,
                             rise=rise, hidden=min(hidden, p["height"]), wide=wide))
    return rows


def sun_table():
    lat = math.radians(LATITUDE)

    def pos(dec, hour_angle):
        d, ha = math.radians(dec), math.radians(hour_angle)
        alt = math.asin(math.sin(lat) * math.sin(d) + math.cos(lat) * math.cos(d) * math.cos(ha))
        az = math.atan2(-math.sin(ha) * math.cos(d),
                        math.cos(lat) * math.sin(d) - math.sin(lat) * math.cos(d) * math.cos(ha))
        return math.degrees(alt), math.degrees(az) % 360

    def light(alt, az, face_az, slope):
        s = (math.sin(math.radians(az)) * math.cos(math.radians(alt)),
             math.cos(math.radians(az)) * math.cos(math.radians(alt)), math.sin(math.radians(alt)))
        th = math.radians(slope)
        n = (math.sin(math.radians(face_az)) * math.sin(th), math.cos(math.radians(face_az)) * math.sin(th),
             math.cos(th))
        return sum(a * b for a, b in zip(n, s))

    rows = []
    for name, dec in (("Start of Peret, mid-November", -18.5),
                      ("Midwinter", -OBLIQUITY_1250_BC),
                      ("Middle of Peret, early February", -16.0),
                      ("End of Peret, mid-March", -2.5)):
        c = (math.sin(math.radians(-0.833)) - math.sin(lat) * math.sin(math.radians(dec))) / (
            math.cos(lat) * math.cos(math.radians(dec)))
        h0 = -math.degrees(math.acos(c))
        for when, ha in (("sunrise", h0), ("an hour later", h0 + 15.0)):
            alt, az = pos(dec, ha)
            lit = {f: light(alt, az, fa, 51.84) for f, fa in
                   (("east", 90), ("south", 180), ("west", 270), ("north", 0))}
            rows.append(dict(season=name, declination=dec, when=when, altitude=alt, azimuth=az,
                             day_hours=-2 * h0 / 15.0, lit=lit))
    return rows


# --- The map -----------------------------------------------------------------
MAP_X = (-1300.0, 2900.0)
MAP_Y = (-1500.0, 1000.0)
MAP_SCALE = 0.25           # pixels a metre: 1 px = 4 m
MAP_PAD = 40


def contour_segments(xs, ys, grid, level, every=2):
    n = len(xs)
    segs = []
    for j in range(0, n - every, every):
        for i in range(0, n - every, every):
            x0, x1 = xs[i], xs[i + every]
            y0, y1 = ys[j], ys[j + every]
            if x1 < MAP_X[0] - 50 or x0 > MAP_X[1] + 50 or y0 < MAP_Y[0] - 50 or y1 > MAP_Y[1] + 50:
                continue
            a = grid[j * n + i]; b = grid[j * n + i + every]
            c = grid[(j + every) * n + i + every]; d = grid[(j + every) * n + i]
            pts = []
            for (pa, va), (pb, vb) in (((( x0, y0), a), ((x1, y0), b)), (((x1, y0), b), ((x1, y1), c)),
                                       (((x1, y1), c), ((x0, y1), d)), (((x0, y1), d), ((x0, y0), a))):
                if (va - level) * (vb - level) < 0:
                    t = (level - va) / (vb - va)
                    pts.append((pa[0] + (pb[0] - pa[0]) * t, pa[1] + (pb[1] - pa[1]) * t))
            if len(pts) == 2:
                segs.append(pts)
            elif len(pts) == 4:
                segs.append(pts[:2]); segs.append(pts[2:])
    return segs


def to_px(x, y):
    return (MAP_PAD + (x - MAP_X[0]) * MAP_SCALE, MAP_PAD + (MAP_Y[1] - y) * MAP_SCALE)


def write_map(xs, ys, grid, h, view_rows):
    W = MAP_PAD * 2 + (MAP_X[1] - MAP_X[0]) * MAP_SCALE
    H = MAP_PAD * 2 + (MAP_Y[1] - MAP_Y[0]) * MAP_SCALE + 150
    out = []
    o = out.append
    o('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" font-family="Georgia, serif" font-size="12">' % (W, H))
    o('<title>The ground below Giza around 1250 BC, from above, to scale</title>')
    o('<rect width="%d" height="%d" fill="#f4ead8"/>' % (W, H))
    x0, y0 = to_px(MAP_X[0], MAP_Y[1]); x1, y1 = to_px(MAP_X[1], MAP_Y[0])
    o('<clipPath id="c"><rect x="%.1f" y="%.1f" width="%.1f" height="%.1f"/></clipPath>' % (x0, y0, x1 - x0, y1 - y0))
    o('<g clip-path="url(#c)">')
    o('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#cfdcae"/>' % (x0, y0, x1 - x0, y1 - y0))
    # The desert: everything above 17.5 m, drawn cell by cell at 32 m.
    n = len(xs); step = 4
    cells = []
    for j in range(0, n - step, step):
        for i in range(0, n - step, step):
            if grid[j * n + i] >= 17.5:
                px, py = to_px(xs[i], ys[j])
                cells.append('M%.1f %.1fh%.1fv%.1fh-%.1fz' % (px, py, 32 * MAP_SCALE + 0.3, 32 * MAP_SCALE + 0.3, 32 * MAP_SCALE + 0.3))
    o('<path fill="#ead7ae" d="%s"/>' % "".join(cells))
    for level, colour, width in ((30, "#c9b27f", 0.6), (45, "#c9b27f", 0.6), (60, "#b89c64", 0.8),
                                 (75, "#c9b27f", 0.6), (90, "#c9b27f", 0.6), (105, "#c9b27f", 0.6),
                                 (17.5, "#8a7350", 1.4)):
        d = "".join("M%.1f %.1fL%.1f %.1f" % (*to_px(*a), *to_px(*b))
                    for a, b in contour_segments(xs, ys, grid, level))
        o('<path d="%s" stroke="%s" stroke-width="%.1f" fill="none"/>' % (d, colour, width))
    # The old harbour basin and the Khufu branch: a guess.
    bx, by = to_px(2100, 200)
    o('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="#a9c3c9" fill-opacity="0.45" stroke="#6f9bb3" stroke-dasharray="5 4" transform="rotate(-40 %.1f %.1f)"/>'
      % (bx, by, 700 * MAP_SCALE, 260 * MAP_SCALE, bx, by))
    for pt in BY_ID["khufu-basin"]["points"]:
        px, py = to_px(*pt)
        o('<circle cx="%.1f" cy="%.1f" r="3" fill="#3f6f86"/>' % (px, py))
    # Causeways.
    for m in MONUMENTS["monuments"]:
        if m["kind"] == "causeway":
            (ax, ay), (bx2, by2) = to_px(*m["from"]), to_px(*m["to"])
            dash = ' stroke-dasharray="6 4"' if "to" in m["guess"] else ""
            o('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#9c8156" stroke-width="%.1f"%s/>'
              % (ax, ay, bx2, by2, max(1.5, m["width"] * MAP_SCALE), dash))
    # Areas.
    for m in MONUMENTS["monuments"]:
        if "area" in m:
            pts = " ".join("%.1f,%.1f" % to_px(*p) for p in m["area"])
            fill = "#d8c39a" if m["kind"] == "cemetery" else "#d9cdb2"
            o('<polygon points="%s" fill="%s" stroke="#9c8156" stroke-dasharray="3 3"/>' % (pts, fill))
    # Footprints.
    for m in MONUMENTS["monuments"]:
        if "base" not in m or m["kind"] in ("causeway",):
            continue
        b = m["base"]
        ew, ns = (b if isinstance(b, list) else (b, b))
        px, py = to_px(m["x"], m["y"])
        fill = {"pyramid": "#fbf8f0", "queen_pyramid": "#f3ecdc", "temple": "#c79a6a", "statue": "#b07a4a",
                "stele": "#8a5a3a", "wall": "#8a6a44", "tomb": "#e8dcc2", "pit": "#9c8156"}.get(m["kind"], "#ccc")
        o('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" stroke="#5a4a32" stroke-width="0.8" transform="rotate(%.3f %.1f %.1f)"/>'
          % (px - ew * MAP_SCALE / 2, py - ns * MAP_SCALE / 2, max(1.5, ew * MAP_SCALE), max(1.5, ns * MAP_SCALE),
             fill, m.get("turn", 0) or 0, px, py))
        if m["kind"] == "pyramid":
            for cx, cy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                o('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#c9bba0" stroke-width="0.8"/>'
                  % (px, py, px + cx * ew * MAP_SCALE / 2, py + cy * ns * MAP_SCALE / 2))
    # The spots, with their lines of sight.
    for sid, sp in SPOTS.items():
        px, py = to_px(sp["x"], sp["y"])
        for p in PYRAMIDS.values():
            qx, qy = to_px(p["x"], p["y"])
            o('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#a0522d" stroke-width="0.7" stroke-dasharray="2 4"/>' % (px, py, qx, qy))
        o('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#a0522d" fill-opacity="0.18" stroke="#a0522d" stroke-width="1.4"/>' % (px, py, 175 * MAP_SCALE))
        o('<text x="%.1f" y="%.1f" text-anchor="middle" font-size="15" font-weight="bold" fill="#7a3a1d">%s</text>' % (px, py + 5, sid))
        label = sp["name"] + (" (chosen)" if sid == CHOSEN else "")
        o('<text x="%.1f" y="%.1f" text-anchor="middle" fill="#7a3a1d"%s>%s</text>' % (px, py + 175 * MAP_SCALE + 14, ' font-weight="bold"' if sid == CHOSEN else "", label))
    # Labels.
    labels = [("khufu", "Khufu", 0, 4), ("khafre", "Khafre", 0, 4), ("menkaure", "Menkaure", 0, 4),
              ("sphinx", "Sphinx", -34, -2), ("khafre-valley-temple", "Khafre's valley temple", 30, 20),
              ("amenhotep-ii-temple", "Temple of Amenhotep II", 36, -14),
              ("khentkawes", "Khentkawes", 0, -14), ("wall-of-the-crow", "Wall of the Crow", 34, 18),
              ("lost-city", "builders' town (ruin)", 0, 4), ("menkaure-valley-temple", "Menkaure's valley temple", -78, 24),
              ("khufu-valley-temple", "Khufu's valley temple (guess)", 0, 22), ("G1b", "queens", 26, 4),
              ("east-field", "East Field", 18, -34), ("west-field", "West Field", 0, -36),
              ("G3b", "queens", 0, 22)]
    for mid, text, dx, dy in labels:
        m = BY_ID[mid]
        px, py = to_px(m["x"], m["y"])
        o('<text x="%.1f" y="%.1f" text-anchor="middle" fill="#3b2f1e" paint-order="stroke" stroke="#f4ead8" stroke-width="3">%s</text>' % (px + dx, py + dy, text))
    bx, by = to_px(2100, 200)
    o('<text x="%.1f" y="%.1f" text-anchor="middle" fill="#2f5a6e" font-style="italic">old harbour basin, silted and low (guess)</text>' % (bx, by - 6))
    o('<text x="%.1f" y="%.1f" text-anchor="middle" fill="#2f5a6e" font-style="italic">cores G1, G4</text>' % (bx, by + 10))
    px, py = to_px(-900, -900)
    o('<text x="%.1f" y="%.1f" text-anchor="middle" fill="#6b5634" font-style="italic">the desert plateau</text>' % (px, py))
    px, py = to_px(200, -1350)
    o('<text x="%.1f" y="%.1f" text-anchor="middle" fill="#6b5634" font-style="italic">Gebel el-Qibli</text>' % (px, py))
    px, py = to_px(-230, -640)
    o('<text x="%.1f" y="%.1f" text-anchor="middle" fill="#6b5634" font-style="italic">Main Wadi</text>' % (px, py))
    px, py = to_px(2500, -1200)
    o('<text x="%.1f" y="%.1f" text-anchor="middle" fill="#4f6b2f" font-style="italic">fields of the valley, about 15.5 m</text>' % (px, py))
    px, py = to_px(2880, -300)
    o('<text x="%.1f" y="%.1f" text-anchor="end" fill="#2f5a6e" font-style="italic">the Nile, about 2.4 km further east (guess) →</text>' % (px, py))
    o('</g>')
    o('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="none" stroke="#8a7a5c"/>' % (x0, y0, x1 - x0, y1 - y0))
    # North arrow and scale bar.
    nx, ny = x1 - 30, y0 + 30
    o('<path d="M%.1f %.1fl-7 18h14z" fill="#3b2f1e"/><text x="%.1f" y="%.1f" text-anchor="middle" font-weight="bold">N</text>' % (nx, ny - 10, nx, ny - 14))
    sx, sy = x0 + 20, y1 - 20
    o('<rect x="%.1f" y="%.1f" width="%.1f" height="6" fill="#3b2f1e"/><rect x="%.1f" y="%.1f" width="%.1f" height="6" fill="#f4ead8" stroke="#3b2f1e"/>' % (sx, sy, 250 * MAP_SCALE, sx + 250 * MAP_SCALE, sy, 250 * MAP_SCALE))
    o('<text x="%.1f" y="%.1f">0</text><text x="%.1f" y="%.1f" text-anchor="middle">250</text><text x="%.1f" y="%.1f" text-anchor="middle">500 m</text>' % (sx - 3, sy - 4, sx + 250 * MAP_SCALE, sy - 4, sx + 500 * MAP_SCALE, sy - 4))
    # Key.
    ky = y1 + 24
    key = ["Desert above 17.5 m, the line where the flood stopped (thick line); thin lines every 15 m from 30 m.",
           "Light green: the valley floor, set to about 15.5 m for 1250 BC (a guess from today's 18 to 19 m). Blue: water, a guess.",
           "A, B, C: where the town could stand, a few hundred metres across; A was chosen. Dotted lines are the lines of sight to the three pyramids.",
           "Dashed outlines and lines are guesses. Origin: the middle of the Great Pyramid's base. 1 px = 4 m. From height.png and monuments.json, by make_ground.py."]
    for i, t in enumerate(key):
        o('<text x="%.1f" y="%.1f" fill="#3b2f1e">%s</text>' % (x0, ky + i * 18, t))
    o('</svg>')
    with open(os.path.join(HERE, "map.svg"), "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else "."
    h_srtm = make_srtm(load_tiles(folder))
    xs, ys, grid = build(h_srtm)
    write_png16(os.path.join(HERE, "height.png"), SIZE, grid)
    print("height.png: %d x %d px, %.1f m a pixel, lowest %.2f m, highest %.2f m"
          % (SIZE, SIZE, xs[1] - xs[0], min(grid), max(grid)))
    h = sampler(xs, ys, grid)
    print("\nThe ground under each monument in the height map:")
    for m in MONUMENTS["monuments"]:
        if "x" in m:
            print("  %-22s %6.1f m  (monuments.json says %s)" % (m["id"], h(m["x"], m["y"]), m.get("ground")))
    rows = views(h)
    write_map(xs, ys, grid, h, rows)
    print("\nFrom each spot (eye %.1f m above the street):" % EYE)
    for r in rows:
        print("  %s ground %.1f m | %-8s %5.0f m away, bearing %5.1f, top rises %4.1f deg, "
              "lowest %4.0f m hidden by the ground, base %4.1f deg wide"
              % (r["spot"], r["ground"], r["pyramid"], r["distance"], r["bearing"], r["rise"], r["hidden"], r["wide"]))
    print("\nThe sun at latitude %.3f (faces lit: >0 lit, the cosine of the angle of the light):" % LATITUDE)
    for r in sun_table():
        print("  %-32s %-13s altitude %5.1f azimuth %6.1f  day %.1f h  Khufu faces: %s"
              % (r["season"], r["when"], r["altitude"], r["azimuth"], r["day_hours"],
                 ", ".join("%s %.2f" % kv for kv in r["lit"].items())))


if __name__ == "__main__":
    main()
