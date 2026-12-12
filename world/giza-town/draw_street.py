#!/usr/bin/env python3
"""Draw a street of the town below Giza for job 26: a plan and a section, to scale.

Plain Python 3, no packages. Writes street-plan.svg and street-section.svg next
to this file. Every size comes from SIZES, which is the table in the-town.md:
change a size there and here together.
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))

# The table of sizes, in metres (see the-town.md for the sources).
SIZES = dict(
    main_street=6.0,        # Medinet Habu's street 6.5 m; Amarna's cross streets 1.5-10 m
    lane=1.2,               # Deir el-Medina's lanes about 1 m; Medinet Habu's alley 1.6 m
    wall_outer=0.36,        # one brick's length; Amarna Workmen's Village 0.35 m
    wall_inner=0.18,        # one brick's width; Amarna partitions 0.13 m
    small_front=5.0,        # small house frontage: Deir el-Medina 5-6 m, Amarna village 4.9 m
    small_depth=12.0,       # depth: Amarna village 10 m, Deir el-Medina 15 m (Badawy)
    mid_front=10.0,         # middling house: Amarna villa core about 10 m square
    mid_depth=12.0,
    room_ceiling=2.5,       # Deir el-Medina front room, about 2.5 m
    hall_ceiling=3.6,       # the main room is the tallest, with windows under its roof (guess)
    roof=0.35,              # beams about 0.2 m, matting and mud 0.10-0.25 m
    parapet=0.6,            # not found anywhere: a guess
    door_w=0.85, door_h=1.9,  # Hatiay at Amarna 0.70 x 1.88; Deir el-Medina about 1.0 wide
    window_w=0.4, window_h=0.5, window_sill=2.0,  # one at Deir el-Medina, 0.37 x 0.50
    column_shaft=0.28, column_base=0.55,  # Deir el-Medina 0.30 on 0.60; Medinet Habu 0.28
    step_down=0.3,          # a small house's floor, below the street (Deir el-Medina 0.10-0.50)
    step_up=0.3,            # a better house's floor, above the street (Amarna's podium)
    oven=0.8,               # Deir el-Medina oven 0.80 m across at the base
    stair_w=0.7,            # Kahun's stairs 0.64-0.71 m wide; risers 0.20, treads 0.30 (Amarna)
    lit_clos=(1.7, 0.8, 0.75),
)
S = SIZES

INK = "#3b2f1e"
WALL = "#b98b5e"
WALL_CUT = "#8a5a3a"
PAPER = "#f4ead8"
STREET = "#e6d3ad"
WHITE = "#fbf8f0"
RED = "#a0392b"
FONT = 'font-family="Georgia, serif"'


def svg_open(w, h, title):
    return ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" %s font-size="12">' % (w, h, FONT),
            '<title>%s</title>' % title, '<rect width="%d" height="%d" fill="%s"/>' % (w, h, PAPER)]


def text(x, y, s, anchor="middle", size=12, colour=INK, extra=""):
    return '<text x="%.1f" y="%.1f" text-anchor="%s" font-size="%d" fill="%s"%s>%s</text>' % (x, y, anchor, size, colour, extra, s)


def scale_bar(x, y, k, metres=5, label_every=1):
    out = []
    for i in range(metres):
        out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="6" fill="%s" stroke="%s" stroke-width="0.6"/>'
                   % (x + i * k, y, k, INK if i % 2 == 0 else PAPER, INK))
    for i in range(0, metres + 1, label_every):
        out.append(text(x + i * k, y - 4, "%d%s" % (i, " m" if i == metres else ""), size=11))
    return out


# --------------------------------------------------------------------- the plan

def plan():
    k = 22.0                      # pixels a metre
    L = 40.0                      # metres of street drawn
    m = 50                        # margin
    north_depth = S["small_depth"]
    south_depth = S["mid_depth"]
    H = north_depth + S["main_street"] + south_depth
    W = int(L * k + 2 * m)
    Ht = int(H * k + 2 * m + 120)
    out = svg_open(W, Ht, "A stretch of the main street, from above, to scale")

    def X(x):
        return m + x * k

    def Y(y):                     # y = 0 at the north edge of the drawing, growing south
        return m + 20 + y * k

    def rect(x, y, w, h, fill, stroke=INK, sw=0.8, extra=""):
        return '<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" stroke="%s" stroke-width="%.1f"%s/>' % (
            X(x), Y(y), w * k, h * k, fill, stroke, sw, extra)

    sy0 = north_depth                       # the street's north edge
    sy1 = north_depth + S["main_street"]    # its south edge
    out.append(rect(0, sy0, L, S["main_street"], STREET, stroke="none"))
    out.append(text(X(L / 2), Y(sy0 + 1.9),
                    "THE MAIN STREET, %.0f m wide: beaten earth, no drain" % S["main_street"], size=13))
    out.append(text(X(0.4), Y(sy0 + S["main_street"] / 2) + 4, "← west: the Sphinx, then Khafre", anchor="start", size=11, colour=RED))
    out.append(text(X(L - 0.4), Y(sy0 + S["main_street"] / 2) + 4, "east: the sun rises behind →", anchor="end", size=11, colour=RED))

    wo, wi = S["wall_outer"], S["wall_inner"]

    # North side: a row of small houses, Deir el-Medina's order of rooms, doors on the street.
    n_houses = int(L // S["small_front"])
    lane_at = 4                              # a lane after the fourth house
    x = 0.0
    for i in range(n_houses):
        if i == lane_at:
            out.append(rect(x, 0, S["lane"], north_depth, STREET, stroke="none"))
            out.append(text(X(x + S["lane"] / 2), Y(north_depth / 2), "lane %.1f m" % S["lane"], size=10,
                            extra=' transform="rotate(-90 %.1f %.1f)"' % (X(x + S["lane"] / 2), Y(north_depth / 2))))
            x += S["lane"]
        w = S["small_front"]
        if x + w > L:
            break
        # outer walls
        out.append(rect(x, 0, w, north_depth, WALL))
        out.append(rect(x + wo, wo, w - 2 * wo, north_depth - 2 * wo, WHITE, sw=0.6))
        # rooms from the street (south) inward: front room 3.2 m, main room 4.2 m, small room 1.8 m, kitchen
        depths = [3.2, 4.2, 1.8]
        y = north_depth - wo
        names = ["front room", "main room", "store", "kitchen"]
        for j, d in enumerate(depths):
            y -= d
            out.append(rect(x + wo, y - wi, w - 2 * wo, wi, WALL, sw=0.4))
            # door through the partition, alternating sides
            dx = x + wo + 0.3 if j % 2 == 0 else x + w - wo - 0.3 - 0.75
            out.append(rect(dx, y - wi, 0.75, wi, WHITE, stroke="none"))
            y -= wi
        # labels
        ys = [north_depth - wo - 3.2 / 2, north_depth - wo - 3.2 - wi - 4.2 / 2 + 1.0, north_depth - wo - 3.2 - 4.2 - 2 * wi - 0.9, wo + 1.0]
        for nm, yy in zip(names, ys):
            out.append(text(X(x + w / 2), Y(yy) + 3, nm, size=9))
        # front door on the street, at one corner
        out.append(rect(x + wo + 0.4, north_depth - wo, S["door_w"], wo, RED, stroke="none"))
        # lit clos in the front room
        lc = S["lit_clos"]
        out.append(rect(x + w - wo - lc[0] - 0.2, north_depth - wo - lc[1] - 0.2, lc[0], lc[1], "#e8dcc2", sw=0.5))
        # column in the main room
        cy = north_depth - wo - 3.2 - wi - 4.2 / 2
        out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#c9bba0" stroke="%s" stroke-width="0.5"/>' % (X(x + w / 2), Y(cy), S["column_base"] / 2 * k, INK))
        # divan along the back wall of the main room
        out.append(rect(x + wo + 0.3, north_depth - wo - 3.2 - wi - 4.2 + 0.05, w - 2 * wo - 0.6, 0.6, "#e8dcc2", sw=0.4))
        # oven and stair in the kitchen
        out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#c79a6a" stroke="%s" stroke-width="0.5"/>' % (X(x + w - wo - 0.6), Y(wo + 0.6), S["oven"] / 2 * k, INK))
        out.append(rect(x + wo, wo, S["stair_w"], 2.4, "none", sw=0.5))
        for s_ in range(8):
            out.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="0.4"/>' % (X(x + wo), Y(wo + 0.3 * s_), X(x + wo + S["stair_w"]), Y(wo + 0.3 * s_), INK))
        x += w

    # South side: one middling house in its walled court, then a row of small houses.
    x = 1.0
    mw, md = S["mid_front"], S["mid_depth"]
    court = 6.0
    out.append(rect(x, sy1, mw + court, md, "#e2d4b4", extra=' stroke-dasharray="0"'))
    out.append(rect(x + wo, sy1 + wo, mw + court - 2 * wo, md - 2 * wo, "#eadfc4", sw=0.5))
    out.append(text(X(x + court / 2), Y(sy1 + md / 2), "court", size=10))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#a9c3c9" stroke="%s" stroke-width="0.6"/>' % (X(x + court / 2), Y(sy1 + md - 2.5), 0.8 * k, INK))
    out.append(text(X(x + court / 2), Y(sy1 + md - 2.5) + 22, "well", size=9))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#4f7a3a" fill-opacity="0.35" stroke="#4f7a3a"/>' % (X(x + 1.6), Y(sy1 + 2.4), 1.6 * k))
    out.append(text(X(x + 1.6), Y(sy1 + 2.4) + 3, "tree", size=9))
    out.append(rect(x + court - 1.2, sy1, 1.2, wo, RED, stroke="none"))            # gate on the street
    hx = x + court
    out.append(rect(hx, sy1, mw, md, WALL))
    out.append(rect(hx + wo, sy1 + wo, mw - 2 * wo, md - 2 * wo, WHITE, sw=0.6))
    # broad front hall, square central hall with four columns, private rooms behind
    out.append(rect(hx + wo, sy1 + wo + 2.6, mw - 2 * wo, wi, WALL, sw=0.4))
    out.append(rect(hx + wo, sy1 + wo + 2.6 + wi + 5.4, mw - 2 * wo, wi, WALL, sw=0.4))
    out.append(rect(hx + wo + 3.4, sy1 + wo + 2.6 + wi, wi, 5.4, WALL, sw=0.4))
    for cx_, cy_ in ((hx + 5.3, sy1 + 4.9), (hx + 8.1, sy1 + 4.9), (hx + 5.3, sy1 + 7.3), (hx + 8.1, sy1 + 7.3)):
        out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#c9bba0" stroke="%s" stroke-width="0.5"/>' % (X(cx_), Y(cy_), S["column_base"] / 2 * k, INK))
    out.append(text(X(hx + mw / 2), Y(sy1 + 1.6), "broad hall", size=9))
    out.append(text(X(hx + 6.7), Y(sy1 + 6.2), "central hall", size=9))
    out.append(text(X(hx + 1.8), Y(sy1 + 6.2), "stair, stores", size=9))
    out.append(text(X(hx + mw / 2), Y(sy1 + 10.4), "private rooms", size=9))
    out.append(rect(hx - wo, sy1 + 1.0, wo, S["door_w"], RED, stroke="none"))   # door from the court
    out.append(text(X(x + (mw + court) / 2), Y(sy1 + md) + 14, "a middling house in its walled court, %.0f × %.0f m" % (mw + court, md), size=10))
    # small houses on the south side after a lane
    x2 = x + mw + court + S["lane"]
    out.append(rect(x + mw + court, sy1, S["lane"], south_depth, STREET, stroke="none"))
    while x2 + S["small_front"] <= L:
        w = S["small_front"]
        out.append(rect(x2, sy1, w, south_depth, WALL))
        out.append(rect(x2 + wo, sy1 + wo, w - 2 * wo, south_depth - 2 * wo, WHITE, sw=0.6))
        for yy in (3.2, 3.2 + wi + 4.2, 3.2 + 4.2 + 2 * wi + 1.8):
            out.append(rect(x2 + wo, sy1 + wo + yy, w - 2 * wo, wi, WALL, sw=0.4))
        out.append(rect(x2 + w - wo - 0.4 - S["door_w"], sy1, S["door_w"], wo, RED, stroke="none"))
        out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#c79a6a" stroke="%s" stroke-width="0.5"/>' % (X(x2 + 0.9), Y(sy1 + south_depth - 0.9), S["oven"] / 2 * k, INK))
        x2 += w

    # Things in the street: water jars by doors, a donkey, a man for scale.
    for jx in (2.6, 12.0, 23.4, 33.2):
        out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#b07a4a" stroke="%s" stroke-width="0.4"/>' % (X(jx), Y(sy0 + 0.45), 0.3 * k, INK))
    out.append(rect(18.0, sy0 + 3.9, 1.6, 0.5, "#8c7a66", sw=0.4))
    out.append(text(X(18.8), Y(sy0 + 5.05), "donkey", size=9))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>' % (X(22.0), Y(sy0 + 4.2), 0.25 * k, INK))
    out.append(text(X(22.0), Y(sy0 + 5.05), "a man", size=9))

    # North arrow, scale, key.
    out.append('<path d="M%.1f %.1fl-7 18h14z" fill="%s"/>' % (W - 30, 14, INK))
    out.append(text(W - 30, 46, "N", size=12, extra=' font-weight="bold"'))
    out += scale_bar(m, Ht - 100, k, metres=5)
    key = ["Walls in brown: outer walls %.2f m (one brick's length), partitions %.2f m. Red: doors, %.2f m wide." % (wo, wi, S["door_w"]),
           "North side: houses of %.0f × %.0f m in Deir el-Medina's order of rooms: front room with its raised platform, main room with a column" % (S["small_front"], S["small_depth"]),
           "and a low divan, a store, and a kitchen at the back with an oven and a stair to the roof. South side: a middling house in Amarna's shape.",
           "The sizes are the table in the-town.md. Drawn by draw_street.py. A study of sizes, not the town's plan: that is job 27."]
    for i, t in enumerate(key):
        out.append(text(m, Ht - 66 + i * 16, t, anchor="start", size=11))
    out.append("</svg>")
    return "\n".join(out) + "\n"


# ------------------------------------------------------------------ the section

def section():
    k = 40.0
    m = 50
    north_d, street, south_d = 6.0, S["main_street"], 6.0   # how much of each house is cut
    L = north_d + street + south_d
    ground_y = 360
    W = int(L * k + 2 * m + 90)
    Ht = 580
    out = svg_open(W, Ht, "Across the main street, looking west toward the pyramids, to scale")

    def X(x):
        return m + x * k

    def Y(z):
        return ground_y - z * k

    def box(x0, z0, x1, z1, fill, stroke=INK, sw=0.8, extra=""):
        return '<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" stroke="%s" stroke-width="%.1f"%s/>' % (
            X(x0), Y(z1), (x1 - x0) * k, (z1 - z0) * k, fill, stroke, sw, extra)

    out.append('<rect x="0" y="0" width="%d" height="%.1f" fill="#dfe6ea"/>' % (W, Y(0)))
    out.append(box(-2, -1.4, L + 4, 0, "#cbb48a", stroke="none"))
    out.append(text(X(L), Y(-1.15), "the town's mound, about 2 m above the fields", anchor="end", size=11))

    wo, wi = S["wall_outer"], S["wall_inner"]
    st = -S["step_down"]
    # South-side house (left, looking west): one storey with a roof terrace, its floor a step
    # below the street. The cut runs through its main room.
    x0, x1 = 0.0, north_d
    out.append(box(x0 + wi, st, x1 - wo, 0, "#dfe6ea", stroke="none"))            # the room's floor below the mound
    hall = S["hall_ceiling"]
    out.append(box(x0, st, x1, st + 0.05, "#e8dcc2", sw=0.3))                      # floor
    out.append(box(x1 - wo, st, x1, st + hall + S["roof"] + S["parapet"], WALL_CUT))  # street wall
    out.append(box(x0, st, x0 + wi, st + hall + S["roof"], WALL_CUT))                # inner wall
    out.append(box(x0, st + hall, x1 - wo, st + hall + S["roof"], "#9c8156"))        # roof
    for bx in (0.5, 1.6, 2.7, 3.8, 4.9):
        out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#6b5634"/>' % (X(bx), Y(st + hall + 0.1), 0.1 * k))
    out.append(box(x1 - wo, st + S["window_sill"] + 0.9, x1, st + S["window_sill"] + 0.9 + S["window_h"], WHITE, sw=0.5))
    out.append(text(X(x1 - wo) - 6, Y(st + S["window_sill"] + 1.15), "window", anchor="end", size=10))
    out.append(box(x0 + 2.6, st, x0 + 2.6 + S["column_shaft"], st + hall, "#c9bba0", sw=0.5))   # column
    out.append(box(x0 + 2.6 - 0.14, st, x0 + 2.6 + S["column_shaft"] + 0.14, st + 0.15, "#e8dcc2", sw=0.5))
    out.append(box(x0 + wi, st, x0 + wi + 0.7, st + 0.2, "#e8dcc2", sw=0.4))            # divan
    out.append(box(x0 + wi, st, x1 - wo, st + 1.1, "none", stroke="#ffffff", sw=1.2, extra=' stroke-dasharray="3 2"'))
    out.append(text(X(1.9), Y(st + 1.3), "white dado to about 1.1 m", size=9))
    # reed shelter on the roof
    rz = st + hall + S["roof"]
    out.append(box(0.6, rz, 3.0, rz + 1.9, "none", stroke="#8a7a3a", sw=1.0))
    out.append('<path d="M%.1f %.1fL%.1f %.1f" stroke="#8a7a3a" stroke-width="3"/>' % (X(0.4), Y(rz + 1.95), X(3.2), Y(rz + 1.95)))
    out.append(text(X(1.8), Y(rz + 1.0), "reed shelter", size=10))
    out.append(box(x1 - wo - 0.25, rz, x1 - wo, rz + S["parapet"], WALL_CUT, sw=0.5))
    out.append(text(X(3.0), Y(st + hall / 2 + 0.5), "main room", size=11))
    out.append(text(X(3.0), Y(st + hall / 2 + 0.1), "ceiling %.1f m" % hall, size=10))

    # The street.
    sx0, sx1 = north_d, north_d + street
    # a man, 1.65 m, and his eye at 1.6 m
    mx = sx0 + 2.2
    out.append(box(mx - 0.18, 0, mx + 0.18, 1.45, "#6b5634", stroke="none"))
    out.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#6b5634"/>' % (X(mx), Y(1.53), 0.12 * k))
    out.append(text(X(mx), Y(1.9), "a man, 1.65 m", size=10))
    # a donkey with water jars
    dx = sx0 + 4.0
    out.append(box(dx - 0.55, 0.55, dx + 0.55, 1.05, "#8c7a66", stroke="none"))
    out.append(box(dx - 0.5, 0, dx - 0.4, 0.55, "#8c7a66", stroke="none"))
    out.append(box(dx + 0.4, 0, dx + 0.5, 0.55, "#8c7a66", stroke="none"))
    out.append(text(X(dx), Y(1.35), "donkey", size=10))
    out.append(text(X(sx0 + street / 2), Y(0) + 26, "the main street, %.0f m" % street, size=12))
    # dimension line across the street
    out.append('<path d="M%.1f %.1fH%.1f" stroke="%s" stroke-width="0.8" marker-start="url(#a)" marker-end="url(#a)"/>' % (X(sx0), Y(0) + 9, X(sx1), INK))

    # North-side house (right): two storeys, the kind of town house tomb paintings show.
    st = S["step_up"]
    x0 = sx1
    x1 = x0 + south_d
    f1 = S["room_ceiling"]
    out.append(box(x0, 0, x0 + wo, st + f1 + S["roof"] + 2.5 + S["roof"] + S["parapet"], WALL_CUT))   # street wall
    out.append(box(x1 - wi, 0, x1, st + f1 + S["roof"] + 2.5 + S["roof"], WALL_CUT))
    out.append(box(x0 + wo, st, x1 - wi, st + 0.05, "#e8dcc2", sw=0.3))
    out.append(box(x0 + wo, st + f1, x1 - wi, st + f1 + S["roof"], "#9c8156"))
    up = st + f1 + S["roof"]
    out.append(box(x0 + wo, up + 2.5, x1 - wi, up + 2.5 + S["roof"], "#9c8156"))
    # door on the street, with its step
    out.append(box(x0, st, x0 + wo, st + S["door_h"], RED, stroke="none"))
    out.append(box(x0 - 0.3, 0, x0, st, "#cbb48a", sw=0.5))
    out.append(text(X(x0) - 8, Y(2.95), "door %.2f × %.1f m," % (S["door_w"], S["door_h"]), anchor="end", size=10))
    out.append(text(X(x0) - 8, Y(2.62), "frame painted red", anchor="end", size=10))
    out.append(box(x0, up + S["window_sill"] - 0.2, x0 + wo, up + S["window_sill"] - 0.2 + S["window_h"], WHITE, sw=0.5))
    out.append(text(X(x0 + 3.0), Y(st + f1 / 2), "ground floor %.1f m" % f1, size=11))
    out.append(text(X(x0 + 3.0), Y(up + 1.25), "upper floor 2.5 m", size=11))
    rz2 = up + 2.5 + S["roof"]
    out.append(box(x0 + wo, rz2, x0 + wo + 0.25, rz2 + S["parapet"], WALL_CUT, sw=0.5))
    # a round granary on the roof, as in the painting of Djehutynefer's house
    gx = x0 + 3.6
    out.append('<path d="M%.1f %.1fv%.1fa%.1f %.1f 0 0 1 %.1f 0v%.1fz" fill="%s" stroke="%s" stroke-width="0.6"/>' % (
        X(gx - 0.8), Y(rz2), -1.4 * k, 0.8 * k, 0.8 * k, 1.6 * k, 1.4 * k, WALL, INK))
    out.append(text(X(gx), Y(rz2 + 2.5), "granary (size a guess)", size=10))

    # heights
    def dim(x, z0, z1, label, side=1):
        xx = X(x)
        o = ['<path d="M%.1f %.1fV%.1f" stroke="%s" stroke-width="0.6" marker-start="url(#a)" marker-end="url(#a)"/>' % (xx, Y(z0), Y(z1), INK)]
        o.append(text(xx + 6 * side, (Y(z0) + Y(z1)) / 2 + 4, label, anchor="start" if side > 0 else "end", size=10))
        return o
    tall_n = -S["step_down"] + hall + S["roof"] + S["parapet"]
    tall_s = rz2 + S["parapet"]
    out += dim(north_d + 0.25, 0, tall_n, "%.1f m" % tall_n)
    out += dim(L + 0.5, 0, tall_s, "%.1f m" % tall_s)

    out.insert(3, '<defs><marker id="a" viewBox="0 0 10 10" refX="5" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0 2L10 5L0 8z" fill="%s"/></marker></defs>' % INK)
    out += scale_bar(m, Ht - 128, k, metres=5)
    key = ["Across the main street, looking west toward the Sphinx and the pyramids. Left, the south side: a one-storey house, cut through its main room,",
           "with a roof terrace and a reed shelter; its floor is %.1f m below the street. Right, the north side: a two-storey house, its floor %.1f m above the street." % (S["step_down"], S["step_up"]),
           "Walls %.2f m and %.2f m; roof of palm beams, matting and mud, %.2f m; parapet %.1f m (a guess)." % (wo, wi, S["roof"], S["parapet"]),
           "Sizes from the table in the-town.md, drawn by draw_street.py.",
           "In Peret the sun rises behind the viewer and to the left. For the first hour the street lies in shade; the right-hand fronts are lit from the top down."]
    for i, t in enumerate(key):
        out.append(text(m, Ht - 96 + i * 16, t, anchor="start", size=11))
    out.append("</svg>")
    return "\n".join(out) + "\n"


def main():
    with open(os.path.join(HERE, "street-plan.svg"), "w", encoding="utf-8") as f:
        f.write(plan())
    with open(os.path.join(HERE, "street-section.svg"), "w", encoding="utf-8") as f:
        f.write(section())
    print("wrote street-plan.svg and street-section.svg")


if __name__ == "__main__":
    main()
