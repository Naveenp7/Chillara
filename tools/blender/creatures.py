"""The characters. Each has build() in __init__ and pose(clip, t) with t in 0..1.

Clips start and end near the idle pose so the app can chain them.
idle and sleepy are perfect loops.
"""
import math
import random
import bpy
from common import *

CLIPS = {"idle": 24, "eat": 24, "happy": 20, "sleepy": 24, "poke": 16}


def base_motion(clip, t):
    """Body language shared by everyone: (height, squash, lean, face args)."""
    if clip == "idle":
        s = math.sin(TAU * t)
        return 0, .022 * s, .018 * math.sin(TAU * t + .6), dict(blink=bump01(t, .56, .72))
    if clip == "eat":
        # Reach up with an open mouth, gulp at 0.5, then chew happily.
        op = ramp(t, .04, .18) * (1 - ramp(t, .46, .52))
        gulp = bump01(t, .47, .66)
        chew = .05 * math.sin(TAU * 4 * t) * ramp(t, .6, .66) * (1 - ramp(t, .86, .97))
        eyes = "happy" if .5 <= t < .9 else "open"
        return .0, -.09 * op + .19 * gulp + chew, 0, dict(
            eyes=eyes, mouth=op, wide=1 + .12 * op, look=(0, -.9 * op))
    if clip == "happy":
        crouch = bump01(t, 0, .2) * .17 + bump01(t, .66, .86) * .17
        air = bump01(t, .16, .7)
        z = .38 * (1 - (1 - air) ** 2)
        return z, crouch - .10 * air, .13 * math.sin(TAU * t) * air, dict(
            eyes="happy" if .08 < t < .92 else "open", mouth=.75 * air)
    if clip == "sleepy":
        s = math.sin(TAU * t)
        return 0, .10 + .035 * s, .06, dict(eyes="sleep")
    if clip == "poke":
        hit = bump01(t, 0, .3)
        return 0, .22 * hit + .09 * wob(t, .3, 3.2, 5), -.12 * hit + .08 * wob(t, .3, 2.6, 4), dict(
            wide=1 + .16 * bump01(t, .05, .8), mouth=.4 * bump01(t, .05, .7),
            look=(.3 * bump01(t, .2, .9), 0))
    raise KeyError(clip)


class Creature:
    yaw = 0.0
    ortho = FRAME
    mouth = (0, 0, 1)      # where food goes, in scene units
    foot = .75             # contact shadow width

    def __init__(self):
        self.root = empty("root")
        self.body = empty("body", self.root)
        self.build()

    def pose(self, clip, t):
        z, sq, lean, face = base_motion(clip, t)
        self.root.location = (0, 0, z)
        self.root.rotation_euler = (0, 0, self.yaw)
        squash(self.body, sq)
        self.body.rotation_euler = (0, lean, 0)
        self.face.set(**face)
        self.height = z
        self.extra(clip, t)

    def spin(self, a):
        self.pose("idle", 0)
        self.root.rotation_euler = (0, 0, a)


# ------------------------------------------------------------------ Chillu

class Chillu(Creature):
    yaw = .24
    mouth = (0, -.3, .86)
    foot = .72

    def build(self):
        gold = clay("gold", "#FFC928", rough=.24, metal=.18, coat=.8, sss=.05, bump=.02)
        deep = clay("deep", "#FFBB18", rough=.30, metal=.15, coat=.6, sss=.05, bump=.02)
        leaf = clay("leaf", "#4DB848", rough=.42)
        vein = clay("vein", "#2F9440", rough=.5, bump=0)
        self.coin = empty("coin", self.body, (0, 0, 1.05))
        q = math.pi / 2
        h = [(0, .19), (.35, .19), (.66, .19), (.70, .20), (.735, .285), (.80, .305), (.87, .285), (.915, .20)]
        lathe("rim", h + [(r, -z) for r, z in reversed(h)], self.coin, gold, rot=(q, 0, 0))
        for s in (-1, 1):   # recessed plates give a two-tone coin
            lathe("plate", [(0, .012), (.5, .012), (.66, .008), (.69, -.03)], self.coin, deep,
                  (0, s * .195, 0), (-s * q, 0, 0))
        n = 44              # milled edge
        for i in range(n):
            a = TAU * i / n
            ball("mill", .03, self.coin, deep, (.908 * math.cos(a), 0, .908 * math.sin(a)),
                 (.5, 4.6, .8), (0, -a, 0), seg=10)
        text("rupee", "₹", 1.05, .10, self.coin, gold, (0, .21, .0), (0, 0, math.pi))
        text("brow", "₹", .30, .05, self.coin, gold, (0, -.215, .475))
        for s in (-1, 1):
            tube("leg", [(s * .30, 0, .30), (s * .31, -.01, .18), (s * .32, -.03, .09)], [.115] * 3, self.body, deep)
            ball("foot", .19, self.body, gold, (s * .33, -.10, .105), (1, 1.35, .58), seg=28)
        # Leaf tuft: two leaves with a fold down the middle.
        self.tuft = empty("tuft", self.coin, (0, 0, .86))
        out = []
        for i in range(41):
            u = i / 40
            out.append((.17 * math.sin(math.pi * u ** .8) ** .9, u * .62))
        out += [(-x, y) for x, y in reversed(out[1:-1])]
        for rot, sc in ((.42, .88), (-.62, .64)):
            l = empty("l", self.tuft)
            l.rotation_euler = (0, rot, 0)
            l.scale = (sc,) * 3
            solid("leaf", out, .035, l, leaf, .035)
            tube("vein", [(0, -.06, .03), (0, -.066, .28), (0, -.06, .53)], [.016, .013, .006], l, vein)
        self.face = Face(self.coin, gold, r=.215, gap=.30, z=.12, y=-.25, mouth_z=-.33, mouth_y=-.0, mouth_w=.12)
        for c, s in zip(self.face.cheeks, (-1, 1)):
            c.location = (s * .50, .03, -.27)

    def extra(self, clip, t):
        sway = .10 * math.sin(TAU * t + 1)
        if clip == "happy":
            sway = .45 * math.sin(TAU * t * 2)
        if clip == "poke":
            sway = .5 * wob(t, .05, 3.5, 4)
        if clip == "eat":
            sway = .3 * wob(t, .5, 4, 5)
        if clip == "sleepy":
            sway = .5 + .06 * math.sin(TAU * t)
        self.tuft.rotation_euler = (0, sway, 0)


