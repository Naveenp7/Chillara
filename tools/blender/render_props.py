"""Coins, navigation icons, island and clouds.
blender -b -P render_props.py -- OUT [--only house,map] [--frames 0,8]"""
import argparse
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

N = 16


def coin():
    """Tumbling coin. Frame 0 lies flat, as in the stack."""
    reset(128, 2.3, (0, 0, 0), 28)
    g = clay("g", "#FFC928", rough=.24, metal=.18, coat=.6, sss=0, bump=0)
    d = clay("d", "#FFB416", rough=.3, metal=.15, coat=.5, sss=0, bump=0)
    r = empty("r")
    h = [(0, .10), (.4, .10), (.70, .10), (.76, .11), (.80, .165), (.88, .175), (.96, .155), (1.0, .10)]
    lathe("c", h + [(a, -b) for a, b in reversed(h)], r, g)
    for s in (0, math.pi):
        k = empty("k", r)
        k.rotation_euler = (s, 0, 0)
        lathe("p", [(0, .112), (.6, .112), (.72, .108), (.75, .08)], k, d)
        text("t", "₹", 1.15, .06, k, g, (0, 0, .13), (-math.pi / 2, 0, 0))
    for i in range(40):
        a = TAU * i / 40
        ball("m", .035, r, d, (math.cos(a), math.sin(a), 0), (.6, .8, 2.6), (0, 0, a), seg=8)
    def pose(t):
        r.rotation_euler = (TAU * t, 0, 0)
    return pose


def house():
    reset(160, 2.7, (0, 0, .92), 14)
    wall = clay("w", "#FFF1D6")
    roof = clay("r", "#E2583E")
    door = clay("d", "#14A8A0")
    r = empty("r")
    w = solid("wall", [(-.62, .12), (.62, .12), (.62, .95), (0, 1.42), (-.62, .95)], .85, r, wall, .07)
    for s in (-1, 1):
        solid("roof", [(-.60, -.07), (.60, -.07), (.60, .07), (-.60, .07)], 1.12, r, roof, .06,
              (s * .43, 0, 1.27), (0, s * .66, 0))
    tube("chim", [(.44, .1, 1.2), (.44, .1, 1.45), (.44, .1, 1.72)], [.11] * 3, r, wall)
    ball("win", .13, r, clay("y", "#FFC93C", emit=.4), (0, -.50, 1.06), (1, .35, 1), seg=24)
    hinge = empty("h", r, (-.21, -.50, 0))
    solid("in", [(-.2, .12), (.2, .12), (.2, .62), (.12, .75), (-.12, .75), (-.2, .62)], .02, r,
          clay("k", "#7A3B22"), .02, (0, -.485, 0))
    solid("door", [(0, .12), (.42, .12), (.42, .62), (.33, .75), (.09, .75), (0, .62)], .04, hinge, door, .025, (0, -.02, 0))
    ball("nob", .035, hinge, clay("n", "#FFC93C"), (.34, -.08, .42), seg=12)
    def pose(t):
        squash(r, .14 * bump01(t, 0, .25) - .10 * bump01(t, .2, .5) + .06 * bump01(t, .5, .75))
        r.rotation_euler = (0, 0, .42)
        hinge.rotation_euler = (0, 0, -1.9 * bump01(t, .15, .95))
    return pose


