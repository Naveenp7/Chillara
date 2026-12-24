"""Vehicles that fill in part by part, World decorations, hats and festival pieces.
blender -b -P render_extras.py -- OUT [--only scooter,kite] [--frames 0,5,10]"""
import argparse
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

PARTS = 10     # a vehicle is owned in ten steps


# ------------------------------------------------------------- vehicles
# Each builder returns PARTS empties. Frame k shows k parts painted and the
# rest as a pale glassy outline.

def wheel(p, x, r, w, hub="#F4F6F8", y=0):
    k = empty("wheel", p, (x, y, r))
    t = clay("tyre", "#2F3947", rough=.7, coat=.1)
    prof = [(r * .62, -w), (r * .9, -w), (r, -w * .55), (r, w * .55), (r * .9, w), (r * .62, w), (r * .62, -w)]
    lathe("tyre", prof, k, t, rot=(math.pi / 2, 0, 0), seg=48)
    lathe("rim", [(0, -w * .5), (r * .5, -w * .6), (r * .64, -w * .8), (r * .64, w * .8), (r * .5, w * .6), (0, w * .5)], k,
          clay("rim", hub, metal=.3, rough=.3), rot=(math.pi / 2, 0, 0), seg=48)
    ball("cap", r * .2, k, clay("cap", "#FFB81C", metal=.2, rough=.3), (0, -w * .75, 0), (1, .5, 1), seg=20)
    return k


def scooter():
    reset(600, 4.3, (0, 0, 1.28), 9)
    r = empty("r")
    r.rotation_euler = (0, 0, -.42)
    body, cream = "#14A8A0", "#FFF1D6"
    P = [empty("part", r) for _ in range(PARTS)]
    wheel(P[0], -1.15, .44, .15)
    wheel(P[1], 1.15, .44, .15)
    # Floor board.
    solid("floor", [(-.55, 0), (.72, 0), (.86, .12), (.80, .22), (-.60, .22)], .62, P[2], clay("fl", "#2F3947", rough=.6), .06, (0, 0, .42))
    # Rear shell.
    ball("shell", 1, P[3], clay("b", body, coat=.7), (-.98, 0, .86), (.80, .44, .50), seg=56,
         shape=lambda x, y, z: (x * (1 - .12 * z), y, max(-.62, z)))
    solid("trim", [(-.5, -.04), (.42, -.04), (.42, .04), (-.5, .04)], .92, P[3], clay("tr", cream), .03, (-.98, 0, .78))
    # Seat.
    ball("seat", 1, P[4], clay("seat", "#7A3B22", rough=.55, bump=.1), (-.84, 0, 1.36), (.68, .31, .17), seg=48)
    ball("seat2", 1, P[4], clay("seat", "#8E4930", rough=.55, bump=.1), (-1.18, 0, 1.44), (.34, .29, .15), seg=40)
    # Front shield and its fork.
    tube("shield", [(.72, 0, .52), (.98, 0, .9), (.86, 0, 1.4), (.70, 0, 1.78)], [.30, .36, .33, .20], P[5], clay("b", body, coat=.7), scale=(1, .95, 1))
    tube("fork", [(1.15, 0, .46), (1.02, 0, .8), (.9, 0, 1.2)], [.09, .10, .10], P[5], clay("fk", "#E9EDF1", metal=.4, rough=.3))
    # Front mudguard.
    ball("guard", 1, P[6], clay("b", body, coat=.7), (1.15, 0, .52), (.60, .24, .56), seg=48, shape=lambda x, y, z: (x, y, max(.12, z)))
    # Handle and mirrors.
    grip, chrome = clay("gr", "#2F3947"), clay("ch", "#E9EDF1", metal=.5, rough=.25)
    tube("bar", [(.62, -.66, 1.96), (.70, -.3, 1.90), (.70, .3, 1.90), (.62, .66, 1.96)], [.055] * 4, P[7], chrome)
    for s in (-1, 1):
        tube("grip", [(.62, s * .52, 1.945), (.61, s * .62, 1.955), (.60, s * .74, 1.965)], [.085] * 3, P[7], grip)
        tube("stem", [(.70, s * .34, 1.92), (.74, s * .42, 2.12), (.70, s * .48, 2.30)], [.025] * 3, P[7], chrome)
        ball("mirror", .16, P[7], chrome, (.70, s * .50, 2.38), (.35, 1, .8), seg=28)
    # Head lamp.
    ball("head", 1, P[8], clay("b", body, coat=.7), (.78, 0, 1.90), (.32, .30, .26), seg=40)
    ball("lamp", .19, P[8], clay("lm", "#FFF3C4", emit=.7, bump=0), (1.0, 0, 1.92), (.55, 1, 1), seg=28)
    # Tail light, carrier, number plate.
    ball("tail", .13, P[9], clay("tl", "#E8432E", emit=.35, coat=.8), (-1.74, 0, .98), (.6, 1.5, .8), seg=24)
    tube("rack", [(-1.40, -.2, 1.52), (-1.85, -.2, 1.56), (-1.85, .2, 1.56), (-1.40, .2, 1.52)], [.035] * 4, P[9], chrome)
    solid("plate", [(-.2, -.09), (.2, -.09), (.2, .09), (-.2, .09)], .03, P[9], clay("pl", "#FFFFFF"), .02, (-1.80, 0, .74), (0, 0, -math.pi / 2))
    return P


