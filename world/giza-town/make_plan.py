#!/usr/bin/env python3
"""The plan of the town below Giza, for job 27.

Plain Python 3, no packages. Reads monuments.json and height.png (job 25) and
writes, next to this file:

  plan.json       the town for job 29 to build: streets, houses, places, things,
                  the walk, the views, the edges of what can be walked
  plan.svg        the town from above, to scale
  plan-wide.svg   the walk from the town to the Sphinx, with the pyramids
and prints the numbers in kit-list.md.

The town has its own frame, so that its streets are square to each other:
  a = metres west along the main street from the town's middle
  b = metres north of the main street's middle line
The main street runs at bearing 273 degrees, so the frame is turned 3 degrees
from the world's (x east, y north, metres from the middle of the Great
Pyramid's base). to_world() and to_local() turn one into the other.
Sizes come from the-town.md (job 26).
"""
import json
import math
import os
import random
import struct
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
MON = json.load(open(os.path.join(HERE, "monuments.json"), encoding="utf-8"))
TOWN = MON["town"]

# ------------------------------------------------------------------ the frame
TX, TY = TOWN["x"], TOWN["y"]
BEARING = TOWN["main_street_bearing"]                       # 273
W = (math.sin(math.radians(BEARING)), math.cos(math.radians(BEARING)))        # along a
N = (math.sin(math.radians(BEARING + 90)), math.cos(math.radians(BEARING + 90)))  # along b: bearing 3


def to_world(a, b):
    return (TX + a * W[0] + b * N[0], TY + a * W[1] + b * N[1])


def to_local(x, y):
    dx, dy = x - TX, y - TY
    return (dx * W[0] + dy * W[1], dx * N[0] + dy * N[1])


# --------------------------------------------------------------- the heights
FIELDS = 15.5                   # the valley floor (job 25)
STREET = FIELDS + TOWN["mound"]  # 17.5: the top of the town's mound
DYKE = 17.0                     # the top of the raised road across the fields (guess)
EYE = 1.6
WALK = 1.3                      # metres a second

# Heights of a house's street front above the street, to the top of its parapet
# (the-town.md): floors 0.3 above the street, storeys 2.5, roofs 0.35, parapet 0.6.
FRONT = {1: 4.2, 2: 6.6, 3: 9.4}
ROOF_LEVEL = {1: 3.6, 2: 6.0, 3: 8.8}   # where a person stands on the roof, above the street

# ------------------------------------------------------------- the layout
MAIN_W = 6.0      # the main street
STREET_W = 4.0    # the other streets
LANE_W = 1.2      # lanes
DEPTH = 12.0      # a house's depth

EAST, WEST = -150.0, 130.0          # the town's ends, along a
CROSS = [(-82.0, -78.0), (48.0, 52.0)]           # cross streets, 4 m
LANES = [(-117.0, -115.8), (-52.0, -50.8), (32.0, 33.2), (90.0, 91.2)]
SQUARE = (-25.0, -15.0, 15.0, 27.0)              # a0, b0, a1, b1: the well square
MOUND = (-182.0, -86.0, 146.0, 86.0)             # the top of the mound
CANAL = (-200.0, -186.0)                          # the canal along the east side, along a
QUAY = (-182.0, -30.0, -151.0, 30.0)             # the landing and the market

# Rows of houses on each side of the main street: (b0, b1, the side the doors face, storeys)
ROWS = []
for sign in (1, -1):
    for b0, b1, face_out, storeys in ((3, 15, False, 2), (15, 27, True, 1), (31, 43, False, 1),
                                      (43, 55, True, 1), (59, 71, False, 1)):
        lo, hi = (b0, b1) if sign > 0 else (-b1, -b0)
        # face_out False: the doors face the main street's side (south on the north side)
        face = ("N" if face_out else "S") if sign > 0 else ("S" if face_out else "N")
        ROWS.append(dict(b0=lo, b1=hi, face=face, storeys=storeys, front_row=(b0 == 3)))

STREETS = [
    dict(name="The main street", kind="main", a0=-182, a1=WEST + 16, b=0, width=MAIN_W),
    dict(name="North street", kind="street", a0=EAST, a1=WEST, b=29, width=STREET_W),
    dict(name="South street", kind="street", a0=EAST, a1=WEST, b=-29, width=STREET_W),
    dict(name="North back street", kind="street", a0=EAST, a1=WEST, b=57, width=STREET_W),
    dict(name="South back street", kind="street", a0=EAST, a1=70, b=-57, width=STREET_W),
]
for (c0, c1), name in zip(CROSS, ("East cross street", "West cross street")):
    STREETS.append(dict(name=name, kind="street", a=(c0 + c1) / 2, b0=-71, b1=71, width=STREET_W))