def fmap():
    reset(160, 2.7, (0, 0, .92), 24)
    cols = ["#7CCB6B", "#FFE2A0", "#5CC5E8"]
    r = empty("r", None, (0, 0, .85))
    r.rotation_euler = (-.55, .10, .12)
    W, H = .62, 1.35
    ps, hinge = [], empty("h0", r)
    for i, c in enumerate(cols):
        q = solid("p", [(0, -H / 2), (W, -H / 2), (W, H / 2), (0, H / 2)], .035, hinge, clay(c, c), .03)
        ps.append(hinge)
        hinge = empty("h", hinge, (W, 0, 0))
    path = clay("path", "#FFFFFF", bump=0, sss=0)
    tube("road", [(.05, -.07, -.4), (.25, -.07, -.1), (.35, -.07, .2), (.60, -.07, .3)], [.035] * 4, ps[0], path)
    tube("road", [(.02, -.07, .3), (.25, -.07, .35), (.4, -.07, -.1), (.60, -.07, -.2)], [.035] * 4, ps[1], clay("rd", "#F08A5D", bump=0))
    pin = empty("pin", ps[1], (.32, -.10, .12))
    red = clay("red", "#E8432E", coat=.6)
    lathe("cone", [(0, 0), (.06, .10), (.20, .36), (.0, .5)], pin, red, seg=32)
    ball("pb", .24, pin, red, (0, 0, .50), seg=32)
    ball("pw", .10, pin, path, (0, -.19, .52), (1, .5, 1), seg=20)
    def pose(t):
        close = bump01(t, 0, .55)
        a = .42 + .5 * close
        ps[0].rotation_euler = (0, 0, a)
        ps[1].rotation_euler = (0, 0, -2 * a)
        ps[2].rotation_euler = (0, 0, 2 * a)
        ps[0].location = (-1.5 * W * math.cos(a), .12, 0)
        pin.location = (.32, -.10, .12 + .42 * bump01(t, .35, .9))
    return pose


def ribbon():
    reset(160, 2.7, (0, 0, .92), 14)
    r = empty("r", None, (0, 0, .92))
    r.rotation_euler = (0, -.35, .25)
    mats = [clay("a", "#14A8A0"), clay("b", "#5FD3C6"), clay("c", "#FFB81C")]
    M, K = 60, 5
    objs = []
    for m, off in zip(mats, (-.36, 0, .36)):
        v = [(0, 0, 0)] * ((M + 1) * (K + 1))
        f = [(i * (K + 1) + j, i * (K + 1) + j + 1, (i + 1) * (K + 1) + j + 1, (i + 1) * (K + 1) + j)
             for i in range(M) for j in range(K)]
        o = link(mesh_obj("rb", v, f), r, m)
        s = o.modifiers.new("s", "SOLIDIFY")
        s.thickness = .10
        b = o.modifiers.new("b", "BEVEL")
        b.width = .035
        b.segments = 3
        objs.append((o, off))
    def pose(t):
        for o, off in objs:
            for i in range(M + 1):
                u = i / M
                w = .165 * (1 - .15 * math.cos(TAU * u))
                ph = TAU * (u * 1.05 - t) + off * 1.1
                for j in range(K + 1):
                    k = (j / K - .5) * 2 * w
                    o.data.vertices[i * (K + 1) + j].co = (
                        (u - .5) * 2.15, .22 * math.cos(ph) + .5 * k,
                        off * (.55 + .5 * u) + .27 * math.sin(ph) + k * .85)
            o.data.update()
    return pose


def egg():
    reset(160, 2.7, (0, 0, .92), 14)
    r = empty("r")
    shell = clay("s", "#FFF4E4", coat=.5)
    ball("egg", .72, r, shell, (0, 0, .88), (1, 1, 1.22),
         shape=lambda x, y, z: (x * (1 - .17 * z), y * (1 - .17 * z), z), seg=56)
    rnd = random.Random(3)
    sp = [clay("s1", "#FF9F6B"), clay("s2", "#8AD3C9"), clay("s3", "#FFC93C")]
    pts = []
    while len(pts) < 17:
        a, z = rnd.random() * TAU, rnd.uniform(-.85, .88)
        q = math.sqrt(1 - z * z)
        p3 = Vector((q * math.cos(a), q * math.sin(a), z))
        if all((p3 - o).length > .47 for o in pts):
            pts.append(p3)
    for i, p3 in enumerate(pts):
        k = 1 - .17 * p3.z
        n = Vector((p3.x, p3.y, p3.z / 1.22)).normalized()
        o = ball("d", rnd.uniform(.07, .15), r, sp[i % 3],
                 (p3.x * k * .72, p3.y * k * .72, .88 + p3.z * .72 * 1.22), (1, 1, .16), seg=20)
        o.rotation_euler = n.to_track_quat("Z", "Y").to_euler()
    def pose(t):
        r.rotation_euler = (0, .30 * math.sin(TAU * 2 * t) * (1 - t) ** .7, .2)
        squash(r, .10 * bump01(t, .0, .2) - .07 * bump01(t, .15, .45))
    return pose