def car():
    reset(600, 4.9, (0, 0, 1.12), 11)
    r = empty("r")
    r.rotation_euler = (0, 0, -.46)
    red = "#E8574A"
    P = [empty("part", r) for _ in range(PARTS)]
    for i, x in enumerate((-1.12, 1.12)):
        for y in (-.74, .74):
            wheel(P[i], x, .42, .15, y=y)
    solid("floor", [(-1.8, 0), (1.8, 0), (1.9, .14), (-1.9, .14)], 1.36, P[2], clay("fl", "#3A4656", rough=.6), .08, (0, 0, .34))
    paint = clay("p", red, coat=.8, bump=.02)
    # Boot, middle, bonnet: three rounded loaves.
    def loaf(part, x, z, sx, sz, flat=-.75):
        ball("loaf", 1, part, paint, (x, 0, z), (sx, .86, sz), seg=64,
             shape=lambda a, b, c: (math.copysign(abs(a) ** .62, a), math.copysign(abs(b) ** .55, b), max(flat, math.copysign(abs(c) ** .7, c))))
    loaf(P[3], -1.30, .80, .74, .42)
    loaf(P[4], 0, .78, .92, .42)
    loaf(P[5], 1.28, .76, .76, .38)
    # Cabin roof on pillars, then glass.
    ball("roof", 1, P[6], clay("rf", "#FFF1D6", coat=.6), (-.18, 0, 1.70), (1.0, .72, .17), seg=56,
         shape=lambda a, b, c: (math.copysign(abs(a) ** .6, a), math.copysign(abs(b) ** .6, b), c))
    for x0, x1 in ((-1.10, -.92), (.92, .56), (-.16, -.16)):
        for y in (-.66, .66):
            tube("pillar", [(x0, y * 1.08, 1.06), ((x0 + x1) / 2, y * 1.03, 1.4), (x1, y * .92, 1.68)], [.055] * 3, P[6], paint)
    glass = clay("glass", "#9ADDF0", rough=.1, coat=1, sss=0, bump=0)
    ball("glass", 1, P[7], glass, (-.17, 0, 1.36), (.92, .66, .38), seg=56,
         shape=lambda a, b, c: ((math.copysign(abs(a) ** .55, a)) * (1 - .14 * c), math.copysign(abs(b) ** .5, b) * (1 - .06 * c), c))
    # Lamps, bumpers, mirrors.
    lamp, chrome = clay("lm", "#FFF3C4", emit=.7, bump=0), clay("ch", "#EEF1F4", metal=.4, rough=.25)
    for y in (-.54, .54):
        ball("lamp", .18, P[8], lamp, (1.98, y, .84), (.5, 1, 1), seg=28)
        ball("tail", .13, P[8], clay("tl", "#FFB81C", emit=.4), (-1.98, y, .88), (.5, 1.1, 1), seg=24)
    for x in (-1.98, 1.98):
        tube("bumper", [(x, -.72, .50), (x * 1.03, -.3, .50), (x * 1.03, .3, .50), (x, .72, .50)], [.09] * 4, P[9], chrome)
    for y in (-1, 1):
        ball("mirror", .13, P[9], paint, (.66, y * .96, 1.16), (.6, .9, .8), seg=24)
        solid("handle", [(-.11, -.025), (.11, -.025), (.11, .025), (-.11, .025)], .05, P[9], chrome, .02, (-.42, y * .88, .92))
    return P