for l0, l1 in LANES:
    STREETS.append(dict(name="Lane", kind="lane", a=(l0 + l1) / 2, b0=-71, b1=71, width=LANE_W))
ROAD = dict(name="The road to the Sphinx", kind="road", a0=WEST + 16, a1=735, b=0, width=4.0)

PLACES = [
    dict(name="The landing and the market", kind="market", rect=QUAY,
         note="Where the town meets the water; stalls under awnings, boats at the quay. Moses starts here."),
    dict(name="The well square", kind="square", rect=SQUARE,
         note="The shared well, ovens, bins and a sycomore fig. Across it, to the north-west, the view to Khufu opens."),
    dict(name="The shrine of the town", kind="shrine", rect=(-14.0, 31.0, -4.0, 43.0),
         note="A small mud-brick chapel facing the square. Invented."),
    dict(name="The granary yard", kind="granary", rect=(-76.0, 31.0, -56.0, 55.0),
         note="A walled yard, 3 m high, of paired beehive bins with stairs between them."),
    dict(name="The stone-workers' yard", kind="workshop", rect=(95.0, 31.0, 128.0, 55.0),
         note="An open yard under light roofs, for the men who work stone for the Sphinx's temples. Invented."),
    dict(name="The house of the town's headman", kind="estate", rect=(70.0, -71.0, 128.0, -31.0),
         note="A large house in a walled court 3 m high: garden, well, granaries, a kitchen, a stable."),
    dict(name="The potters' kilns", kind="workshop", rect=(-140.0, -86.0, -110.0, -73.0),
         note="Outside the houses, on the mound's south edge, downwind of the north wind."),
    dict(name="The rubbish heaps", kind="dump", rect=(-150.0, 73.0, -120.0, 86.0),
         note="Ash and broken pots, on the mound's north-east edge."),
    dict(name="The pens", kind="pens", rect=(131.0, 8.0, 145.0, 60.0),
         note="Goats, pigs and donkeys, in low walls of brick with troughs."),
    dict(name="The gardens", kind="gardens", rect=(131.0, -60.0, 145.0, -8.0),
         note="Vegetables and a shaduf over the ditch at the mound's foot."),
    dict(name="The temple forecourt", kind="forecourt", rect=(700.0, -4.0, 746.0, 22.0),
         note="Open ground between the Sphinx temple and the temple of Thutmose I, before the door of Amenhotep II's temple. The walk ends here."),
]

THINGS = []


def thing(what, a, b, **kw):
    d = dict(what=what, a=round(a, 2), b=round(b, 2))
    d.update(kw)
    THINGS.append(d)


def inside(a, b, rect, pad=0.0):
    a0, b0, a1, b1 = rect
    return a0 - pad <= a <= a1 + pad and b0 - pad <= b <= b1 + pad


def build_houses():
    rng = random.Random(1250)
    segments = [(EAST, CROSS[0][0]), (CROSS[0][1], CROSS[1][0]), (CROSS[1][1], WEST)]
    cuts = sorted(LANES)
    houses = []
    taken = [p["rect"] for p in PLACES if p["kind"] in ("square", "shrine", "granary", "workshop", "estate")]
    for row in ROWS:
        for s0, s1 in segments:
            # split the segment at its lanes
            pieces, a = [], s0
            for l0, l1 in cuts:
                if s0 < l0 < s1:
                    pieces.append((a, l0)); a = l1
            pieces.append((a, s1))
            for p0, p1 in pieces:
                a = p0
                while p1 - a > 3.9:
                    middling = row["front_row"] and rng.random() < 0.28
                    width = rng.choice((9.0, 10.0)) if middling else rng.choice((4.5, 5.0, 5.0, 5.5, 6.0))
                    if p1 - a - width < 4.0:
                        width = p1 - a
                    rect = (a, row["b0"], a + width, row["b1"])
                    a += width
                    mid = ((rect[0] + rect[2]) / 2, (rect[1] + rect[3]) / 2)
                    if any(inside(mid[0], mid[1], t) for t in taken) or \
                       any(rect[0] < t[2] and rect[2] > t[0] and rect[1] < t[3] and rect[3] > t[1] for t in taken):
                        continue
                    if row["front_row"]:
                        storeys = 3 if (middling and rng.random() < 0.25) else 2
                    elif rect[1] > 0 and SQUARE[2] <= rect[0] < SQUARE[2] + 80:
                        storeys = 1     # low, so that Khufu shows over them from the square
                    else:
                        storeys = 2 if rng.random() < 0.15 else 1
                    kind = "middling" if width >= 8.5 else "small"
                    houses.append(dict(id="h%03d" % (len(houses) + 1), kind=kind, storeys=storeys,
                                       rect=[round(v, 2) for v in rect], door=row["face"],
                                       front=FRONT[storeys]))
    # the house whose roof can be climbed: the first on the main street west of the square
    for h in houses:
        if h["rect"][1] == 3 and h["rect"][0] >= SQUARE[2]:
            h["climb"] = True
            h["storeys"] = 2
            h["front"] = FRONT[2]
            h["note"] = "Its roof can be climbed: a stair inside, and the roof open to walk on"
            break
    # the large house, in its court
    a0, b0, a1, b1 = PLACES[5]["rect"]
    houses.append(dict(id="h%03d" % (len(houses) + 1), kind="large", storeys=2,
                       rect=[a0 + 20, b0 + 6, a1 - 6, b1 - 8], door="E", front=FRONT[2],
                       note="Its court wall is 3 m high, with a gate on the cross street"))
    return houses