def palm(parent, loc, h, lean, s=1.0, seed=1):
    rnd = random.Random(seed)
    bark = clay("bark", "#B98254", rough=.7)
    ring = clay("ringm", "#9A6840", rough=.7)
    greens = [clay("g1", "#57B947"), clay("g2", "#3FA043"), clay("g3", "#79CB55")]
    p = empty("palm", parent, loc)
    p.scale = (s,) * 3
    P = lambda u: (lean * u ** 1.7, 0, h * u)
    tube("trunk", [P(i / 5) for i in range(6)], [.17, .13, .115, .105, .10, .095], p, bark)
    for i in range(1, 9):
        x, y, z = P(i / 9.3)
        ball("ring", .128 - i * .003, p, ring, (x, y, z), (1, 1, .18), seg=20)
    top = Vector(P(1))
    for i in range(11):
        a = TAU * i / 11 + rnd.uniform(-.15, .15)
        L, lift = rnd.uniform(1.15, 1.4), rnd.uniform(.25, .75)
        verts, faces = [], []
        S = 26
        for k in range(S + 1):
            u = k / S
            x, z = L * u * (1 - .12 * u), lift * u * 1.1 - 1.25 * u * u
            w = .27 * math.sin(math.pi * min(1, .10 + u * .93)) ** .7
            w *= .70 + .30 * (k % 2)      # toothed edge reads as leaflets
            verts += [(x, -w, z - .45 * w), (x, 0, z + .03), (x, w, z - .45 * w)]
        for k in range(S):
            b = k * 3
            faces += [(b, b + 3, b + 4, b + 1), (b + 1, b + 4, b + 5, b + 2)]
        o = link(mesh_obj("frond", verts, faces), p, greens[i % 3], top, (0, 0, a))
        m = o.modifiers.new("t", "SOLIDIFY")
        m.thickness = .045
    nut = clay("nut", "#8BBF3F")
    for i in range(4):
        a = TAU * i / 4 + .5
        ball("nut", .115, p, nut, top + Vector((.17 * math.cos(a), .17 * math.sin(a), -.12)), (1, 1, 1.15), seg=20)