# ------------------------------------------------------------------ Theepori

def flame_mesh(name, r, h, parent, mat, loc=(0, 0, 0), scale=(1, 1, 1)):
    p = [(0, 0), (.55, .04), (.92, .22), (1.0, .42), (.82, .66), (.48, .90), (.20, 1.12), (0, 1.32)]
    return lathe(name, [(a * r, b * h) for a, b in p], parent, mat, loc, scale=scale, seg=40)


class Theepori(Creature):
    yaw = -.16
    mouth = (0, -.6, 1.2)
    foot = .85

    def build(self):
        skin = clay("skin", "#FF8B22")
        dark = clay("dark", "#EE5A12")
        belly = clay("belly", "#FFE0AE", rough=.5)
        B = self.body
        ball("torso", .60, B, skin, (0, .04, .60), (1.0, .92, 1.0),
             shape=lambda x, y, z: (x * (1 - .16 * z), y * (1 - .16 * z), z))
        ball("belly", .47, B, belly, (0, -.185, .56), (.92, .82, 1.0))
        self.head = empty("head", B, (0, 0, .95))
        H = self.head
        ball("skull", .64, H, skin, (0, -.04, .34), (1.16, .96, .80), seg=48,
             shape=lambda x, y, z: (x * (1 - .10 * max(z, 0)), y * (1 + .10 * max(-y, 0)), z))
        for s in (-1, 1):
            ball("dome", .285, H, skin, (s * .38, -.12, .82))
            ball("nose", .026, H, dark, (s * .085, -.685, .40), (1, .5, 1), seg=12)
            for x, y, z, r in ((.60, -.10, .56, .085), (.69, .02, .36, .06), (.52, .20, .66, .07)):
                ball("spot", r, H, dark, (s * x, y, z), (.8, .9, .8), seg=16)
            ball("spot", .09, B, dark, (s * .47, .22, .82), (.6, .9, .9), seg=16)
        # Ember crest from brow to back.
        for y, z, k in ((-.12, .80, .8), (.12, .82, 1.0), (.36, .70, .8)):
            flame_mesh("crest", .10 * k, .24 * k, H, dark, (0, y, z))
        self.arms = []
        for s in (-1, 1):
            a = empty("arm", B, (s * .46, -.22, .80))
            ball("a", .13, a, skin, (s * .06, -.10, -.14), (.85, .95, 1.6), (.5, -s * .35, 0), seg=24)
            self.arms.append(a)
            ball("leg", .27, B, skin, (s * .40, -.06, .27), (.9, 1.1, .95))
            ball("foot", .19, B, skin, (s * .40, -.34, .11), (1.05, 1.3, .58), seg=28)
            for k in (-1, 0, 1):
                ball("toe", .058, B, belly, (s * .40 + k * .105, -.565 + abs(k) * .035, .075), seg=14)
        self.tail = empty("tail", B, (.15, .40, .32))
        pts = [(0, 0, 0), (.42, .16, -.16), (.86, .06, -.16), (1.10, -.12, .10), (1.10, -.20, .44), (.98, -.20, .66)]
        tube("tl", pts, [.27, .23, .175, .135, .10, .075], self.tail, skin)
        self.flame = empty("flame", self.tail, (.975, -.20, .62))
        F = self.flame
        flame_mesh("f1", .23, .50, F, clay("f1", "#FF5A0A", rough=.7, coat=0, emit=.35, bump=0, sss=0))
        flame_mesh("f2", .165, .36, F, clay("f2", "#FFA31A", rough=.7, coat=0, emit=.45, bump=0, sss=0), (0, 0, .015), (1, 1.62, 1))
        flame_mesh("f3", .095, .22, F, clay("f3", "#FFE45C", rough=.7, coat=0, emit=.6, bump=0, sss=0), (0, 0, .03), (1, 3.1, 1))
        self.face = Face(H, skin, r=.215, gap=.38, z=.86, y=-.265, bulge=True, mouth_z=-.60, mouth_y=-.445, mouth_w=.19)
        for c, s in zip(self.face.cheeks, (-1, 1)):
            c.location = (s * .49, -.27, -.53)
            c.rotation_euler = (0, 0, s * .6)
        self.smoke_mat = clay("smoke", "#F3EEF0", rough=.9, coat=0, sss=0, bump=0, emit=.35, alpha=.9)
        bpy.ops.mesh.primitive_torus_add(major_radius=1, minor_radius=.27, major_segments=48, minor_segments=20)
        self.smoke = bpy.context.object
        for p in self.smoke.data.polygons:
            p.use_smooth = True
        self.smoke.data.materials.append(self.smoke_mat)
        self.smoke.parent = self.root
        self.smoke.rotation_euler = (math.pi / 2, 0, 0)

    def extra(self, clip, t):
        s = math.sin(TAU * t)
        fl, tw = 1 + .07 * math.sin(TAU * 3 * t), .06 * s
        head = .015 * math.sin(TAU * t + .8)
        arm = .06 * s
        if clip == "eat":
            flare = bump01(t, .5, .95)
            fl += .75 * flare
            tw = .12 * math.sin(TAU * 2 * t) * flare
            head = .16 * ramp(t, .04, .18) * (1 - ramp(t, .46, .54))
            arm = .5 * bump01(t, .02, .55)
        elif clip == "happy":
            fl += .4 * bump01(t, .1, .8)
            tw = .3 * math.sin(TAU * 2 * t)
            arm = 1.3 * bump01(t, .12, .75)
        elif clip == "sleepy":
            fl, tw, head = .52 + .05 * s, -.08, -.10
        elif clip == "poke":
            fl += .5 * wob(t, .05, 3, 3)
            tw = .4 * wob(t, .05, 3, 4)
            arm = .7 * bump01(t, .0, .7)
        w = 1 + (fl - 1) * .45
        self.flame.scale = (w, w, fl)
        self.flame.rotation_euler = (0, .10 * math.sin(TAU * 2 * t + 1), 0)
        self.tail.rotation_euler = (0, tw * .35, tw)
        self.head.rotation_euler = (-head, 0, 0)
        for a, sd in zip(self.arms, (-1, 1)):
            a.rotation_euler = (-arm, -sd * arm * .5, 0)
        u = (t - .56) / .42
        on = clip == "eat" and 0 < u < 1
        show(self.smoke, on)
        if on:
            r = .10 + .24 * u ** .7
            self.smoke.scale = (r, r, r * .8)
            self.smoke.location = (-.05 * math.sin(u * 5), -.95, 1.28 + 1.05 * u)
            self.smoke_mat.node_tree.nodes["Principled BSDF"].inputs["Alpha"].default_value = .92 * (1 - u) ** .7