def place_things(houses):
    thing("Moses starts", -172, 0, note="On the landing, facing west up the main street")
    for i, b in enumerate((-24, -14, -11, 7, 16, 24)):     # the middle left clear: Moses lands there
        thing("Market stall under an awning", -172 + (i % 2) * 6, b + 4)
    thing("Boat at the quay", -192, -12); thing("Boat at the quay", -192, 14)
    thing("Steps down to the water", -183, 0)
    thing("Shared well", -8, 18, note="A shaft well, 1.5 m across, with a low kerb")
    for b in (12, 16, 20):
        thing("Shared bread oven", 12.5, b + 2)
    thing("Granary bins, a pair", -21, 23)
    thing("Sycomore fig", -12, -10)
    thing("Water jars on a stand", -5, 24)
    for a in (-66, -61):
        for b in (35, 41, 47, 52):
            thing("Granary bin", a + (b % 2), b)
    thing("Well in the court", 78, -45); thing("Sycomore fig", 82, -60); thing("Date palm", 76, -64)
    for a in (98, 104, 110, 116, 122):
        thing("Stone block, part-worked", a, 38)
    for a in (-135, -125, -116):
        thing("Potter's kiln", a, -80)
    thing("Shaduf over the ditch", 143, -30)
    for b in (15, 30, 45):
        thing("Trough", 138, b)
    for a, b in ((-176, 40), (-176, -40), (140, 70), (140, -70), (-100, 80), (20, 80), (60, -80), (-40, -80)):
        thing("Date palm", a, b)
    thing("Tamarisk", 128, 4.5)
    thing("Moses ends", 735, 5, note="Before the door of Amenhotep II's temple; the Sphinx is 60 m to the left")