def island():
    s = reset(1440, 7.6, (0, 0, .75), 11)
    s.render.resolution_y = 1240
    s.eevee.taa_render_samples = 64
    s.camera.data.sensor_fit = "HORIZONTAL"
    rnd = random.Random(11)
    r = empty("r")
    grass = clay("grass", "#93D36B", rough=.75, coat=0, bump=.12)
    soil = clay("soil", "#D06A47", rough=.8, coat=0, bump=.2)
    soil2 = clay("soil2", "#B9533A", rough=.8, coat=0, bump=.2)
    def wavy(k, seed):
        q = [random.Random(seed).uniform(0, TAU) for _ in range(3)]
        def f(x, y, z):
            a = math.atan2(y, x)
            m = 1 + k * (math.sin(3 * a + q[0]) + .6 * math.sin(5 * a + q[1]) + .4 * math.sin(8 * a + q[2]))
            return x * m, y * m, z
        return f
    def lumpy(k, seed):
        f = wavy(k, seed)
        def g(x, y, z):
            x, y, z = f(x, y, z)
            m = 1 + .05 * math.sin(4.2 * x + seed) * math.cos(3.6 * y - seed) + .03 * math.sin(9 * x + 5 * z)
            return x * m, y * m, z * (1 + .22 * math.sin(5 * x + seed * 2) * math.cos(3 * y + seed))
        return g
    ball("soil", 1, r, soil, (0, 0, -.76), (3.28, 2.55, .55), seg=96, shape=lumpy(.018, 1))
    ball("soil2", 1, r, soil2, (-.15, 0, -1.02), (2.5, 1.9, .66), seg=96, shape=lumpy(.05, 2))
    ball("soil3", 1, r, soil, (.2, 0, -1.42), (1.4, 1.1, .66), seg=96, shape=lumpy(.07, 3))
    def slab(x, y, z):
        x, y, z = wavy(.015, 1)(x, y, z)
        return x, y, max(-.75, min(.42, z))
    ball("grass", 1, r, grass, (0, 0, -.19), (3.45, 2.72, .30), seg=96, shape=slab)
    path = clay("sand", "#F6DDAE", rough=.8, coat=0)
    ball("clearing", 1, r, path, (0, -1.15, -.075), (2.75, 1.15, .035), seg=64, shape=wavy(.03, 5))
    lat, lat2 = clay("lat", "#CC5F42", rough=.8, coat=0, bump=.2), clay("lat2", "#DB7452", rough=.8, coat=0, bump=.2)
    # A raised terrace at the back, held by laterite, reached by steps.
    T = .52
    def drum(x, y, z):
        x, y, z = wavy(.02, 7)(x, y, z)
        return x, y, max(0, min(T - .02, z + .08) - .08)
    ball("wall", 1, r, lat, (.05, 1.10, -.08), (2.72, 1.32, 1), seg=96, shape=drum)
    def cap(x, y, z):
        x, y, z = wavy(.02, 7)(x, y, z)
        return x, y, max(-.08, min(.12, z))
    ball("cap", 1, r, grass, (.05, 1.10, T - .10), (2.80, 1.40, .5), seg=96, shape=cap)
    for i in range(3):
        w = .60 - i * .05
        solid("step", [(-w, 0), (w, 0), (w, .19), (-w, .19)], .95 - i * .25, r, (lat2, lat)[i % 2], .035,
              (.15, -.22 + i * .16, -.08 + i * .18))
    palm(r, (-2.95, .75, -.08), 2.55, .45, .86, 1)
    palm(r, (2.45, 1.55, T - .05), 2.05, -.45, .84, 2)
    palm(r, (3.02, .35, -.08), 1.6, -.25, .62, 5)
    # The tea stall: counter, striped roof, kettle and two glasses.
    st = empty("stall", r, (-1.62, 1.25, T))
    wood, wood2 = clay("wood", "#C98A54", rough=.6), clay("wood2", "#A96C3E", rough=.6)
    for x in (-.62, .62):
        for y in (-.32, .38):
            tube("post", [(x, y, 0), (x, y, .7), (x, y, 1.42)], [.045] * 3, st, wood2)
    solid("counter", [(-.70, 0), (.70, 0), (.70, .56), (-.70, .56)], .34, st, wood, .04, (0, -.36, 0))
    solid("top", [(-.78, 0), (.78, 0), (.78, .08), (-.78, .08)], .46, st, wood2, .03, (0, -.36, .56))
    red, cream = clay("red", "#E8574A", rough=.5), clay("cream", "#FFF1D6", rough=.5)
    for i in range(6):
        x = -.80 + i * .32
        solid("roof", [(x - .16, 0), (x + .16, 0), (x + .16, .09), (x - .16, .09)], 1.15, st, (red, cream)[i % 2], .03, (0, .02, 1.42 - .0))
        ball("scallop", .16, st, (red, cream)[i % 2], (x, -.56, 1.44), (1, .35, .85), seg=20)
    lathe("kettle", [(0, 0), (.13, 0), (.17, .08), (.15, .19), (.07, .25), (.04, .29), (0, .30)], st, clay("brass", "#F2B233", metal=.5, rough=.3), (-.32, -.42, .64), seg=32)
    glass = clay("chai", "#C9742F", rough=.2, coat=.8)
    for x in (.12, .36):
        lathe("glass", [(0, 0), (.055, 0), (.07, .15), (0, .15)], st, glass, (x, -.44, .64), seg=24)
    # A brass lamp by the steps.
    lathe("lamp", [(0, 0), (.17, 0), (.15, .06), (.08, .12), (.07, .30), (.15, .36), (.19, .42), (.0, .42)], r,
          clay("brass", "#F2B233", metal=.5, rough=.3), (1.15, -.45, -.06), seg=32)
    flame = clay("fl", "#FFC445", emit=1.4, bump=0)
    lathe("fl", [(0, 0), (.05, .05), (.04, .11), (0, .2)], r, flame, (1.15, -.45, .36), seg=24)
    # Pebbles, tufts and hibiscus.
    peb = clay("peb", "#E9D9C6", rough=.7)
    tuft = clay("tuft", "#5FB74C", rough=.6)
    for i in range(15):
        a = rnd.uniform(-.2, math.pi + .2) if i % 3 else rnd.uniform(math.pi, TAU)
        x, y = 3.0 * math.cos(a), 2.25 * math.sin(a)
        if i % 3 == 0:
            ball("peb", rnd.uniform(.07, .13), r, peb, (x, y, -.04), (1.2, 1, .7), seg=20)
        else:
            for k in (-1, 0, 1):
                tube("bl", [(x + k * .05, y, -.1), (x + k * .09, y, .06), (x + k * .17, y, .2 - abs(k) * .05)],
                     [.045, .035, .008], r, tuft)
    pet, mid = clay("pet", "#FF5E7D"), clay("mid", "#FFD34D")
    for x, y in ((2.95, -.35), (-3.0, -.55), (2.55, -1.65), (-2.6, -1.75)):
        tube("st", [(x, y, -.1), (x, y, .05), (x, y, .2)], [.022] * 3, r, tuft)
        for k in range(5):
            a = TAU * k / 5
            ball("p", .085, r, pet, (x + .085 * math.cos(a), y - .03, .24 + .085 * math.sin(a)), (1, .4, 1), seg=16)
        ball("m", .05, r, mid, (x, y - .07, .24), seg=12)
    return lambda t: None