# ------------------------------------------------------------------ Biri

class Biri(Creature):
    yaw = .14
    mouth = (0, 0, 1.35)
    foot = .85

    def build(self):
        pot = clay("pot", "#FFB01A", rough=.36, coat=.45)
        band = clay("band", "#E8641C", rough=.42)
        cream = clay("cream", "#FFF0CF", rough=.5)
        rice = clay("rice", "#FFF6E0", rough=.55, sss=.25, bump=0)
        saff = clay("saff", "#FFC02E", rough=.5, sss=.25, bump=0)
        mint = clay("mint", "#3FA64A")
        nut = clay("nut", "#D98A3D")
        B = self.body
        lathe("pot", [(0, .10), (.34, .11), (.66, .24), (.90, .52), (.92, .80), (.78, 1.04), (.655, 1.13),
                      (.64, 1.18), (.72, 1.235), (.75, 1.265), (.71, 1.295), (.63, 1.27), (.60, 1.20), (.58, 1.12), (0, 1.10)], B, pot)
        # Painted band with cream dots under the neck.
        lathe("band", [(.862, .925), (.868, .955), (.795, 1.045), (.765, 1.045)], B, band, sub=2, scale=(1.012, 1.012, 1))
        for i in range(20):
            a = TAU * i / 20
            ball("dot", .036, B, cream, (.838 * math.cos(a), .838 * math.sin(a), .99), (1, 1, 1), seg=12)
        for s in (-1, 1):
            tube("ear", [(s * .80, 0, .92), (s * 1.02, 0, 1.06), (s * 1.20, 0, .90), (s * 1.12, 0, .66), (s * .86, 0, .66)],
                 [.075] * 5, B, band)
            ball("foot", .20, B, band, (s * .36, -.20, .10), (1, 1.3, .58), seg=28)
        # Rice, seen when the lid pops.
        ball("mound", .60, B, saff, (0, 0, 1.14), (1, 1, .36))
        rnd = random.Random(7)
        for i in range(210):
            a, u = rnd.random() * TAU, math.sqrt(rnd.random()) * .96
            z = math.sqrt(max(0, 1 - u * u))
            ball("grain", .030, B, rice if rnd.random() < .68 else saff,
                 (.58 * u * math.cos(a), .58 * u * math.sin(a), 1.145 + .215 * z),
                 (2.1, .8, .8), (rnd.uniform(-.5, .5), rnd.uniform(-.5, .5), rnd.random() * TAU), seg=8)
        for x, y, r in ((-.22, -.30, .3), (.20, -.20, 2.2)):
            ball("mint", .11, B, mint, (x, y, 1.345), (1.4, .75, .22), (.35, 0, r), seg=16)
        ball("nut", .08, B, nut, (.02, -.38, 1.325), (1.5, .8, .7), (0, 0, .5), seg=16)
        # Lid pivots around the rim centre.
        self.lid = empty("lid", B, (0, 0, 1.275))
        lathe("dome", [(0, .43), (.18, .42), (.40, .365), (.58, .27), (.70, .15), (.765, .03), (.765, -.02),
                       (.71, -.03), (.62, .10), (.42, .26), (0, .35)], self.lid, pot)
        lathe("ring", [(.455, .335), (.47, .36), (.565, .305), (.575, .27)], self.lid, band, scale=(1.01, 1.01, 1.01))
        lathe("neck", [(0, .40), (.10, .41), (.085, .47), (0, .48)], self.lid, band)
        ball("knob", .135, self.lid, band, (0, 0, .55), (1, 1, .9), seg=28)
        self.face = Face(B, pot, r=.205, gap=.33, z=.68, y=-.835, mouth_z=-.21, mouth_y=-.045, mouth_w=.12)
        self.face.toe = .36
        for i, s in enumerate((-1, 1)):
            for g in (self.face.eyes, self.face.arcs, self.face.sleep):
                g[i].location.y += .03
                g[i].rotation_euler = (0, 0, s * .36)
            c = self.face.cheeks[i]
            c.location = (s * .56, .17, -.20)
            c.rotation_euler = (0, 0, s * .65)
        self.steam_mat = clay("steam", "#FF8F9C", rough=.5, sss=.2, bump=0, emit=.25)
        self.heart = empty("heart", self.root)
        for s in (-1, 1):   # two soft lobes leaning together
            ball("lobe", .2, self.heart, self.steam_mat, (s * .072, 0, 0), (.60, .5, 1.0), (0, s * .70, 0), seg=32)

    def extra(self, clip, t):
        s = math.sin(TAU * t)
        up, tip, turn = .012 + .012 * math.sin(TAU * 2 * t), .035 * s, 0
        if clip == "eat":
            o = ramp(t, .04, .17) * (1 - ramp(t, .72, .80))
            up = .50 * o + .05 * bump01(t, .80, .92)
            tip = .55 * o + .10 * wob(t, .78, 6, 9)
        elif clip == "happy":
            up = .30 * bump01(t, .30, .84)
            tip = .22 * math.sin(TAU * 2 * t) * bump01(t, .1, .9)
        elif clip == "sleepy":
            up = .02 + .05 * max(0, s) ** 2
            tip = .05 * max(0, s)
        elif clip == "poke":
            up = .20 * bump01(t, .05, .4)
            tip = .32 * wob(t, .08, 3.4, 3.6)
        self.lid.location = (.34 * tip if clip == "eat" else 0, 0, 1.275 + up)
        self.lid.rotation_euler = (0, tip, turn)
        u = (t - .50) / .46
        on = clip == "eat" and 0 < u < 1
        show(self.heart, on)
        if on:
            k = (.4 + .9 * ramp(u, 0, .45)) * (1 - ramp(u, .72, 1))
            self.heart.scale = (k, k, k)
            self.heart.location = (-.42 - .10 * math.sin(u * 5), -.75, 1.35 + .85 * u)
            self.heart.rotation_euler = (0, .18 * math.sin(u * 6), 0)


CAST = {"chillu": Chillu, "theepori": Theepori, "biri": Biri}