# --------------------------------------------------------------- the ground
def read_height():
    data = open(os.path.join(HERE, "height.png"), "rb").read()
    i, idat = 8, b""
    while i < len(data):
        length = struct.unpack(">I", data[i:i + 4])[0]
        kind = data[i + 4:i + 8]
        if kind == b"IHDR":
            w = struct.unpack(">I", data[i + 8:i + 12])[0]
        if kind == b"IDAT":
            idat += data[i + 8:i + 8 + length]
        i += 12 + length
    raw = zlib.decompress(idat)
    stride, prev, p, grid = w * 2, bytearray(w * 2), 0, []
    for _ in range(w):
        f, line = raw[p], bytearray(raw[p + 1:p + 1 + stride]); p += 1 + stride
        for k in range(stride):
            left = line[k - 2] if k >= 2 else 0
            up, ul = prev[k], (prev[k - 2] if k >= 2 else 0)
            if f == 1: line[k] = (line[k] + left) & 255
            elif f == 2: line[k] = (line[k] + up) & 255
            elif f == 3: line[k] = (line[k] + (left + up) // 2) & 255
            elif f == 4:
                pa, pb, pc = abs(up - ul), abs(left - ul), abs(left + up - 2 * ul)
                line[k] = (line[k] + (left if pa <= pb and pa <= pc else up if pb <= pc else ul)) & 255
        grid.extend(v / 400.0 for v in struct.unpack(">%dH" % w, bytes(line)))
        prev = line

    def h(x, y):                      # X from -2500, Y from 4096 down, 8 m a pixel (job 25)
        fi, fj = (x + 2500) / 8.0, (4096 - y) / 8.0
        i0, j0 = max(0, min(w - 2, int(fi))), max(0, min(w - 2, int(fj)))
        u, v = fi - i0, fj - j0
        return (grid[j0 * w + i0] * (1 - u) * (1 - v) + grid[j0 * w + i0 + 1] * u * (1 - v)
                + grid[(j0 + 1) * w + i0] * (1 - u) * v + grid[(j0 + 1) * w + i0 + 1] * u * v)
    return h


PYRAMIDS = {m["id"]: m for m in MON["monuments"] if m["kind"] == "pyramid"}
NAMES = {"khufu": "Khufu", "khafre": "Khafre", "menkaure": "Menkaure"}
HALF_V = math.atan(math.tan(math.radians(30)) * 9 / 16)    # half the height of a 60-degree view at 16:9


def ray_box(pa, pb, da, db, rect):
    """Where a ray from (pa, pb) along (da, db) first enters a rectangle; None if never."""
    a0, b0, a1, b1 = rect
    t0, t1 = 0.0, 1e9
    for p, d, lo, hi in ((pa, da, a0, a1), (pb, db, b0, b1)):
        if abs(d) < 1e-12:
            if p < lo or p > hi:
                return None
        else:
            u, v = (lo - p) / d, (hi - p) / d
            if u > v: u, v = v, u
            t0, t1 = max(t0, u), min(t1, v)
            if t0 > t1:
                return None
    return t0


def view(h, name, a, b, ground, houses, walls, skip=None, eye_up=EYE, facing=BEARING):
    eye = ground + eye_up
    x, y = to_world(a, b)
    out = dict(name=name, a=a, b=b, x=round(x, 1), y=round(y, 1), eye=round(eye, 2), pyramids=[])
    for pid in ("khufu", "khafre", "menkaure"):
        p = PYRAMIDS[pid]
        side = p["base"] if not isinstance(p["base"], list) else sum(p["base"]) / 2
        top = p["ground"] + p["height"]
        dx, dy = p["x"] - x, p["y"] - y
        d = math.hypot(dx, dy)
        bearing = math.degrees(math.atan2(dx, dy)) % 360
        rise = math.degrees(math.atan2(top - eye, d))
        near = d - side / 2
        foot = math.degrees(math.atan2(p["ground"] - eye, near))
        block = -90.0
        for k in range(1, 400):                         # the ground between
            t = k / 400.0
            if d * t >= near:
                break
            block = max(block, math.degrees(math.atan2(h(x + dx * t, y + dy * t) - eye, d * t)))
        by = "ground"
        la, lb = to_local(p["x"], p["y"])
        da, db = (la - a) / d, (lb - b) / d               # unit ray in the town's frame
        for hs in houses:
            if hs is skip:
                continue
            t = ray_box(a, b, da, db, hs["rect"])
            if t is not None and t > 0.3:
                ang = math.degrees(math.atan2(STREET + hs["front"] - eye, t))
                if ang > block:
                    block, by = ang, "houses"
        for rect, height in walls:
            t = ray_box(a, b, da, db, rect)
            if t is not None and t > 0.3:
                ang = math.degrees(math.atan2(STREET + height - eye, t))
                if ang > block:
                    block, by = ang, "walls"
        low = max(foot, block)
        off = (bearing - facing + 180) % 360 - 180
        if low >= rise:
            seen, share, by_txt = 0.0, 0.0, "hidden by the " + by
        else:
            seen = rise - low
            share = (math.tan(math.radians(rise)) - math.tan(math.radians(max(low, -math.degrees(HALF_V))))) \
                / (2 * math.tan(HALF_V))
            by_txt = ("foot hidden by the " + by) if block > foot else "whole"
        out["pyramids"].append(dict(pyramid=pid, distance=round(d), bearing=round(bearing, 1),
                                    off_street=round(off, 1), rises=round(rise, 2), seen=round(seen, 2),
                                    share=round(share, 3), note=by_txt))
    return out


# ---------------------------------------------------------------- drawing
INK, PAPER = "#3b2f1e", "#f4ead8"
COL = dict(fields="#b8c79a", mound="#e3cfa4", water="#8fb3c4", street="#efe2c4", desert="#eadbb6",
           h1="#c9a173", h2="#a97c50", h3="#7d5634", place="#d8c39a", red="#a0392b")


def svg_text(x, y, s, size=11, anchor="middle", colour=INK, extra=""):
    return '<text x="%.1f" y="%.1f" font-size="%s" text-anchor="%s" fill="%s"%s>%s</text>' % (x, y, size, anchor, colour, extra, s)


def poly(points, fill, stroke="none", sw=0.5, extra=""):
    return '<polygon points="%s" fill="%s" stroke="%s" stroke-width="%.2f"%s/>' % (
        " ".join("%.1f,%.1f" % p for p in points), fill, stroke, sw, extra)


def plan_svg(houses, views_):
    k = 3.0                                   # pixels a metre
    x0, x1, y0, y1 = 880, 1330, -560, -320    # the world window, metres
    m = 40
    Wd, Ht = int((x1 - x0) * k + 2 * m), int((y1 - y0) * k + 2 * m + 150)

    def P(a, b):
        x, y = to_world(a, b)
        return (m + (x - x0) * k, m + (y1 - y) * k)

    def R(rect):
        a0, b0, a1, b1 = rect
        return [P(a0, b0), P(a1, b0), P(a1, b1), P(a0, b1)]

    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" font-family="Georgia, serif">' % (Wd, Ht),
           '<title>The town below Giza, from above, to scale</title>',
           '<rect width="%d" height="%d" fill="%s"/>' % (Wd, Ht, PAPER),
           '<defs><clipPath id="c"><rect x="%d" y="%d" width="%.0f" height="%.0f"/></clipPath></defs>' % (m, m, (x1 - x0) * k, (y1 - y0) * k),
           '<g clip-path="url(#c)">',
           '<rect x="%d" y="%d" width="%.0f" height="%.0f" fill="%s"/>' % (m, m, (x1 - x0) * k, (y1 - y0) * k, COL["fields"])]
    for i in range(0, int((x1 - x0) / 20)):                         # furrows: the fields of Peret
        out.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%.0f" stroke="#a9ba8b" stroke-width="0.6"/>' % (
            m + i * 20 * k, m, m + i * 20 * k, m + (y1 - y0) * k))
    out.append(poly(R((CANAL[0], -400, CANAL[1], 400)), COL["water"]))
    ma0, mb0, ma1, mb1 = MOUND
    out.append(poly(R((CANAL[1], mb0 - 12, ma1 + 12, mb1 + 12)), COL["water"]))            # the ditch at the foot
    out.append(poly(R((CANAL[1], mb0 - 10, ma1 + 10, mb1 + 10)), "#d6c08f"))               # the slope
    out.append(poly(R(MOUND), COL["mound"], INK, 0.6))
    out.append(poly(R((MOUND[2], -1.5 - 1.5, 400, 1.5 + 1.5)), COL["mound"]))          # the dyke
    out.append(poly(R((MOUND[2], -5, 400, -3)), COL["water"]))                          # ditches
    out.append(poly(R((MOUND[2], 3, 400, 5)), COL["water"]))
    for s in STREETS + [ROAD]:
        if "b" in s:
            r = (s["a0"], s["b"] - s["width"] / 2, s["a1"], s["b"] + s["width"] / 2)
        else:
            r = (s["a"] - s["width"] / 2, s["b0"], s["a"] + s["width"] / 2, s["b1"])
        out.append(poly(R(r), COL["street"]))
    for p in PLACES:
        if p["kind"] in ("forecourt",):
            continue
        out.append(poly(R(p["rect"]), COL["place"] if p["kind"] != "square" else COL["street"], INK, 0.5,
                        ' stroke-dasharray="3 2"' if p["kind"] in ("square", "market") else ""))
    for hs in houses:
        out.append(poly(R(hs["rect"]), COL["h%d" % hs["storeys"]], INK, 0.35))
    sym = {"Shared well": ("#5f8fa8", 2.2), "Well in the court": ("#5f8fa8", 2.0), "Shared bread oven": ("#8a4a2a", 1.0),
           "Granary bin": ("#b07a4a", 1.4), "Granary bins, a pair": ("#b07a4a", 1.6), "Potter's kiln": ("#8a4a2a", 2.0),
           "Sycomore fig": ("#4f7a3a", 5.0), "Date palm": ("#4f7a3a", 3.0), "Tamarisk": ("#6f8a4a", 3.0),
           "Boat at the quay": ("#7d5634", 2.5), "Market stall under an awning": ("#d9b96a", 2.2),
           "Trough": ("#8a7a66", 1.0), "Shaduf over the ditch": ("#7d5634", 1.2), "Stone block, part-worked": ("#cfc8b8", 1.2)}
    for t in THINGS:
        if t["what"] in sym:
            c, r = sym[t["what"]]
            px, py = P(t["a"], t["b"])
            out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" fill-opacity="0.85" stroke="%s" stroke-width="0.4"/>' % (px, py, r * k, c, INK))
    # the walk and the view points
    s, e = P(-172, 0), P(WEST + 16, 0)
    out.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="2" stroke-dasharray="6 4"/>' % (s[0], s[1], e[0] + 40, e[1] - 2, COL["red"]))
    for i, v in enumerate(views_):
        if v["a"] > MOUND[2] + 100:
            continue
        px, py = P(v["a"], v["b"])
        out.append('<circle cx="%.1f" cy="%.1f" r="7" fill="%s"/>' % (px, py, COL["red"]))
        out.append(svg_text(px, py + 4, str(i + 1), 10, colour="#fff", extra=' font-weight="bold"'))
    # labels
    for txt, a, b, size in (("THE MAIN STREET, 6 m", -60, 1.2, 9), ("North street, 4 m", -135, 28, 8),
                            ("South street, 4 m", -135, -30, 8), ("the well square", -2, 22, 9),
                            ("landing and market", -166, 34, 9), ("canal", -193, 60, 9),
                            ("granary yard", -66, 60.5, 8), ("shrine", -9, 46, 8), ("stone-workers' yard", 111, 58, 8),
                            ("the headman's house", 99, -74.5, 8), ("potters' kilns", -125, -89, 8),
                            ("rubbish", -135, 89, 8), ("pens", 150, 34, 8), ("gardens", 150, -34, 8),
                            ("← the road to the Sphinx, on a dyke", 172, 8, 9), ("fields", 0, 105, 10), ("fields", 0, -105, 10)):
        px, py = P(a, b)
        out.append(svg_text(px, py, txt, size))
    out.append("</g>")
    # north, scale, key
    out.append('<path d="M%d %dl-7 18h14z" fill="%s"/>' % (Wd - 30, 14, INK))
    out.append(svg_text(Wd - 30, 46, "N", 12, extra=' font-weight="bold"'))
    yb = Ht - 130
    for i in range(5):
        out.append('<rect x="%.1f" y="%d" width="%.1f" height="6" fill="%s" stroke="%s" stroke-width="0.6"/>' % (m + i * 10 * k, yb, 10 * k, INK if i % 2 == 0 else PAPER, INK))
    for i in range(0, 6):
        out.append(svg_text(m + i * 10 * k, yb - 4, "%d%s" % (i * 10, " m" if i == 5 else ""), 10))
    keyx = m + 190
    for i, (lab, c) in enumerate((("one storey", COL["h1"]), ("two storeys", COL["h2"]), ("three storeys", COL["h3"]))):
        out.append('<rect x="%d" y="%d" width="14" height="10" fill="%s" stroke="%s" stroke-width="0.4"/>' % (keyx + i * 120, yb - 4, c, INK))
        out.append(svg_text(keyx + 20 + i * 120, yb + 5, lab, 10, "start"))
    out.append(svg_text(keyx + 380, yb + 5, "Red circles: the views in kit-list.md; 4 is on the roof that can be climbed.   Dashed red: the walk.", 10, "start"))
    lines = ["The town below Giza on the Sphinx road, from above, north up. %d houses on a mound 2 m above the fields; the main street runs at bearing 273 degrees" % len(houses),
             "to the Sphinx, 790 m off. The canal on the east, a ditch round the mound's foot, and one dyke road west: the walkable land ends at the water. Sizes from the-town.md (job 26).",
             "A plan for building, invented from Deir el-Medina, Amarna and Medinet Habu: no town of this time is known here. Drawn by make_plan.py, which also writes plan.json."]
    for i, t in enumerate(lines):
        out.append(svg_text(m, Ht - 92 + i * 16, t, 11, "start"))
    out.append("</svg>")
    return "\n".join(out) + "\n"