def cloud(seed):
    def make():
        s = reset(420, 4.2, (0, 0, .55), 8)
        s.render.resolution_y = 240
        m = clay("c", "#FFFFFF", rough=.9, coat=0, sss=.3, bump=0, emit=.18)
        rnd = random.Random(seed)
        for x, z, q in ((-1.15, .35, .42), (-.55, .62, .62), (.2, .72, .74), (.85, .50, .55), (1.35, .30, .36), (0, .3, .5), (-.6, .25, .45), (.7, .25, .45)):
            ball("b", q * rnd.uniform(.88, 1.1), None, m, (x * rnd.uniform(.9, 1.1), 0, z), (1, .8, .92), seg=48)
        return lambda t: None
    return make


# ------------------------------------------------ time travel, boats, diary

def _isle(seed):
    """The green pillow every tiny island is made of. Top of the grass is z 0."""
    s = reset(460, 4.4, (0, 0, .42), 17)
    s.eevee.taa_render_samples = 64
    r = empty("r")
    q = [random.Random(seed).uniform(0, TAU) for _ in range(3)]
    def f(k):
        def g(x, y, z):
            a = math.atan2(y, x)
            m = 1 + k * (math.sin(3 * a + q[0]) + .5 * math.sin(5 * a + q[1]))
            return x * m, y * m, z * (1 + 2 * k * math.sin(4 * x + q[2]))
        return g
    def flat(x, y, z):
        x, y, z = f(.022)(x, y, z)
        return x, y, min(.30, z)
    soil, soil2 = clay("soil", "#D06A47", rough=.8, coat=0, bump=.2), clay("soil2", "#B9533A", rough=.8, coat=0, bump=.2)
    ball("s1", 1, r, soil, (0, 0, -.56), (1.66, 1.42, .44), seg=72, shape=f(.03))
    ball("s2", 1, r, soil2, (.05, 0, -.72), (1.02, .86, .46), seg=64, shape=f(.06))
    ball("s3", 1, r, soil, (-.05, 0, -1.02), (.46, .4, .32), seg=48, shape=f(.07))
    ball("sand", 1, r, clay("sand", "#F6DDAE", rough=.8, coat=0), (0, 0, -.18), (1.88, 1.62, .17), seg=72, shape=f(.02))
    ball("grass", 1, r, clay("grass", "#93D36B", rough=.75, coat=0, bump=.12), (0, .06, -.09), (1.70, 1.44, .30), seg=72, shape=flat)
    return r