def item():
    """Anything else bought on EMI: a friendly phone, built layer by layer."""
    reset(600, 3.6, (0, 0, 1.15), 11)
    r = empty("r")
    r.rotation_euler = (0, .06, -.5)
    P = [empty("part", r) for _ in range(PARTS)]
    def slab(w, h, d, part, col, y, z=1.15, q=.2, **k):
        pts = []
        for cx, cz, a0 in ((w - q, h - q, 0), (-w + q, h - q, 90), (-w + q, -h + q, 180), (w - q, -h + q, 270)):
            for i in range(7):
                a = math.radians(a0 + i * 15)
                pts.append((cx + q * math.cos(a), cz + q * math.sin(a)))
        return solid("slab", pts, d, part, clay("s", col, **k), .035, (0, y, z))
    slab(.66, 1.08, .10, P[0], "#8B5CF6", .16)
    slab(.66, 1.08, .06, P[1], "#6D44D8", .03)
    slab(.60, 1.02, .03, P[2], "#253042", -.06, q=.16, rough=.2, coat=1, bump=0)
    ink = clay("sun", "#FFC93C", emit=.3, bump=0)
    slab(.55, .97, .01, P[3], "#BFE8FF", -.10, q=.12, emit=.15, bump=0)
    ball("hill", 1, P[4], clay("h", "#7CCB6B", bump=0), (-.12, -.13, .55), (.42, .02, .34), seg=40)
    ball("hill", 1, P[5], clay("h2", "#4FAE5A", bump=0), (.22, -.14, .48), (.32, .02, .32), seg=40)
    ball("sun", .17, P[6], ink, (.2, -.13, 1.68), (1, .12, 1), seg=28)
    dark = clay("d", "#2A1B18", rough=.1, coat=1, bump=0)
    for s in (-1, 1):
        ball("eye", .09, P[7], dark, (s * .19, -.16, 1.22), (.9, .4, 1.1), seg=24)
        ball("g", .03, P[7], clay("w", "#FFFFFF", emit=1, bump=0), (s * .19 - .025, -.20, 1.26), (1, .4, 1), seg=12)
    tube("smile", [(-.09, -.16, 1.06), (-.05, -.17, 1.0), (.05, -.17, 1.0), (.09, -.16, 1.06)], [.02] * 4, P[8], dark)
    for z in (1.6, 1.38):
        solid("key", [(-.02, -.08), (.02, -.08), (.02, .08), (-.02, .08)], .07, P[9], clay("k", "#FFB81C"), .025, (.70, .08, z))
    ball("cam", .09, P[9], clay("c", "#253042", coat=1), (0, -.10, 2.10), (1, .3, .4), seg=20)
    return P


# ---------------------------------------------------------- decorations

def kite():
    reset(300, 3.0, (0, 0, 1.35), 8)
    r = empty("r", None, (0, 0, .2))
    r.rotation_euler = (0, .35, .2)
    for i, (pts, c) in enumerate([([(0, .3), (.75, 1.5), (0, 1.5)], "#FF6F5E"), ([(0, .3), (0, 1.5), (-.75, 1.5)], "#FFC93C"),
                                  ([(0, 1.5), (.75, 1.5), (0, 2.2)], "#14A8A0"), ([(0, 1.5), (0, 2.2), (-.75, 1.5)], "#8B5CF6")]):
        solid("k", pts, .05, r, clay("k%d" % i, c), .03)
    tube("tail", [(0, 0, .3), (.25, 0, .0), (-.15, 0, -.25), (.2, 0, -.5)], [.03] * 4, r, clay("t", "#FFF1D6"))
    for x, z in ((.13, .05), (-.02, -.2), (.13, -.42)):
        ball("bow", .10, r, clay("b", "#FF6F5E"), (x, -.03, z), (1.4, .5, .7), seg=16)