def wide_svg(h, views_):
    k = 0.45
    x0, x1, y0, y1 = -820, 1420, -1000, 200
    m = 40
    Wd, Ht = int((x1 - x0) * k + 2 * m), int((y1 - y0) * k + 2 * m + 110)

    def P(x, y):
        return (m + (x - x0) * k, m + (y1 - y) * k)

    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" font-family="Georgia, serif">' % (Wd, Ht),
           '<title>From the town to the Sphinx, with the pyramids, to scale</title>',
           '<rect width="%d" height="%d" fill="%s"/>' % (Wd, Ht, PAPER),
           '<defs><clipPath id="c"><rect x="%d" y="%d" width="%.0f" height="%.0f"/></clipPath></defs>' % (m, m, (x1 - x0) * k, (y1 - y0) * k),
           '<g clip-path="url(#c)">']
    cell = 16
    for j in range(int((y1 - y0) / cell)):
        y = y1 - (j + 0.5) * cell
        run_start, run_kind = None, None
        for i in range(int((x1 - x0) / cell) + 1):
            x = x0 + (i + 0.5) * cell
            kind = None if i == int((x1 - x0) / cell) else ("desert" if h(x, y) >= 17.5 else "fields")
            if kind != run_kind:
                if run_kind is not None:
                    px, py = P(x0 + run_start * cell, y1 - j * cell)
                    out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"/>' % (
                        px, py, (i - run_start) * cell * k + 0.3, cell * k + 0.3, COL[run_kind]))
                run_start, run_kind = i, kind
    for mon in MON["monuments"]:
        if mon.get("x") is None or mon.get("base") is None:
            continue
        bx = mon["base"] if not isinstance(mon["base"], list) else mon["base"][0]
        by = mon["base"] if not isinstance(mon["base"], list) else mon["base"][1]
        if mon["kind"] in ("cemetery", "ruin", "water"):
            continue
        cx, cy = P(mon["x"], mon["y"])
        fill = "#d9d2bf" if mon["kind"] in ("pyramid", "queen_pyramid") else "#b9a882"
        out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" stroke="%s" stroke-width="0.6"/>' % (
            cx - bx * k / 2, cy - by * k / 2, bx * k, by * k, fill, INK))
    for pid, lab in NAMES.items():
        p = PYRAMIDS[pid]
        cx, cy = P(p["x"], p["y"])
        out.append(svg_text(cx, cy + 4, lab, 11))
    sx, sy = P(310.9, -434)
    out.append(svg_text(sx, sy + 22, "the Sphinx", 10))
    # the town and the road
    a0, b0, a1, b1 = MOUND
    pts = [P(*to_world(a, b)) for a, b in ((a0, b0), (a1, b0), (a1, b1), (a0, b1))]
    out.append(poly(pts, COL["mound"], INK, 0.8))
    rs, re = P(*to_world(-172, 0)), P(*to_world(735, 5))
    out.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="2.2"/>' % (rs[0], rs[1], re[0], re[1], COL["red"]))
    for d in range(0, 901, 100):
        px, py = P(*to_world(-172 + d, 0))
        out.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="1"/>' % (px, py - 5, px, py + 5, COL["red"]))
        if d % 200 == 0:
            out.append(svg_text(px, py + 17, "%d m" % d, 9, colour=COL["red"]))
    tx, ty = P(TX, TY)
    out.append(svg_text(tx, ty - 30, "the town", 11))
    # sight lines from the start
    sxw, syw = to_world(-172, 0)
    for pid in NAMES:
        p = PYRAMIDS[pid]
        a, b = P(sxw, syw), P(p["x"], p["y"])
        out.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="0.6" stroke-dasharray="4 4"/>' % (a[0], a[1], b[0], b[1], INK))
    out.append("</g>")
    out.append('<path d="M%d %dl-7 18h14z" fill="%s"/>' % (Wd - 30, 14, INK))
    out.append(svg_text(Wd - 30, 46, "N", 12, extra=' font-weight="bold"'))
    yb = Ht - 96
    for i in range(5):
        out.append('<rect x="%.1f" y="%d" width="%.1f" height="6" fill="%s" stroke="%s" stroke-width="0.6"/>' % (m + i * 100 * k, yb, 100 * k, INK if i % 2 == 0 else PAPER, INK))
    out.append(svg_text(m + 500 * k, yb - 4, "500 m", 10)); out.append(svg_text(m, yb - 4, "0", 10))
    lines = ["The walk, in red: from the landing on the town's east side, up the main street and along the dyke road",
             "to the forecourt of the temples before the Sphinx, %d m, %.1f minutes at a walk." % (WALK_LEN, WALK_LEN / WALK / 60),
             "Pale: desert, above 17.5 m. Green: the fields, 15.5 m. Dashed: the lines of sight from the start.",
             "From make_plan.py, on job 25's ground."]
    for i, t in enumerate(lines):
        out.append(svg_text(m + 260, yb - 6 + i * 16, t, 11, "start"))
    out.append("</svg>")
    return "\n".join(out) + "\n"