def _bloom(r, x, y, col="#FF5E7D", k=1.0):
    tuft, pet, mid = clay("tuft", "#5FB74C", rough=.6), clay("pet", col), clay("mid", "#FFD34D")
    tube("st", [(x, y, -.05), (x, y, .1 * k), (x, y, .24 * k)], [.028] * 3, r, tuft)
    for i in range(5):
        a = TAU * i / 5
        ball("p", .10 * k, r, pet, (x + .10 * k * math.cos(a), y - .03, .30 * k + .10 * k * math.sin(a)), (1, .4, 1), seg=18)
    ball("m", .062 * k, r, mid, (x, y - .08, .30 * k), seg=14)


def isle_palm():
    r = _isle(3)
    palm(r, (.86, .52, 0), 1.75, .32, .80, 4)
    ball("rock", .20, r, clay("peb", "#E9D9C6", rough=.7), (-1.16, .34, .02), (1.3, 1, .8), seg=28)
    ball("rock", .12, r, clay("peb", "#D9C6B2", rough=.7), (-.88, .22, .02), (1.2, 1, .8), seg=24)
    _bloom(r, -1.2, -.42)
    return lambda t: None


def isle_hut():
    r = _isle(8)
    h = empty("hut", r, (.72, .62, 0))
    h.rotation_euler = (0, 0, -.35)
    ball("wall", 1, h, clay("w", "#FFF1D6", rough=.7), (0, 0, 0), (.44, .40, .62), seg=48, shape=lambda x, y, z: (x, y, max(0, min(.8, z))))
    lathe("roof", [(0, 1.10), (.10, 1.02), (.62, .46), (.66, .38), (.56, .40), (0, .60)], h, clay("rf", "#CC5F42", rough=.75, bump=.2), seg=48)
    solid("door", [(-.13, 0), (.13, 0), (.13, .26), (.07, .34), (-.07, .34), (-.13, .26)], .05, h, clay("d", "#7A3B22", rough=.6), .02, (-.02, -.41, .0))
    ball("bush", .26, r, clay("b", "#5FB74C", rough=.8, bump=.25), (-1.02, .5, .06), (1.15, 1, .85), seg=32)
    ball("bush", .18, r, clay("b2", "#79CB55", rough=.8, bump=.25), (-1.30, .30, .02), (1.1, 1, .85), seg=28)
    _bloom(r, 1.28, -.36, "#FFB81C")
    return lambda t: None


def isle_flower():
    r = _isle(14)
    trunk, leaf = clay("t", "#A9704A", rough=.7), clay("l", "#FF9DB4", rough=.85, bump=.3)
    leaf2 = clay("l2", "#FF7F9E", rough=.85, bump=.3)
    tube("tr", [(.78, .55, -.05), (.74, .55, .35), (.84, .55, .82)], [.13, .09, .07], r, trunk)
    for x, z, q, m in ((.84, 1.18, .46, leaf), (.46, 1.0, .32, leaf2), (1.18, .98, .33, leaf2), (.62, 1.42, .28, leaf), (1.05, 1.40, .26, leaf)):
        ball("cr", q, r, m, (x, .55, z), (1, .9, .92), seg=40)
    for x, y, c in ((-1.18, .26, "#FF5E7D"), (-.92, .58, "#FFB81C"), (-1.36, -.16, "#8A7BD1")):
        _bloom(r, x, y, c, .95)
    return lambda t: None