def lantern():
    reset(300, 2.6, (0, 0, 1.0), 8)
    r = empty("r")
    tube("pole", [(-.5, 0, 0), (-.5, 0, 1.0), (-.42, 0, 1.75), (.1, 0, 1.85)], [.06, .05, .045, .04], r, clay("p", "#A96C3E"))
    for i in range(8):
        a = TAU * i / 8
        tube("rib", [(.1 + .05 * math.cos(a), .05 * math.sin(a), 1.62), (.1 + .38 * math.cos(a), .38 * math.sin(a), 1.25), (.1 + .05 * math.cos(a), .05 * math.sin(a), .88)],
             [.10, .19, .10], r, clay("l%d" % i, ("#FF8B22", "#FFC93C")[i % 2], emit=.5))
    for z in (1.66, .84):
        lathe("cap", [(0, 0), (.15, 0), (.15, .07), (0, .07)], r, clay("c", "#7A3B22"), (.1, 0, z - .03), seg=24)
    tube("tas", [(.1, 0, .82), (.1, 0, .7), (.1, 0, .55)], [.035, .045, .06], r, clay("ts", "#E8574A"))


def pot():
    reset(300, 2.4, (0, 0, .95), 9)
    r = empty("r")
    lathe("pot", [(0, 0), (.34, 0), (.46, .5), (.54, .5), (.54, .66), (.44, .66), (.42, .58), (0, .58)], r, clay("p", "#D06A47", rough=.7), seg=40)
    g = clay("g", "#4FAE5A")
    for i, (x, h, c) in enumerate(((-.26, 1.25, "#FF6FA5"), (.05, 1.6, "#FFC93C"), (.32, 1.15, "#FF6F5E"))):
        tube("s", [(x * .3, 0, .55), (x * .8, 0, .9), (x, 0, h)], [.035] * 3, r, g)
        for k in range(6):
            a = TAU * k / 6
            ball("p", .13, r, clay("c%d" % i, c), (x + .15 * math.cos(a), -.02, h + .15 * math.sin(a)), (1, .45, 1), seg=16)
        ball("m", .09, r, clay("m", "#FFF1D6"), (x, -.08, h), seg=14)
    for s in (-1, 1):
        ball("leaf", 1, r, g, (s * .3, -.05, .78), (.24, .06, .11), (0, -s * .5, 0), seg=20)


def boat():
    """A small vallam."""
    reset(300, 3.4, (0, 0, .75), 14)
    r = empty("r")
    r.rotation_euler = (0, 0, -.3)
    v, f, S, K = [], [], 24, 10
    for i in range(S + 1):
        u = i / S * 2 - 1
        w = .40 * (1 - abs(u) ** 2.4) + .015
        lift = .75 * abs(u) ** 3.2
        for j in range(K + 1):
            a = math.pi * j / K
            v.append((u * 1.5, w * math.cos(a), .42 + lift - .38 * math.sin(a) * (1 - .55 * u * u)))
    for i in range(S):
        for j in range(K):
            b = i * (K + 1) + j
            f.append((b, b + 1, b + K + 2, b + K + 1))
    o = link(mesh_obj("hull", v, f), r, clay("w", "#7A3B22", rough=.55))
    m = o.modifiers.new("t", "SOLIDIFY"); m.thickness = .07
    for x in (-.45, .45):
        solid("seat", [(-.12, 0), (.12, 0), (.12, .05), (-.12, .05)], .68, r, clay("s", "#C98A54"), .02, (x, 0, .34))
    ball("roof", 1, r, clay("m", "#E9C98A", rough=.8, bump=.2), (0, 0, .50), (.52, .42, .55), seg=40, shape=lambda x, y, z: (x, y, max(0, z)))