def main():
    houses = build_houses()
    place_things(houses)
    h = read_height()
    walls = [((70.0, -71.0, 128.0, -31.0), 3.0), ((-76.0, 31.0, -56.0, 55.0), 3.0)]
    climb = next(hs for hs in houses if hs.get("climb"))
    road_end = 735.0
    views_ = [
        view(h, "The landing, where Moses starts", -172, 0, STREET, houses, walls),
        view(h, "In the main street, east part", -100, 0, STREET, houses, walls),
        view(h, "The well square, its east side", -22, 5, STREET, houses, walls),
        view(h, "On the roof that can be climbed", (climb["rect"][0] + climb["rect"][2]) / 2,
             (climb["rect"][1] + climb["rect"][3]) / 2, STREET + ROOF_LEVEL[2], houses, walls, skip=climb),
        view(h, "The west edge of the town", WEST + 8, 0, STREET, houses, walls),
        view(h, "Halfway along the road", 420, 0, DYKE, houses, walls),
        view(h, "The temple forecourt, where the walk ends", road_end, 5, h(*to_world(road_end, 5)), houses, walls),
    ]
    walk_pts = [(-172, 0), (WEST + 16, 0), (road_end, 5)]
    walk_len = sum(math.hypot(q[0] - p[0], q[1] - p[1]) for p, q in zip(walk_pts, walk_pts[1:]))
    global WALK_LEN
    WALK_LEN = walk_len
    in_town = WEST + 16 + 172
    plan = dict(
        about="The plan of the town below Giza (job 27). Made by make_plan.py from job 25's ground and job 26's sizes. Invented: no town of this time is known here.",
        frame=dict(a="metres west along the main street from the town's middle (bearing 273)",
                   b="metres north of the main street's middle line (bearing 3)",
                   origin=[TX, TY], to_world="x = %.1f + a*(%.5f) + b*(%.5f);  y = %.1f + a*(%.5f) + b*(%.5f)" % (TX, W[0], N[0], TY, W[1], N[1]),
                   world="job 25's frame: metres east and north of the middle of the Great Pyramid's base"),
        heights=dict(fields=FIELDS, street=STREET, dyke=DYKE, house_front_above_street=FRONT,
                     roof_level_above_street=ROOF_LEVEL, note="metres above sea level, except where 'above street'"),
        mound=dict(rect=MOUND, top=STREET, slope="down 2 m to the fields over 10 m on every side"),
        canal=dict(a=CANAL, depth=2.0, note="runs north-south past the town's east side; invented"),
        dyke=dict(a=[MOUND[2], road_end - 40], top_width=4.0, top=DYKE, ditches="a ditch 2 m wide and 1 m deep at its foot on each side"),
        streets=STREETS + [ROAD], places=PLACES, houses=houses, things=THINGS,
        walk=dict(points=walk_pts, length=round(walk_len), minutes=round(walk_len / WALK / 60, 1),
                  in_town=in_town, note="at 1.3 m a second"),
        edges=["Water on the east (the canal) and at the foot of the mound on the north and south (ditches)",
               "Along the dyke road: a ditch on each side",
               "At the west: the walls of the temples, the Sphinx's enclosure wall, and the rising desert behind them (seen, not climbed)"],
        views=views_)
    with open(os.path.join(HERE, "plan.json"), "w", encoding="utf-8") as f:
        json.dump(plan, f, indent=1, ensure_ascii=False)
    with open(os.path.join(HERE, "plan.svg"), "w", encoding="utf-8") as f:
        f.write(plan_svg(houses, views_))
    with open(os.path.join(HERE, "plan-wide.svg"), "w", encoding="utf-8") as f:
        f.write(wide_svg(h, views_))

    counts = {}
    for hs in houses:
        counts[(hs["kind"], hs["storeys"])] = counts.get((hs["kind"], hs["storeys"]), 0) + 1
    print("houses:", len(houses), counts)
    print("walk: %.0f m, %.1f min; in town %.0f m, %.1f min" % (walk_len, walk_len / WALK / 60, in_town, in_town / WALK / 60))
    print("road end ground %.2f" % h(*to_world(road_end, 5)))
    for i, v in enumerate(views_):
        print("\n%d. %s (a %.0f, b %.0f; eye %.1f m)" % (i + 1, v["name"], v["a"], v["b"], v["eye"]))
        for p in v["pyramids"]:
            print("   %-8s %5d m  bearing %5.1f (off street %+5.1f)  rises %4.1f  seen %4.1f  share %4.0f%%  %s" % (
                NAMES[p["pyramid"]], p["distance"], p["bearing"], p["off_street"], p["rises"], p["seen"], p["share"] * 100, p["note"]))


if __name__ == "__main__":
    main()