def _sailer(sail):
    """Hull and sail are separate pictures, so a sail can take any colour."""
    s = reset(420, 3.6, (0, 0, 1.18), 12)
    s.eevee.taa_render_samples = 64
    r = empty("r")
    r.rotation_euler = (0, 0, -.22)
    if sail:
        v, f, S = [], [], 22
        for i in range(S + 1):
            u = i / S
            for j in range(S + 1):
                w = j / S
                # Fuller at the foot, narrow at the top, bellied by the wind.
                half = .98 * (1 - u) ** .62 * (1 - .10 * u) + .05
                x = -.10 + (w * 2 - 1) * half + .10 * u
                v.append((x, -.10 - .34 * math.sin(math.pi * w) * math.sin(math.pi * (.12 + .80 * u)), .86 + 1.62 * u))
        for i in range(S):
            for j in range(S):
                b = i * (S + 1) + j
                f.append((b, b + 1, b + S + 2, b + S + 1))
        o = link(mesh_obj("sail", v, f), r, clay("c", "#FFFFFF", rough=.7, coat=.1, sss=.1, bump=.06, emit=.06))
        m = o.modifiers.new("t", "SOLIDIFY"); m.thickness = .06
        m = o.modifiers.new("b", "BEVEL"); m.width = .025; m.segments = 3
        return lambda t: None
    v, f, S, K = [], [], 28, 12
    for i in range(S + 1):
        u = i / S * 2 - 1
        w = .46 * (1 - abs(u) ** 2.6) + .02
        lift = .62 * abs(u) ** 3
        for j in range(K + 1):
            a = math.pi * j / K
            v.append((u * 1.42, w * math.cos(a), .46 + lift - .44 * math.sin(a) * (1 - .5 * u * u)))
    for i in range(S):
        for j in range(K):
            b = i * (K + 1) + j
            f.append((b, b + 1, b + K + 2, b + K + 1))
    o = link(mesh_obj("hull", v, f), r, clay("w", "#B9703F", rough=.55))
    m = o.modifiers.new("t", "SOLIDIFY"); m.thickness = .09
    rail = clay("rail", "#FFE2A8", rough=.5)
    for sd in (-1, 1):
        pts = [((i / 8 * 2 - 1) * 1.42, sd * (.47 * (1 - abs(i / 8 * 2 - 1) ** 2.6) + .02), .48 + .62 * abs(i / 8 * 2 - 1) ** 3) for i in range(9)]
        tube("rail", pts, [.05] * 9, r, rail)
    for x in (-.62, .62):
        solid("seat", [(-.13, 0), (.13, 0), (.13, .06), (-.13, .06)], .74, r, clay("s", "#E9B877"), .02, (x, 0, .36))
    tube("mast", [(0, .05, .12), (0, .05, 1.4), (0, .05, 2.62)], [.062, .052, .04], r, clay("mast", "#8A5230", rough=.6))
    ball("knob", .085, r, clay("k", "#FFB81C", metal=.3, rough=.3), (0, .05, 2.66), seg=24)
    return lambda t: None


def tag():
    """A price tag on a string: can I buy this?"""
    reset(330, 2.9, (0, 0, 1.2), 9)
    r = empty("r", None, (0, 0, .05))
    r.rotation_euler = (0, .20, -.38)
    o = [(-.66, .10), (-.56, 0), (.56, 0), (.66, .10), (.66, 1.18), (.22, 1.72), (-.22, 1.72), (-.66, 1.18)]
    solid("tag", o, .20, r, clay("t", "#FF7A59", coat=.6), .07)
    solid("face", [(-.46, .16), (.46, .16), (.46, 1.06), (-.46, 1.06)], .24, r, clay("f", "#FFF6E6"), .05)
    lathe("ring", [(.10, -.15), (.17, -.15), (.17, .15), (.10, .15), (.10, -.15)], r, clay("g", "#FFC93C", metal=.4, rough=.3), (0, -.10, 1.40), (math.pi / 2, 0, 0), seg=40)
    text("q", "?", 1.0, .12, r, clay("q", "#1F2A37"), (0, -.16, .60))
    tube("str", [(0, -.16, 1.40), (.10, -.24, 1.82), (.34, -.1, 2.14), (.52, .1, 2.38)], [.034] * 4, r, clay("st", "#7A3B22"))
    return lambda t: None