def umbrella():
    reset(300, 2.8, (0, 0, 1.1), 11)
    r = empty("r")
    r.rotation_euler = (0, .16, 0)
    tube("pole", [(0, 0, 0), (0, 0, 1), (0, 0, 1.9)], [.05] * 3, r, clay("p", "#FFF1D6"))
    seg = 40
    for i in range(8):
        v, f = [], []
        for a in range(6):
            for b in range(9):
                an = TAU * (i + a / 5) / 8
                q = b / 8
                R = 1.05 * math.sin(q * math.pi / 2)
                R *= 1 - .05 * q * math.sin(math.pi * a / 5)
                v.append((R * math.cos(an), R * math.sin(an), 1.35 + .62 * math.cos(q * math.pi / 2)))
        for a in range(5):
            for b in range(8):
                k = a * 9 + b
                f.append((k, k + 1, k + 10, k + 9))
        o = link(mesh_obj("g", v, f), r, clay("c%d" % (i % 2), ("#FF6F5E", "#FFF1D6")[i % 2]))
        m = o.modifiers.new("t", "SOLIDIFY"); m.thickness = .05
    ball("tip", .08, r, clay("t", "#FFC93C"), (0, 0, 2.02), seg=16)
    solid("mat", [(-.7, -.02), (.7, -.02), (.7, .02), (-.7, .02)], .6, r, clay("mt", "#14A8A0"), .02, (.25, -.2, .02), (0, -.16, 0))


def football():
    reset(260, 1.9, (0, 0, .7), 10)
    r = empty("r", None, (0, 0, .68))
    r.rotation_euler = (.35, .2, .3)
    ball("b", .66, r, clay("w", "#FFFFFF"), seg=56)
    g = (1 + 5 ** .5) / 2
    ink = clay("i", "#2F3947")
    for a in (-1, 1):
        for b in (-g, g):
            for q in ((0, a, b), (a, b, 0), (b, 0, a)):
                n = Vector(q).normalized()
                o = lathe("p", [(0, .03), (.17, .025), (.2, 0), (0, -.02)], r, ink, n * .645, seg=5, sub=0)
                o.rotation_euler = n.to_track_quat("Z", "Y").to_euler()


def pinwheel():
    reset(300, 2.6, (0, 0, 1.1), 8)
    r = empty("r")
    tube("s", [(0, .06, 0), (0, .06, .8), (0, .06, 1.5)], [.05] * 3, r, clay("s", "#FFF1D6"))
    for i, c in enumerate(("#FF6F5E", "#FFC93C", "#14A8A0", "#8B5CF6")):
        h = empty("h", r, (0, 0, 1.5))
        h.rotation_euler = (0, TAU * i / 4 + .3, 0)
        solid("v", [(0, 0), (.62, .10), (.62, .62), (.30, .52)], .06, h, clay("v%d" % i, c), .03)
    ball("n", .11, r, clay("n", "#FFFFFF"), (0, -.08, 1.5), seg=20)


def mushroom():
    reset(300, 2.2, (0, 0, .78), 11)
    r = empty("r")
    for x, y, k in ((0, 0, 1), (.62, -.12, .55), (-.55, -.18, .42)):
        lathe("st", [(0, 0), (.24, 0), (.2, .35), (.18, .7), (0, .75)], r, clay("st", "#FFF1D6"), (x, y, 0), scale=(k,) * 3, seg=32)
        ball("cap", .62, r, clay("cp", "#E8574A", coat=.6), (x, y, .62 * k), (k, k, k * .9), seg=48, shape=lambda a, b, c: (a, b, max(-.06, c)))
        rnd = random.Random(int(k * 100))
        for i in range(7):
            a, h = TAU * i / 7 + rnd.random(), rnd.uniform(.35, .85)
            q = math.sqrt(1 - h * h)
            n = Vector((q * math.cos(a), q * math.sin(a), h))
            o = ball("d", .10 * k, r, clay("d", "#FFFFFF"), (x + n.x * .61 * k, y + n.y * .61 * k, .62 * k + n.z * .55 * k), (1, 1, .3), seg=16)
            o.rotation_euler = n.to_track_quat("Z", "Y").to_euler()


def bench():
    reset(300, 2.8, (0, 0, .75), 12)
    r = empty("r")
    r.rotation_euler = (0, 0, -.35)
    w, m = clay("w", "#C98A54", rough=.6), clay("m", "#14A8A0")
    for z, y in ((.55, -.25), (.55, 0), (.55, .25), (.85, .42), (1.12, .48)):
        solid("pl", [(-1, -.055), (1, -.055), (1, .055), (-1, .055)], .19 if z < .6 else .07, r, w, .03, (0, y, z), (0 if z < .6 else -.15, 0, 0))
    for x in (-.8, .8):
        tube("l", [(x, -.32, 0), (x, -.3, .3), (x, -.28, .5)], [.06] * 3, r, m)
        tube("b", [(x, .40, 0), (x, .38, .5), (x, .52, 1.25)], [.06] * 3, r, m)