def diary():
    reset(400, 3.3, (0, 0, 1.12), 13)
    r = empty("r")
    r.rotation_euler = (0, 0, -.42)
    b = empty("b", r)
    b.rotation_euler = (-.16, 0, 0)
    box = lambda w, h, x=0, z=0: [(x - w / 2, z), (x + w / 2, z), (x + w / 2, z + h), (x - w / 2, z + h)]
    cover = clay("c", "#7C5CC4", coat=.5)
    solid("back", box(1.62, 2.02), .06, b, cover, .05, (0, .24, .02))
    solid("pages", box(1.50, 1.86, .02), .32, b, clay("p", "#FFF6E6", rough=.8, coat=0), .03, (0, .04, .10))
    solid("front", box(1.62, 2.02), .06, b, cover, .05, (0, -.20, .02))
    tube("spine", [(-.82, .02, .02), (-.82, .02, 1.0), (-.82, .02, 2.04)], [.25] * 3, b, clay("sp", "#6546AC", coat=.5), scale=(.5, 1, 1))
    heart = []
    for i in range(48):
        a = TAU * i / 48
        heart.append((.030 * 16 * math.sin(a) ** 3 * .8, .030 * (13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)) * .8))
    solid("heart", heart, .08, b, clay("h", "#FFB81C", coat=.6), .012, (.06, -.30, 1.16))
    solid("mark", [(-.10, 0), (0, .10), (.10, 0), (.10, .62), (-.10, .62)], .04, b, clay("m", "#FF5E7D"), .02, (.46, .04, -.26))
    pen = empty("pen", b, (.98, -.12, .06))
    pen.rotation_euler = (0, .10, 0)
    tube("pen", [(0, 0, .2), (0, 0, 1.0), (0, 0, 1.7)], [.09] * 3, pen, clay("pn", "#14A8A0", coat=.6))
    lathe("nib", [(0, 0), (.03, .04), (.09, .24), (0, .24)], pen, clay("nb", "#F6DDAE"), seg=24)
    ball("rub", .10, pen, clay("rb", "#FF8FA5"), (0, 0, 1.74), seg=24)
    return lambda t: None


ITEMS = {"coin": (coin, N), "house": (house, N), "map": (fmap, N), "ribbon": (ribbon, N), "egg": (egg, N),
         "island": (island, 1), "cloud1": (cloud(1), 1), "cloud2": (cloud(4), 1),
         "isle_palm": (isle_palm, 1), "isle_hut": (isle_hut, 1), "isle_flower": (isle_flower, 1),
         "sailer": (lambda: _sailer(False), 1), "sail": (lambda: _sailer(True), 1), "tag": (tag, 1), "diary": (diary, 1)}

p = argparse.ArgumentParser()
p.add_argument("out")
p.add_argument("--only", default=",".join(ITEMS))
p.add_argument("--frames")
a = p.parse_args(sys.argv[sys.argv.index("--") + 1:])
a.out = os.path.abspath(a.out)
for name in a.only.split(","):
    make, n = ITEMS[name]
    pose = make()
    want = [int(x) for x in a.frames.split(",")] if a.frames and n > 1 else range(n)
    os.makedirs(os.path.join(a.out, name), exist_ok=True)
    for i in want:
        pose(i / n)
        render(os.path.join(a.out, name, f"loop_{i:02d}.png"))
    print("@@", name, flush=True)