# -------------------------------------------------------------- festival

def star():
    """Paper star lamp for Christmas."""
    reset(300, 2.6, (0, 0, 1.15), 5)
    r = empty("r", None, (0, 0, 1.1))
    v = [(0, -.32, 0), (0, .32, 0)]
    for i in range(10):
        a, q = math.pi / 2 + TAU * i / 10, (1.0, .42)[i % 2]
        v.append((q * math.cos(a), 0, q * math.sin(a)))
    f = []
    for i in range(10):
        a, b = 2 + i, 2 + (i + 1) % 10
        f += [(0, b, a), (1, a, b)]
    a, b = clay("a", "#FF5E4D", emit=.55, bump=0), clay("b", "#FFC93C", emit=.5, bump=0)
    o = link(mesh_obj("s", v, f, False), r, a)
    o.data.materials.append(b)
    for i, p in enumerate(o.data.polygons):
        p.material_index = (i // 2) % 2
    tube("str", [(0, 0, 1.0), (0, 0, 1.15), (0, 0, 1.35)], [.02] * 3, r, clay("t", "#7A3B22"))


def tree():
    reset(340, 3.2, (0, 0, 1.3), 9)
    r = empty("r")
    tube("t", [(0, 0, 0), (0, 0, .2), (0, 0, .5)], [.16] * 3, r, clay("t", "#A96C3E"))
    g = [clay("g", "#3FA043"), clay("g2", "#57B947")]
    for i in range(4):
        q, z = .98 - i * .22, .35 + i * .48
        lathe("c", [(0, z), (q, z), (q * .96, z + .10), (.10, z + .82), (0, z + .84)], r, g[i % 2], seg=40)
        for k in range(8 - i):
            a = TAU * k / (8 - i) + i * .4
            ball("o", .085, r, clay("o%d" % (k % 3), ("#FF5E4D", "#FFC93C", "#7CC8F5")[k % 3], coat=1), (q * math.cos(a), q * math.sin(a), z + .06), seg=16)
    solid("st", [((.24, .10)[i % 2] * math.sin(TAU * i / 10), (.24, .10)[i % 2] * math.cos(TAU * i / 10)) for i in range(10)], .08, r,
          clay("s", "#FFC93C", emit=.5), .02, (0, 0, 2.72))


def pookalam():
    """Onam flower carpet, seen from above at the World's angle."""
    reset(360, 2.9, (0, 0, .1), 24)
    r = empty("r")
    rnd = random.Random(2)
    rings = [(1.22, "#4FAE5A"), (1.05, "#FF6F5E"), (.86, "#FFC93C"), (.68, "#FF8B22"), (.50, "#FFFFFF"), (.33, "#C2185B"), (.16, "#FFC93C")]
    for q, c in rings:
        m = clay(c, c, rough=.8, coat=0)
        n = max(6, int(q * 40))
        for i in range(n):
            a = TAU * i / n
            k = 1 + .07 * math.cos(8 * a)
            ball("p", .085, r, m, (q * k * math.cos(a), q * k * math.sin(a), .03 + (1.3 - q) * .04), (1.1, 1.1, .5), (rnd.uniform(-.4, .4), rnd.uniform(-.4, .4), 0), seg=12)
    lathe("base", [(0, 0), (1.27, 0), (1.27, .02), (0, .03)], r, clay("b", "#4FAE5A"), seg=48)


def kani():
    """Vishu: a brass uruli with fruit, a coin and konna flowers."""
    reset(320, 2.5, (0, 0, .75), 16)
    r = empty("r")
    brass = clay("br", "#F2B233", metal=.5, rough=.28)
    lathe("uruli", [(0, .05), (.55, .05), (.85, .30), (.98, .42), (.98, .48), (.80, .42), (.5, .25), (0, .22)], r, brass, seg=56)
    ball("mango", .26, r, clay("m", "#FFB81C"), (-.35, -.1, .55), (1, .8, .85), (0, .4, 0), seg=28)
    ball("cuc", .2, r, clay("c", "#E8C93C"), (.35, -.2, .5), (1.7, .8, .8), (0, 0, .3), seg=28)
    ball("nut", .28, r, clay("n", "#A96C3E", rough=.8), (.05, .2, .62), seg=28)
    fl = clay("f", "#FFD93C", emit=.15)
    rnd = random.Random(4)
    for k in range(3):
        x = -.45 + k * .42
        tube("st", [(x * .4, .25, .6), (x * .9, .2, 1.2), (x * 1.5, .0, 1.35 - k * .1)], [.025] * 3, r, clay("s", "#4FAE5A"))
        for i in range(12):
            u = .25 + i / 16
            ball("fl", .085, r, fl, (x * (.4 + 1.1 * u) + rnd.uniform(-.1, .1), .2 - .2 * u + rnd.uniform(-.1, .05), .6 + .78 * u + rnd.uniform(-.12, .08)), seg=12)


def crescent():
    """Eid lamp: a moon and star on a stand."""
    reset(300, 2.6, (0, 0, 1.1), 7)
    r = empty("r")
    pts = [(.8 * math.cos(math.radians(a)), .8 * math.sin(math.radians(a))) for a in range(50, 311, 10)]
    pts += [(.27 + .62 * math.cos(math.radians(a)), .62 * math.sin(math.radians(a))) for a in range(284, 75, -10)]
    solid("moon", pts, .16, r, clay("m", "#FFD36B", emit=.4, metal=.2), .05, (0, 0, 1.2))
    solid("st", [((.26, .11)[i % 2] * math.sin(TAU * i / 10), (.26, .11)[i % 2] * math.cos(TAU * i / 10)) for i in range(10)], .10, r,
          clay("s", "#FFFFFF", emit=.4), .03, (.38, 0, 1.25))
    lathe("base", [(0, 0), (.42, 0), (.38, .12), (.12, .2), (.09, .42), (0, .42)], r, clay("b", "#14A8A0"), (-.05, 0, 0), seg=36)


def cake():
    reset(300, 2.4, (0, 0, .85), 13)
    r = empty("r")
    lathe("plate", [(0, 0), (.95, 0), (1.0, .06), (0, .06)], r, clay("p", "#FFFFFF"), seg=48)
    lathe("c1", [(0, .06), (.78, .06), (.80, .12), (.80, .5), (.74, .56), (0, .56)], r, clay("a", "#FF9DB8"), seg=48)
    lathe("c2", [(0, .56), (.50, .56), (.52, .62), (.52, .92), (.47, .97), (0, .97)], r, clay("b", "#FFF1D6"), seg=48)
    for n, q, z, c in ((14, .78, .55, "#FFFFFF"), (10, .50, .96, "#FF6FA5")):
        for i in range(n):
            a = TAU * i / n
            ball("d", .10, r, clay(c, c), (q * math.cos(a), q * math.sin(a), z), seg=14)
    for i, c in enumerate(("#7CC8F5", "#FFC93C", "#14A8A0")):
        x = -.24 + i * .24
        tube("cd", [(x, -.05, .95), (x, -.05, 1.15), (x, -.05, 1.35)], [.045] * 3, r, clay(c, c))
        ball("f", .065, r, clay("f", "#FF9B2E", emit=1.6, bump=0), (x, -.05, 1.46), (.8, .8, 1.5), seg=14)


# ------------------------------------------------------------------ hats
# The brim sits at z = 0 so the app can place it on any head.

def hat(build):
    def make():
        reset(220, 1.9, (0, 0, .45), 11)
        r = empty("r")
        r.rotation_euler = (0, .10, 0)
        build(r)
    return make


def _party(r):
    lathe("c", [(0, 0), (.48, 0), (.46, .06), (.04, 1.05), (0, 1.07)], r, clay("c", "#8B5CF6"), seg=40)
    for i in range(12):
        z = .16 + .065 * i
        a = i * 2.2 - 1.6
        q = .47 * (1 - z / 1.08) + .02
        ball("d", .06, r, clay("d%d" % (i % 2), ("#FFC93C", "#FFFFFF")[i % 2]), (q * math.cos(a), q * math.sin(a), z), seg=12)
    ball("pom", .15, r, clay("p", "#FF6FA5", rough=.9), (0, 0, 1.08), seg=20)


def _straw(r):
    s = clay("s", "#F0CE86", rough=.85, bump=.2)
    lathe("b", [(0, 0), (.85, -.02), (.88, .03), (.48, .08), (.46, .36), (.32, .47), (0, .50)], r, s, seg=48)
    lathe("r", [(.44, .09), (.53, .10), (.52, .25), (.42, .25)], r, clay("rb", "#E8574A"), seg=48, sub=1)


def _crown(r):
    g = clay("g", "#FFC928", metal=.35, rough=.25, coat=.6)
    lathe("b", [(.44, 0), (.48, 0), (.48, .22), (.44, .22), (.44, 0)], r, g, seg=48, sub=1)
    for i in range(6):
        a = TAU * i / 6 + .26
        o = lathe("p", [(0, 0), (.15, .02), (.03, .36), (0, .38)], r, g, (.46 * math.cos(a), .46 * math.sin(a), .16), seg=16, scale=(1, .6, 1), rot=(0, 0, a + math.pi / 2))
        ball("j", .065, r, clay("j%d" % (i % 2), ("#FF5E7D", "#14A8A0")[i % 2], coat=1), (.46 * math.cos(a), .46 * math.sin(a), .56), seg=14)


def _beanie(r):
    ball("b", .54, r, clay("b", "#14A8A0", rough=.9, coat=0, bump=.3), (0, 0, .05), (1, 1, 1.05), seg=48, shape=lambda x, y, z: (x, y, max(0, z)))
    lathe("f", [(.46, -.04), (.58, -.02), (.59, .16), (.47, .18), (.46, -.04)], r, clay("f", "#FFF1D6", rough=.9, coat=0, bump=.3), seg=48)
    ball("p", .17, r, clay("p", "#FFC93C", rough=.95, coat=0, bump=.4), (0, 0, .66), seg=24)


def _bow(r):
    c = clay("c", "#FF5E7D")
    for s in (-1, 1):
        ball("w", .36, r, c, (s * .34, 0, .26), (1, .42, 1.15), (0, s * .12, 0), seg=40, shape=lambda x, y, z, s=s: (x, y, z * (.62 + .38 * s * x)))
    ball("k", .14, r, clay("k", "#FF8FA5"), (0, -.06, .2), seg=20)


VEHICLES = {"scooter": scooter, "car": car, "item": item}
STILLS = {"kite": kite, "lantern": lantern, "pot": pot, "boat": boat, "umbrella": umbrella, "football": football,
          "pinwheel": pinwheel, "mushroom": mushroom, "bench": bench, "xstar": star, "xtree": tree, "pookalam": pookalam,
          "kani": kani, "crescent": crescent, "cake": cake, "hat_party": hat(_party), "hat_straw": hat(_straw),
          "hat_crown": hat(_crown), "hat_beanie": hat(_beanie), "hat_bow": hat(_bow)}

p = argparse.ArgumentParser()
p.add_argument("out")
p.add_argument("--only", default=",".join([*VEHICLES, *STILLS]))
p.add_argument("--frames")
a = p.parse_args(sys.argv[sys.argv.index("--") + 1:])
a.out = os.path.abspath(a.out)
for name in a.only.split(","):
    os.makedirs(os.path.join(a.out, name), exist_ok=True)
    if name in STILLS:
        STILLS[name]()
        render(os.path.join(a.out, name, "loop_00.png"))
    else:
        parts = VEHICLES[name]()
        ghost = clay("ghost", "#FFFFFF", rough=.5, sss=0, bump=0, emit=.25)
        ghost.node_tree.nodes["Principled BSDF"].inputs["Alpha"].default_value = .30
        real = [[(o, list(o.data.materials)) for o in e.children_recursive if o.data is not None] for e in parts]
        for k in [int(x) for x in a.frames.split(",")] if a.frames else range(PARTS + 1):
            for i, objs in enumerate(real):
                for o, mats in objs:
                    for s, m in enumerate(mats):
                        o.data.materials[s] = m if i < k else ghost
            render(os.path.join(a.out, name, f"loop_{k:02d}.png"))
    print("@@", name, flush=True)
