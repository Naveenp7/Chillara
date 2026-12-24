"""The rest of the family. Same rules as creatures.py."""
import math
import random
import bpy
from common import *
from creatures import Creature, wob, bump01, ramp

S2 = math.sin


def feet(c, mat, x=.34, y=-.14, z=.10, r=.18):
    for s in (-1, 1):
        ball("foot", r, c.body, mat, (s * x, y, z), (1, 1.3, .58), seg=28)


def place_cheeks(face, x, y, z, yaw=.5):
    for c, s in zip(face.cheeks, (-1, 1)):
        c.location = (s * x, y, z)
        c.rotation_euler = (0, 0, s * yaw)


def arms_wave(arms, a):
    for o, s in zip(arms, (-1, 1)):
        o.rotation_euler = (-a, -s * a * .5, 0)


class Chaya(Creature):
    """Cat curled inside a tea glass. Steam curls into a smile."""
    mouth, foot = (0, -.4, 1.35), .66

    def build(self):
        fur, dark = clay("fur", "#D9904A"), clay("dark", "#A9602A")
        cream = clay("cream", "#FFE9CB", rough=.5)
        tea = clay("tea", "#CE6F22", rough=.25, coat=.8, sss=.1, emit=.12)
        foam = clay("foam", "#F5D3A2", rough=.6)
        glass = clay("glass", "#E9F6FF", rough=.05, coat=1, sss=0, bump=0, alpha=.13)
        B = self.body
        lathe("tea", [(0, .10), (.44, .10), (.47, .14), (.56, .80), (.55, .86), (0, .86)], B, tea)
        lathe("foam", [(0, .87), (.50, .88), (.555, .85), (.55, .80)], B, foam)
        lathe("glass", [(0, .02), (.46, .02), (.52, .08), (.58, .55), (.64, 1.02), (.665, 1.04), (.64, 1.05),
                        (.60, 1.0), (.55, .55), (.49, .14)], B, glass)
        for k in range(10):
            a = TAU * k / 10
            tube("rib", [(.525 * math.cos(a), .525 * S2(a), .10), (.56 * math.cos(a), .56 * S2(a), .34),
                         (.585 * math.cos(a), .585 * S2(a), .52)], [.022] * 3, B, glass)
        self.head = H = empty("head", B, (0, 0, 1.22))
        ball("skull", .58, H, fur, (0, 0, .10), (1.12, .95, .88), seg=48)
        for s in (-1, 1):
            e = empty("e", H, (s * .40, 0, .47))
            e.rotation_euler = (0, s * .42, 0)
            lathe("ear", [(0, .34), (.05, .30), (.17, .08), (.20, 0), (0, -.04)], e, fur, scale=(1, .6, 1))
            lathe("in", [(0, .25), (.03, .22), (.10, .06), (.12, 0), (0, -.04)], e, cream, (0, -.07, .01), scale=(1, .5, 1))
            ball("paw", .125, B, fur, (s * .36, -.52, 1.04), (.95, .9, .8), seg=24)
            for k in (-1, 1):
                tube("wh", [(s * .44, -.42, -.02 + k * .05), (s * .60, -.42, .0 + k * .07), (s * .76, -.36, .02 + k * .10)],
                     [.012, .010, .005], H, dark)
        for x in (-.12, 0, .12):
            ball("stripe", .10, H, dark, (x, -.10, .585 - abs(x) * .22), (.32, 1.2, .35), seg=16)
        ball("muz", .17, H, cream, (0, -.47, -.06), (1.25, .55, .8), seg=24)
        ball("nose", .038, H, dark, (0, -.575, .01), (1.3, .6, .9), seg=14)
        self.tail = empty("tail", B, (.40, .28, .95))
        tube("tl", [(0, 0, -.1), (.22, .05, .18), (.42, 0, .36), (.40, -.05, .66), (.24, -.05, .74)],
             [.10, .10, .095, .085, .07], self.tail, fur)
        self.face = Face(H, fur, r=.165, gap=.27, z=.17, y=-.47, mouth_z=-.27, mouth_y=-.10, mouth_w=.09)
        place_cheeks(self.face, .43, .10, -.17)
        self.steam_m = clay("steam", "#FFF7EC", rough=.9, coat=0, sss=0, bump=0, emit=.5, alpha=.95)
        self.steam = tube("st", [(-.30, 0, .10), (-.20, 0, -.10), (.20, 0, -.10), (.30, 0, .10)], [.045] * 4, self.root, self.steam_m)

    def extra(self, clip, t):
        s = S2(TAU * t)
        tw, tilt = .12 * s, .03 * s
        if clip == "eat":
            tilt = .1 * S2(TAU * 3 * t) * bump01(t, .55, .95)
        if clip == "happy":
            tw, tilt = .6 * S2(TAU * 3 * t), .12 * s
        if clip == "sleepy":
            tw, tilt = -.35 + .05 * s, .16
        if clip == "poke":
            tw = .8 * wob(t, .02, 4, 4)
        self.tail.rotation_euler = (0, tw, 0)
        self.head.rotation_euler = (0, tilt, 0)
        self.head.location.z = 1.22 - (.10 if clip == "sleepy" else 0)
        u = (t - .52) / .44
        on = clip == "eat" and 0 < u < 1
        show(self.steam, on)
        if on:
            k = .4 + .9 * ramp(u, 0, .5)
            self.steam.scale = (k, 1, k * ramp(u, .1, .5))
            self.steam.location = (0, -.6, 1.95 + .55 * u)
            self.steam_m.node_tree.nodes["Principled BSDF"].inputs["Alpha"].default_value = .95 * (1 - ramp(u, .6, 1))


class Thenga(Creature):
    """Coconut with crab legs. Dances sideways."""
    mouth, foot = (0, -.7, .8), .95

    def build(self):
        green, dark = clay("green", "#5DBB46"), clay("dg", "#3E9636")
        cap = clay("cap", "#C79A5B", rough=.7)
        crab = clay("crab", "#F2894B")
        B = self.body
        ball("nut", .74, B, green, (0, 0, .98), (1, .95, 1.06), seg=56,
             shape=lambda x, y, z: (x * (1 + .035 * math.cos(3 * math.atan2(y, x))), y * (1 + .035 * math.cos(3 * math.atan2(y, x))), z))
        for k in range(6):
            a = TAU * k / 6
            o = ball("sep", .20, B, cap, (.17 * math.cos(a), .17 * S2(a), 1.735), (1.25, .7, .22), (0, .35, a), seg=20)
        tube("stem", [(0, 0, 1.72), (.02, 0, 1.84), (.07, 0, 1.95)], [.06, .05, .055], B, cap)
        ball("shine", .1, B, clay("hl", "#A6E387"), (-.40, -.50, 1.36), (.9, .3, 1.5), (0, -.5, -.6), seg=16)
        self.legs = []
        for s in (-1, 1):
            for k in range(3):
                e = empty("leg", B, (s * .48, .16 - k * .20, .52))
                tube("l", [(0, 0, 0), (s * .28, -.02, .06), (s * .44, -.04, -.18), (s * .47, -.05, -.46)], [.085, .08, .065, .035], e, crab)
                self.legs.append((e, s, k))
        self.claws = []
        for s in (-1, 1):
            e = empty("claw", B, (s * .66, -.30, .86))
            tube("a", [(0, 0, 0), (s * .16, -.06, .04), (s * .26, -.10, .18)], [.075, .07, .065], e, crab)
            ball("c1", .17, e, crab, (s * .30, -.12, .32), (.75, .7, 1.15), (0, s * .5, 0), seg=24)
            ball("c2", .10, e, crab, (s * .17, -.12, .40), (.7, .7, 1.3), (0, -s * .3, 0), seg=20)
            self.claws.append(e)
        self.face = Face(B, green, r=.195, gap=.29, z=1.08, y=-.665, mouth_z=-.27, mouth_y=-.07)
        self.face.toe = .26
        place_cheeks(self.face, .50, .13, -.20)

    def extra(self, clip, t):
        step = .5 * S2(TAU * 2 * t) if clip in ("happy", "eat") else .06 * S2(TAU * t)
        x = 0
        if clip == "eat":
            g = bump01(t, .52, .98)
            x, step = .32 * S2(TAU * 2 * (t - .5)) * g, .55 * S2(TAU * 6 * t) * g
        if clip == "poke":
            step = .6 * wob(t, 0, 5, 4)
        self.root.location.x = x
        for e, s, k in self.legs:
            e.rotation_euler = (0, s * step * (1 if k % 2 else -1) * .6, (k - 1) * -.25 * s)
        lift = dict(idle=.1 * S2(TAU * t), eat=.7 * bump01(t, .5, 1), happy=1.0 * bump01(t, .1, .8), sleepy=-.35, poke=.7 * bump01(t, 0, .7))[clip]
        for e, s in zip(self.claws, (-1, 1)):
            e.rotation_euler = (0, -s * lift * .7, 0)


class Chakram(Creature):
    """Armadillo that rolls into a wheel."""
    mouth, foot = (-.55, -.45, .75), .85
    yaw = -.30

    def build(self):
        shell, band = clay("shell", "#2F6BE0"), clay("band", "#7FB0FF")
        skin = clay("skin", "#F6C9A0")
        nose = clay("nose", "#3A4A78")
        self.normal = N = empty("n", self.body)
        ball("belly", .56, N, skin, (0, -.04, .56), (1.12, .86, .88))
        for k in range(7):
            a = -.95 + k * .32
            r = .70 - .05 * abs(k - 3)
            o = lathe("sh", [(r - .06, -.12), (r, -.10), (r + .035, 0), (r, .10), (r - .06, .12)], N, band if k % 2 else shell,
                      (S2(a) * .52, .08, .56 + .02 * math.cos(a)), (0, math.pi / 2 + a * .25, 0), sub=1, scale=(1.0, .86, 1.0))
        ball("back", .70, N, shell, (.02, .10, .60), (1.10, .84, .96))
        self.head = H = empty("h", N, (-.10, -.52, .72))
        ball("sk", .40, H, skin, (0, -.06, 0), (1.10, .92, .92), seg=40)
        ball("snout", .17, H, skin, (0, -.44, -.10), (.95, 1.1, .78), seg=28)
        ball("ns", .065, H, nose, (0, -.625, -.07), (1.2, .7, .9), seg=16)
        ball("cap", .40, H, shell, (0, .06, .10), (1.08, .92, .86), seg=40)
        for s in (-1, 1):
            ball("ear", .15, H, shell, (s * .30, .06, .40), (.62, .45, 1.35), (0, s * .35, 0), seg=24)
            ball("in", .10, H, skin, (s * .30, .0, .40), (.6, .4, 1.3), (0, s * .35, 0), seg=20)
        feet(self, skin, .36, -.36, .10, .16)
        self.feet = [o for o in self.body.children if o.name.startswith("foot")]
        self.tail = tube("tail", [(.62, .20, .42), (.86, .16, .28), (1.05, .06, .22), (1.18, -.04, .30)], [.13, .10, .07, .035], N, shell)
        self.face = Face(H, skin, r=.125, gap=.205, z=.05, y=-.385, mouth_z=-.265, mouth_y=-.10, mouth_w=.07, cheeks=False)
        # The wheel: tyre, rim and shell segments.
        self.wheel = W = empty("w", self.root, (0, 0, .82))
        q = math.pi / 2
        lathe("tyre", [(.62, -.20), (.76, -.22), (.82, -.12), (.83, 0), (.82, .12), (.76, .22), (.62, .20)], W, shell, rot=(q, 0, 0))
        for k in range(12):
            a = TAU * k / 12
            ball("tread", .10, W, band, (.815 * math.cos(a), 0, .815 * S2(a)), (.38, 2.05, .95), (0, -a, 0), seg=16)
        lathe("hub", [(0, .13), (.30, .15), (.60, .10), (.66, 0), (.60, -.10), (.30, -.15), (0, -.13)], W, skin, rot=(q, 0, 0))
        for k in range(5):
            a = TAU * k / 5
            ball("bolt", .06, W, shell, (.36 * math.cos(a), -.14, .36 * S2(a)), (1, .5, 1), seg=14)

    def extra(self, clip, t):
        s = S2(TAU * t)
        roll = clip == "eat" and .56 <= t < .97 or clip == "happy" and .16 < t < .7
        show(self.normal, not roll)
        for f in self.feet:
            show(f, not roll)
        show(self.wheel, roll)
        if not roll:
            f = self.face
            show(f.root, True)
            f.set(**self._face(clip, t))
        if clip == "eat" and roll:
            u = (t - .56) / .41
            self.root.location.x = -.42 * S2(TAU * u)
            self.wheel.rotation_euler = (0, TAU * 2 * u, 0)
            self.wheel.scale = (1, 1, 1)
        elif roll:
            u = (t - .16) / .54
            self.root.location.x = 0
            self.wheel.rotation_euler = (0, TAU * u, 0)
        else:
            self.root.location.x = 0
        self.head.rotation_euler = (.04 * s + (.25 if clip == "sleepy" else 0) - (.3 * bump01(t, .05, .55) if clip == "eat" else 0), 0, .10 * s if clip != "sleepy" else 0)

    def _face(self, clip, t):
        from creatures import base_motion
        return base_motion(clip, t)[3]


class Autto(Creature):
    """Turtle whose shell is an auto-rickshaw."""
    mouth, foot = (-.52, -.55, .62), 1.0
    yaw = -.42

    def build(self):
        yel, blk = clay("yel", "#FFCF21"), clay("blk", "#2F3440", rough=.5)
        grn = clay("grn", "#54B56A")
        skin = clay("tskin", "#8AD08C")
        glass = clay("gl", "#CDEEFF", rough=.1, coat=1, sss=0, bump=0)
        lamp = clay("lamp", "#FFF3B8", emit=.6, bump=0)
        red = clay("red", "#E8432E")
        B = self.body
        self.cab = C = empty("cab", B, (.16, 0, .29))
        body = [(-.72, .10), (-.66, .02), (.62, .02), (.70, .12), (.70, .54), (-.60, .54), (-.70, .40)]
        solid("low", body, .78, C, grn, .07)
        solid("stripe", [(-.735, .40), (.715, .40), (.715, .50), (-.68, .50)], .84, C, yel, .05)
        roof = [(-.56, 1.02), (-.44, 1.20), (-.10, 1.30), (.40, 1.29), (.66, 1.17), (.74, .94), (.66, .94), (-.50, .94)]
        solid("roof", roof, .80, C, yel, .07)
        for x, y in ((-.55, -.38), (-.55, .38), (.66, -.38), (.66, .38), (.10, -.38), (.10, .38)):
            tube("post", [(x, y, .5), (x * .99, y, .75), (x * .97, y, 1.0)], [.035] * 3, C, blk)
        solid("wind", [(-.03, .56), (.03, .56), (.03, .96), (-.03, .96)], .62, C, glass, .02, (-.58, 0, 0))
        solid("seat", [(.12, .50), (.58, .50), (.62, .92), (.50, .92), (.44, .66), (.12, .64)], .60, C, red, .04)
        self.wheels = []
        for x, y in ((-.42, -.42), (.46, -.42), (.46, .42), (-.42, .42)):
            w = empty("wh", C, (x, y, .0))
            lathe("ty", [(.10, -.07), (.19, -.08), (.225, 0), (.19, .08), (.10, .07)], w, blk, rot=(math.pi / 2, 0, 0))
            ball("hb", .11, w, yel, scale=(1, .8, 1), seg=20)
            ball("nt", .035, w, blk, (.06, -.09 if y < 0 else .09, 0), seg=10)
            self.wheels.append(w)
        self.head = H = empty("hd", B, (-.70, -.12, .74))
        tube("neck", [(.30, .08, -.22), (.14, .04, -.14), (0, 0, -.02)], [.16, .16, .15], H, skin)
        ball("hd", .40, H, skin, (0, 0, .14), (1.05, 1, .94), seg=44)
        ball("lamp", .10, C, lamp, (-.735, -.24, .26), (.6, 1, 1), seg=20)
        for x in (-.44, .56):
            for y in (-.44,):
                ball("ft", .17, B, skin, (x + .06, y - .14, .10), (1.2, 1, .6), seg=24)
        self.face = Face(H, skin, r=.15, gap=.205, z=.20, y=-.335, mouth_z=-.21, mouth_y=-.045, mouth_w=.085)
        self.face.toe = .3
        self.face.root.rotation_euler = (0, 0, -.10)
        place_cheeks(self.face, .315, .10, -.13, .7)
        self.beep = []
        note = clay("beep", "#FF7A3C", bump=0, emit=.3)
        for k in range(3):
            r = .10 + k * .10
            self.beep.append(tube("bp", [(-r * .70, 0, r * .70), (-r * 1.12, 0, 0.0), (-r * .70, 0, -r * .70)], [.028] * 3, self.root, note, (-1.12, -.5, .62 + .36)))

    def extra(self, clip, t):
        s = S2(TAU * t)
        k = dict(idle=.012, eat=.05 * bump01(t, .52, 1), happy=.06, sleepy=.004, poke=.05)[clip]
        self.cab.rotation_euler = (0, k * S2(TAU * 6 * t), 0)
        spin = dict(idle=0, eat=TAU * ramp(t, .5, 1), happy=TAU * 2 * t, sleepy=0, poke=0)[clip]
        for w in self.wheels:
            w.rotation_euler = (0, -spin, 0)
        self.head.rotation_euler = (0, .06 * s + (.35 if clip == "sleepy" else 0), 0)
        self.head.location.x = -.70 + (.16 if clip == "sleepy" else 0) - (.08 * bump01(t, .03, .55) if clip == "eat" else 0) + (.22 * bump01(t, 0, .6) if clip == "poke" else 0)
        for i, b in enumerate(self.beep):
            on = clip == "eat" and .56 + i * .05 < t < .92 and int(t * 12) % 3 != 0
            show(b, on)


class Kavar(Creature):
    """Paper bag with handles for ears."""
    mouth, foot = (0, 0, 1.55), .72
    yaw = .20

    def build(self):
        pap, dk = clay("pap", "#FF85B3", rough=.7, coat=0, bump=.14), clay("dk", "#E85C95", rough=.7, coat=0)
        inn = clay("inn", "#B93E72", rough=.9, coat=0, bump=0)
        rib, tis = clay("rib", "#FFFFFF", rough=.5), clay("tis", "#FFF0B8", rough=.8, coat=0)
        B = self.body
        W, D, H, n = .62, .40, 1.45, 14
        v, f = [], []
        per = []
        for sx, sy, ex, ey in ((-1, -1, 1, -1), (1, -1, 1, 1), (1, 1, -1, 1), (-1, 1, -1, -1)):
            per += [(sx + (ex - sx) * i / n, sy + (ey - sy) * i / n) for i in range(n)]
        rows = 12
        for r in range(rows + 1):
            z = r / rows
            flare = 1 + .10 * z
            for i, (x, y) in enumerate(per):
                tooth = (.07 if i % 2 else 0) if r == rows else 0
                dent = .03 * S2(5 * z * math.pi + x * 3) * (1 - abs(x)) * (1 if abs(y) == 1 else 0)
                v.append((x * W * flare, y * D * flare * (1 - .06 * S2(math.pi * z)) + dent, .06 + z * H + tooth))
        m = len(per)
        for r in range(rows):
            for i in range(m):
                j = (i + 1) % m
                f.append((r * m + i, r * m + j, (r + 1) * m + j, (r + 1) * m + i))
        f.append(tuple(range(m - 1, -1, -1)))
        bag = link(mesh_obj("bag", v, f), B, pap)
        b = bag.modifiers.new("s", "SOLIDIFY")
        b.thickness = .035
        e = bag.modifiers.new("b", "BEVEL")
        e.width, e.segments, e.limit_method = .035, 3, "ANGLE"
        solid("dark", [(-W * .98, 0), (W * .98, 0), (W * .98, .02), (-W * .98, .02)], D * 1.8, B, inn, .01, (0, 0, 1.12))
        self.tissue = []
        for i, (x, y, r) in enumerate(((-.28, .0, .30), (.10, .10, .34), (.36, -.04, .26))):
            self.tissue.append(ball("ts", r, B, tis if i % 2 else rib, (x, y, 1.40), (.9, .7, 1.1), seg=24,
                                    shape=lambda x, y, z: (x * (1 + .18 * S2(7 * math.atan2(y, x))), y * (1 + .18 * S2(7 * math.atan2(y, x))), z)))
        self.ears = []
        for s in (-1, 1):
            e = empty("ear", B, (s * .32, -.36, 1.46))
            tube("h", [(-.17, 0, -.10), (-.18, 0, .26), (-.10, 0, .48), (.10, 0, .48), (.18, 0, .26), (.17, 0, -.10)], [.045] * 6, e, dk)
            self.ears.append(e)
        lathe("tagb", [(0, .02), (.13, .02), (.15, 0), (.13, -.02), (0, -.02)], B, rib, (.42, -.445, .30), (math.pi / 2, 0, 0))
        solid("ht", [(x * .07, y * .07) for x, y in heart_soft()], .02, B, dk, .012, (.42, -.475, .30))
        feet(self, dk, .30, -.22, .09, .16)
        self.face = Face(B, pap, r=.185, gap=.27, z=.86, y=-.415, mouth_z=-.25, mouth_y=-.045)
        place_cheeks(self.face, .45, -.01, -.19, 0)

    def extra(self, clip, t):
        s = S2(TAU * t)
        a = dict(idle=.05 * s, eat=.35 * bump01(t, .5, .95) * S2(TAU * 3 * t), happy=.4 * S2(TAU * 2 * t), sleepy=.55, poke=.5 * wob(t, .02, 4, 4))[clip]
        for e, k in zip(self.ears, (-1, 1)):
            e.rotation_euler = (dict(sleepy=.7).get(clip, 0) + (.0), k * a, 0)
        if clip == "eat":   # peek inside itself
            p = bump01(t, .55, .98)
            self.body.rotation_euler = (.30 * p, 0, 0)
        up = .10 * bump01(t, .5, .8) if clip == "eat" else .10 * bump01(t, .1, .8) if clip == "happy" else 0
        for i, o in enumerate(self.tissue):
            o.location.z = 1.40 + up * (1 + .4 * i)


def heart_soft(n=40):
    out = []
    for i in range(n):
        t = TAU * (i + .5) / n
        out.append((math.sin(t) ** 3, (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)) / 16))
    return out


class Minnu(Creature):
    """Firefly with a bulb for a tail."""
    mouth, foot = (0, -.6, 1.15), .52
    yaw = -.18

    def build(self):
        lem, dk = clay("lem", "#FFE14A"), clay("dk", "#6B4A2E")
        wing = clay("wing", "#E6F6FF", rough=.2, coat=.6, sss=0, bump=0, alpha=.62)
        self.glow = clay("bulb", "#FFE45A", rough=.2, coat=1, sss=0, bump=0, emit=.3)
        cap = clay("cap", "#B9C2CC", rough=.3, metal=.5)
        B = self.body
        self.fly = F = empty("fly", B, (0, 0, .22))
        ball("hd", .56, F, lem, (0, -.02, 1.05), (1.1, .95, .92), seg=48)
        ball("bd", .34, F, dk, (0, .10, .56), (1, .95, 1.05), seg=36)
        ball("st", .345, F, lem, (0, .10, .56), (1.02, .97, .34), seg=36)
        self.tail = T = empty("tail", F, (.12, .22, .34))
        lathe("cap", [(0, .02), (.16, .02), (.18, -.02), (.17, -.06), (.19, -.08), (.17, -.12), (.19, -.14), (.16, -.18), (0, -.18)], T, cap, rot=(0, -.7, 0))
        ball("bulb", .27, T, self.glow, (.26, 0, -.30), (1, 1, 1.05), (0, -.7, 0), seg=36)
        self.wings = []
        for s in (-1, 1):
            w = empty("w", F, (s * .20, .28, .78))
            ball("w1", .42, w, wing, (s * .42, .04, .20), (1.05, .10, .58), (0, -s * .45, 0), seg=32)
            ball("w2", .28, w, wing, (s * .32, .06, -.10), (1.05, .10, .55), (0, s * .30, 0), seg=28)
            self.wings.append((w, s))
            tube("ant", [(s * .16, -.02, 1.50), (s * .24, -.04, 1.72), (s * .36, -.05, 1.84)], [.028, .024, .02], F, dk)
            ball("tip", .065, F, self.glow, (s * .37, -.05, 1.86), seg=18)
            ball("ft", .10, F, dk, (s * .16, -.06, .24), (1, 1.2, .8), seg=20)
        self.face = Face(F, lem, r=.18, gap=.255, z=1.10, y=-.475, mouth_z=-.26, mouth_y=-.045)
        self.face.toe = .2
        place_cheeks(self.face, .44, .10, -.18)

    def extra(self, clip, t):
        s = S2(TAU * t)
        hover = 0 if clip == "sleepy" else .10 + .05 * s
        self.fly.location.z = (.02 if clip == "sleepy" else .12) + hover
        self.height += max(0, hover) * .6
        flap = 0 if clip == "sleepy" else .45 * S2(TAU * (6 if clip in ("idle", "poke") else 8) * t)
        for w, k in self.wings:
            w.rotation_euler = (0, 0, k * (flap * .8 + (.9 if clip == "sleepy" else 0)))
        g = dict(idle=.3 + .12 * s, eat=.3 + .9 * bump01(t, .5, 1), happy=.7 + .35 * S2(TAU * 3 * t), sleepy=.06, poke=.3 + .7 * (1 if int(t * 10) % 2 else 0) * (1 - t))[clip]
        self.glow.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = g
        self.tail.rotation_euler = (0, .12 * S2(TAU * t + 1), 0)


class Loopy(Creature):
    """Ring-shaped snake that spins like a loading ring."""
    mouth, foot = (-.10, -.5, 1.55), .55
    yaw = .12

    def build(self):
        vio, lt = clay("vio", "#8B5CF6"), clay("lt", "#C7AEFF")
        B = self.body
        self.ring = R = empty("ring", B, (0, 0, .80))
        n, pts, rad = 26, [], []
        for i in range(n):
            u = i / (n - 1)
            a = math.pi * .56 + u * TAU * .90
            pts.append((.60 * math.cos(a), .10 * S2(a * .5), .60 * S2(a)))
            rad.append(.215 * (1 - .78 * max(0, (u - .45) / .55) ** 1.6))
        tube("bd", pts, rad, R, vio)
        for i in range(3, n - 3, 3):
            x, y, z = pts[i]
            a = math.atan2(z, x)
            r = rad[i]
            for f in (-1, 1):
                ball("sp", r * .46, R, lt, (x, y + f * r * .86, z), (1, .4, 1), seg=16)
        self.head = H = empty("hd", R, (-.06, -.10, .66))
        ball("hd", .36, H, vio, (0, 0, .10), (1.18, 1.0, .88), seg=44)
        self.tongue = tube("tg", [(0, -.36, -.08), (0, -.48, -.12), (.0, -.58, -.10)], [.026, .024, .018], H, clay("tg", "#FF5E7D"))
        self.face = Face(H, vio, r=.145, gap=.20, z=.16, y=-.315, mouth_z=-.20, mouth_y=-.05, mouth_w=.09)
        self.face.toe = .22
        place_cheeks(self.face, .33, .09, -.13)

    def extra(self, clip, t):
        s = S2(TAU * t)
        a = .10 * s
        if clip == "eat":
            a = TAU * 2 * ramp(t, .54, .98)
        if clip == "happy":
            a = TAU * ramp(t, .15, .75)
        if clip == "sleepy":
            a = .35 + .05 * s
        if clip == "poke":
            a = .8 * wob(t, 0, 2.5, 4)
        self.ring.rotation_euler = (0, a, 0)
        # The head stays upright unless it is spinning fast.
        self.head.rotation_euler = (0, 0 if clip in ("eat", "happy") else -a * .8, 0)
        show(self.tongue, clip == "idle" and .30 < t < .46 or clip == "poke" and t < .4)


class Thulasi(Creature):
    """Leaf sprite with dewdrop eyes. Blooms."""
    mouth, foot = (0, -.55, .72), .66
    yaw = .16

    def build(self):
        mint, leafm = clay("mint", "#7FDDB4"), clay("leaf", "#35A46C")
        lf2, vein = clay("lf2", "#58C489"), clay("vn", "#23804F", bump=0)
        dew = clay("dew", "#DDF7FF", rough=.05, coat=1, sss=0, bump=0, alpha=.75)
        pet, mid = clay("pet", "#B78BF0"), clay("mid", "#FFE27A")
        B = self.body
        ball("bd", .62, B, mint, (0, 0, .70), (1, .92, 1.0), seg=52,
             shape=lambda x, y, z: (x * (1 - .20 * max(z, 0) ** 1.5), y * (1 - .20 * max(z, 0) ** 1.5), z))
        out = []
        for i in range(37):
            u = i / 36
            out.append((.20 * S2(math.pi * u ** .8) ** .9 * (1 + .06 * S2(40 * u)), u * .78))
        out += [(-x, y) for x, y in reversed(out[1:-1])]
        self.leaves = []
        for k, (ry, rz, sc, m) in enumerate(((-.95, 0, 1.0, leafm), (.95, 0, 1.0, leafm), (-.42, .0, .92, lf2), (.42, 0, .92, lf2))):
            e = empty("lf", B, (0, .05 + (k // 2) * -.07, 1.22))
            e.scale = (sc,) * 3
            solid("lf", out, .03, e, m, .03)
            tube("vn", [(0, -.05, .04), (0, -.055, .38), (0, -.05, .70)], [.016, .013, .006], e, vein)
            self.leaves.append((e, ry))
        self.bloom = empty("bl", B, (0, -.10, 1.34))
        for k in range(6):
            a = TAU * k / 6
            ball("p", .16, self.bloom, pet, (.17 * math.cos(a), 0, .17 * S2(a)), (1, .42, 1), seg=22)
        ball("m", .11, self.bloom, mid, (0, -.07, 0), (1, .7, 1), seg=20)
        self.arms = []
        for s in (-1, 1):
            e = empty("arm", B, (s * .54, -.10, .72))
            solid("al", [(x * .62, -y * .50) for x, y in out], .03, e, lf2, .03, rot=(0, s * -.5, 0))
            self.arms.append(e)
        for x, z, r in ((-.36, 1.05, .055), (.44, .38, .07)):
            ball("dew", r, B, dew, (x, -.50, z), seg=18)
        feet(self, leafm, .28, -.14, .10, .16)
        self.face = Face(B, mint, r=.185, gap=.26, z=.78, y=-.535, mouth_z=-.25, mouth_y=-.05)
        self.face.toe = .24
        place_cheeks(self.face, .45, .12, -.18)

    def extra(self, clip, t):
        s = S2(TAU * t)
        b = dict(idle=0, eat=ramp(t, .52, .70) * (1 - ramp(t, .90, 1)), happy=bump01(t, .05, .95), sleepy=0, poke=0)[clip]
        show(self.bloom, b > .02)
        k = max(.02, b) * (1.1 + .08 * S2(TAU * 3 * t))
        self.bloom.scale = (k, k, k)
        self.bloom.location.z = 1.30 + .16 * b
        open_ = dict(idle=.04 * s, eat=.18 * b, happy=.2 * S2(TAU * 2 * t), sleepy=.55, poke=.5 * wob(t, .02, 4, 4))[clip]
        for e, ry in self.leaves:
            e.rotation_euler = (0, ry * (1 + open_), 0)
        arms_wave(self.arms, dict(idle=.1 * s, eat=.9 * b, happy=1.4 * bump01(t, .1, .8), sleepy=-.1, poke=.9 * bump01(t, 0, .7))[clip])


class Popo(Creature):
    """Owl made of popcorn, sitting in its tub."""
    mouth, foot = (0, -.55, 1.15), .66
    yaw = -.12

    def build(self):
        pop = clay("pop", "#FFF4DC", rough=.65, coat=0, sss=.3)
        but = clay("but", "#FFDC8C", rough=.6, coat=0, sss=.3)
        cor, wht = clay("cor", "#FF6F5E"), clay("wht", "#FFF8F0")
        beak = clay("beak", "#FFA62B")
        B = self.body
        n = 16
        for k in range(n):
            a0, a1 = TAU * k / n, TAU * (k + 1) / n
            v = []
            for z, r in ((.04, .42), (.62, .575)):
                for j in range(5):
                    a = a0 + (a1 - a0) * j / 4
                    q = r * (1 + .035 * S2(math.pi * j / 4))
                    v.append((q * math.cos(a), q * S2(a), z))
            f = [(j, j + 1, j + 6, j + 5) for j in range(4)]
            o = link(mesh_obj("tub", v, f), B, cor if k % 2 else wht)
            m = o.modifiers.new("s", "SOLIDIFY")
            m.thickness = .04
        lathe("rim", [(.56, .60), (.61, .61), (.625, .64), (.60, .67), (.55, .66)], B, cor)
        lathe("bot", [(0, .05), (.42, .05), (.40, .02), (0, .02)], B, cor)
        self.up = U = empty("up", B, (0, 0, .62))
        rnd = random.Random(5)
        ball("core", .54, U, pop, (0, 0, .42), (1.04, .92, 1.08), seg=40)
        pts = []
        while len(pts) < 46:
            a, z = rnd.random() * TAU, rnd.uniform(-.75, .98)
            q = math.sqrt(1 - z * z)
            p = Vector((q * math.cos(a), q * S2(a), z))
            if p.y < -.55 and z < .60 and abs(p.x) < .62:
                continue
            if all((p - o).length > .34 for o in pts):
                pts.append(p)
            elif rnd.random() < .004:
                break
        for p in pts:
            r = rnd.uniform(.13, .18)
            c = (p.x * .56, p.y * .50, .42 + p.z * .58)
            m = but if rnd.random() < .3 else pop
            ball("k", r, U, m, c, seg=18)
            for _ in range(2):
                d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))).normalized() * r * .7
                ball("k", r * .62, U, m, (c[0] + d.x, c[1] + d.y, c[2] + d.z), seg=14)
        for s in (-1, 1):
            for i in range(3):
                ball("ear", .13 - i * .03, U, pop, (s * (.36 + i * .06), -.02, .98 + i * .11), seg=18)
        self.wings = []
        for s in (-1, 1):
            e = empty("wg", U, (s * .56, -.10, .50))
            for i in range(4):
                ball("w", .15 - i * .018, e, but if i % 2 else pop, (s * (.05 + i * .02), -.02, -i * .13), (.8, .8, 1), seg=18)
            self.wings.append(e)
            ball("disc", .27, U, wht, (s * .215, -.44, .52), (1, .30, 1), (0, 0, s * .22), seg=32)
        lathe("bk", [(0, .12), (.07, .08), (.085, .02), (.05, -.08), (0, -.14)], U, beak, (0, -.60, .40), scale=(1, .8, 1))
        self.face = Face(U, pop, r=.165, gap=.215, z=.53, y=-.50, mouth_z=-.30, mouth_y=-.0, mouth_w=.07)
        self.face.toe = .22
        for o in (self.face.smile, self.face.mouth):
            o.scale = (0, 0, 0)
        self.face.mouth.location.z = -10
        self.face.smile.location.z = -10
        place_cheeks(self.face, .42, .08, -.24)
        self.kernel = empty("kr", self.root)
        for d in ((0, 0, 0), (.09, 0, .03), (-.08, 0, .05), (.02, -.05, .10), (0, .05, -.07)):
            ball("kk", .10, self.kernel, pop, d, seg=18)

    def extra(self, clip, t):
        s = S2(TAU * t)
        arms_wave(self.wings, dict(idle=.05 * s, eat=.6 * bump01(t, .5, .9), happy=1.5 * bump01(t, .1, .8), sleepy=0, poke=.9 * bump01(t, 0, .6))[clip])
        self.up.location.z = .62 + dict(eat=.07 * bump01(t, .05, .5)).get(clip, 0) - (.06 if clip == "sleepy" else 0)
        self.up.rotation_euler = (0, 0, dict(idle=.12 * s, poke=.5 * wob(t, 0, 2.5, 3)).get(clip, 0))
        u = (t - .54) / .42
        on = clip == "eat" and 0 < u < 1
        show(self.kernel, on)
        if on:
            self.kernel.location = (.28 + .62 * u, -.45, 1.55 + 3.6 * u * (1 - u))
            self.kernel.rotation_euler = (0, 9 * u, 0)
            k = min(1, u * 6) * (1 - ramp(u, .8, 1))
            self.kernel.scale = (k, k, k)


class Aana(Creature):
    """Elephant calf with heart-shaped ears."""
    mouth, foot = (0, -.75, .95), .80
    yaw = .18

    def build(self):
        rose, dk = clay("rose", "#F59AB0"), clay("dk", "#E5738F")
        cream = clay("cream", "#FFF1E0")
        B = self.body
        ball("bd", .56, B, rose, (0, .08, .58), (1.02, 1, .98))
        ball("bl", .42, B, cream, (0, -.16, .52), (.92, .78, .98))
        for s in (-1, 1):
            ball("lg", .235, B, rose, (s * .34, -.10, .22), (1, 1.05, 1), seg=30)
            for k in (-1, 0, 1):
                ball("nail", .05, B, cream, (s * .34 + k * .10, -.325 + abs(k) * .03, .09), (1, .6, .9), seg=12)
        self.head = H = empty("hd", B, (0, -.10, 1.18))
        ball("hd", .56, H, rose, (0, 0, .12), (1.06, .96, .94), seg=48)
        hh = heart_soft(56)
        self.ears = []
        for s in (-1, 1):
            e = empty("ear", H, (s * .48, .10, .16))
            solid("e", [(x * .42, y * .42) for x, y in hh], .07, e, rose, .06, (s * .30, 0, 0), (0, s * .30, 0))
            solid("i", [(x * .30, y * .30) for x, y in hh], .03, e, dk, .03, (s * .30, -.075, 0), (0, s * .30, 0))
            self.ears.append(e)
        for i, x in enumerate((-.07, 0, .07)):
            tube("hr", [(x, -.05, .62), (x * 1.5, -.06, .72), (x * 2.4, -.05, .80 - abs(x))], [.02, .017, .008], H, dk)
        self.c = bpy.data.curves.new("trk", "CURVE")
        self.trunk = tube("tr", [(0, 0, 0)] * 6, [.155, .145, .13, .115, .10, .095], H, rose)
        self.face = Face(H, rose, r=.165, gap=.285, z=.20, y=-.475, mouth_z=-.36, mouth_y=.02, mouth_w=.09)
        self.face.toe = .30
        place_cheeks(self.face, .46, .12, -.18)
        self.love = clay("love", "#FF5574", emit=.2)
        self.heart = empty("hh", self.root)
        for s in (-1, 1):
            ball("lb", .16, self.heart, self.love, (s * .058, 0, 0), (.60, .5, 1.0), (0, s * .70, 0), seg=28)

    def _trunk(self, curl, sway):
        x = z = 0.0
        y = -.42
        pts = []
        a = -.55
        for i in range(6):
            pts.append((sway * i * .05, y, z - .02))
            a2 = a + curl * i * .55
            y -= .17 * math.cos(a2)
            z += .17 * math.sin(a2) if curl > 0 else .17 * math.sin(a2)
        for p, q in zip(self.trunk.data.splines[0].points, pts):
            p.co = (*q, 1)

    def extra(self, clip, t):
        s = S2(TAU * t)
        curl = dict(idle=.20 + .08 * s, eat=.95 * bump01(t, .05, 1.0) + .1, happy=.85, sleepy=-.18, poke=.5 + .4 * wob(t, 0, 3, 4))[clip]
        self._trunk(curl, dict(idle=.4 * s, happy=1.2 * S2(TAU * 2 * t)).get(clip, 0))
        f = dict(idle=.10 * s, eat=.45 * S2(TAU * 3 * t) * bump01(t, .5, 1), happy=.6 * S2(TAU * 3 * t), sleepy=.35, poke=.7 * wob(t, 0, 4, 4))[clip]
        for e, k in zip(self.ears, (-1, 1)):
            e.rotation_euler = (0, 0, k * f)
        self.head.rotation_euler = (.10 if clip == "sleepy" else 0, .05 * s, 0)
        u = (t - .55) / .42
        on = clip == "eat" and 0 < u < 1
        show(self.heart, on)
        if on:
            k = (.4 + .9 * ramp(u, 0, .4)) * (1 - ramp(u, .75, 1))
            self.heart.scale = (k, k, k)
            self.heart.location = (.55, -.9, 1.35 + .85 * u)


class Nidhi(Creature):
    """Golden squirrel that buries a coin."""
    mouth, foot = (0, -.6, 1.05), .78
    yaw = -.20

    def build(self):
        fur, dk = clay("fur", "#F2B632"), clay("dk", "#C98412")
        cream = clay("cream", "#FFF0CC", rough=.5)
        gold = clay("gold", "#FFC928", rough=.24, metal=.18, coat=.8, sss=0, bump=0)
        B = self.body
        ball("bd", .48, B, fur, (0, .02, .56), (.98, .92, 1.08))
        ball("bl", .36, B, cream, (0, -.16, .54), (.9, .78, 1.05))
        self.head = H = empty("h", B, (0, -.04, 1.16))
        ball("hd", .47, H, fur, (0, 0, .10), (1.10, .95, .90), seg=48)
        for s in (-1, 1):
            ball("ear", .15, H, fur, (s * .30, .02, .50), (.75, .5, 1.45), (0, s * .20, 0), seg=26)
            ball("ein", .09, H, cream, (s * .30, -.05, .49), (.7, .4, 1.4), (0, s * .20, 0), seg=20)
            tube("tuft", [(s * .33, .02, .66), (s * .36, .02, .77), (s * .37, .02, .86)], [.045, .03, .008], H, dk)
            ball("ft", .18, B, fur, (s * .28, -.22, .10), (1, 1.5, .55), seg=28)
        ball("muz", .17, H, cream, (0, -.40, -.04), (1.25, .6, .82), seg=24)
        ball("ns", .042, H, dk, (0, -.505, .03), (1.25, .7, .9), seg=14)
        self.tail = T = empty("t", B, (.10, .38, .22))
        tube("tl", [(0, 0, 0), (.34, .16, .10), (.66, .12, .50), (.72, .06, 1.00), (.50, .04, 1.42), (.74, .02, 1.62), (.92, 0, 1.46)],
             [.12, .22, .31, .35, .31, .22, .08], T, fur)
        tube("ts", [(.50, -.10, .40), (.60, -.20, .72), (.56, -.24, 1.05), (.52, -.18, 1.36)], [.06, .12, .12, .05], T, cream)
        self.arms = []
        for s in (-1, 1):
            e = empty("a", B, (s * .38, -.24, .74))
            ball("a", .115, e, fur, (-s * .06, -.14, -.08), (.85, 1.5, .85), (0, 0, s * .45), seg=22)
            self.arms.append(e)
        self.coin = C = empty("c", self.root)
        h = [(0, .045), (.17, .045), (.19, .065), (.235, .06), (.245, 0)]
        lathe("co", h + [(a, -b) for a, b in reversed(h[:-1])], C, gold, rot=(math.pi / 2, 0, 0))
        text("rs", "₹", .30, .02, C, dk, (0, -.055, 0))
        self.soil = empty("s", self.root, (0, -.62, 0))
        ball("mound", .30, self.soil, clay("soil", "#B9693F", rough=.9, coat=0, bump=.2), (0, 0, 0), (1.3, .8, .55), seg=32)
        self.face = Face(H, fur, r=.155, gap=.245, z=.17, y=-.375, mouth_z=-.27, mouth_y=-.10, mouth_w=.08)
        self.face.toe = .24
        place_cheeks(self.face, .39, .08, -.18)

    def extra(self, clip, t):
        s = S2(TAU * t)
        self.tail.rotation_euler = (0, dict(idle=.05 * s, eat=.12 * S2(TAU * 3 * t) * bump01(t, .5, 1), happy=.2 * S2(TAU * 2 * t), sleepy=-.10 + .02 * s, poke=.35 * wob(t, 0, 3, 4))[clip], 0)
        arms_wave(self.arms, dict(idle=.03 * s, eat=.5 * S2(TAU * 5 * t) * bump01(t, .55, .95), happy=.6 * bump01(t, .1, .8), sleepy=0, poke=.4 * bump01(t, 0, .7))[clip])
        held = Vector((0, -.60, .72))
        z = 0
        if clip == "eat":
            z = ramp(t, .55, .78) * (1 - ramp(t, .92, .99))
            if t > .90:
                z = 1
        c = held + Vector((0, 0, self.root.location.z * 0 - .72 * z))
        self.coin.location = c if clip != "sleepy" else Vector((.0, -.60, .52))
        self.coin.rotation_euler = (0, 0, .15 * s)
        show(self.coin, not (clip == "eat" and t > .78 and t < .92))
        if clip == "eat" and t >= .92:
            self.coin.location = held
            k = ramp(t, .92, 1)
            self.coin.scale = (k, k, k)
        else:
            self.coin.scale = (1, 1, 1)
        m = bump01(t, .52, .99) if clip == "eat" else 0
        show(self.soil, m > .02)
        self.soil.scale = (max(.02, m),) * 3


class Egg(Creature):
    """Mystery egg. Shakes until it is given a category."""
    mouth, foot = (0, -.4, 1.0), .62

    def build(self):
        shell = clay("sh", "#F7F1FF", coat=.7, rough=.25)
        B = self.body
        ball("egg", .72, B, shell, (0, 0, .88), (1, 1, 1.22), shape=lambda x, y, z: (x * (1 - .17 * z), y * (1 - .17 * z), z), seg=56)
        rnd = random.Random(8)
        sp = [clay("s1", "#C9B6F2"), clay("s2", "#A7DDE8"), clay("s3", "#FFCFDD")]
        pts = []
        tries = 0
        while len(pts) < 20 and tries < 4000:
            tries += 1
            a, z = rnd.random() * TAU, rnd.uniform(-.85, .88)
            q = math.sqrt(1 - z * z)
            p = Vector((q * math.cos(a), q * S2(a), z))
            if p.y < -.55 and -.42 < z < .45 and abs(p.x) < .62:
                continue
            if all((p - o).length > .42 for o in pts):
                pts.append(p)
        for i, p in enumerate(pts):
            k = 1 - .17 * p.z
            n = Vector((p.x, p.y, p.z / 1.22)).normalized()
            o = ball("d", rnd.uniform(.06, .14), B, sp[i % 3], (p.x * k * .72, p.y * k * .72, .88 + p.z * .8784), (1, 1, .16), seg=20)
            o.rotation_euler = n.to_track_quat("Z", "Y").to_euler()
        self.q = text("q", "?", .72, .06, B, clay("q", "#8E6FD8"), (0, -.735, .92), (-.02, 0, 0))
        self.face = Face(empty("hid", None, (0, 0, -50)), shell)

    def extra(self, clip, t):
        a = dict(idle=.16 * S2(TAU * 5 * t) * bump01(t, .45, .95), eat=.2 * S2(TAU * 5 * t) * bump01(t, .4, 1),
                 happy=.18 * S2(TAU * 2 * t), sleepy=.03 * S2(TAU * t), poke=.45 * wob(t, .02, 4, 3.5))[clip]
        self.body.rotation_euler = (0, a, 0)


class Spare(Creature):
    """Plain white clay; the app tints it for custom categories."""
    kind = "blob"
    mouth, foot = (0, -.55, .8), .70
    yaw = .14

    def build(self):
        w = clay("w", "#F4F4F4", coat=.4)
        B = self.body
        if self.kind == "blob":
            ball("b", .72, B, w, (0, 0, .78), (1, .92, 1.02), seg=52, shape=lambda x, y, z: (x * (1 - .14 * z), y * (1 - .14 * z), z))
            for s in (-1, 1):
                ball("e", .17, B, w, (s * .40, .02, 1.42), seg=24)
            z, y = .88, -.625
        elif self.kind == "star":
            out = []
            for i in range(80):
                a = TAU * i / 80
                r = .74 + .20 * math.cos(5 * a)
                out.append((r * S2(a), r * math.cos(a)))
            solid("s", out, .30, B, w, .16, (0, 0, .98))
            z, y = .98, -.325
        elif self.kind == "cube":
            o = ball("c", .68, B, w, (0, 0, .78), seg=56, shape=lambda x, y, z: tuple(math.copysign(abs(c) ** .5, c) * .86 for c in (x, y, z)))
            z, y = .86, -.60
        else:
            ball("d", .72, B, w, (0, 0, .80), (1, .92, 1), seg=56,
                 shape=lambda x, y, z: (x * (1 - .55 * max(z, 0) ** 1.3), y * (1 - .55 * max(z, 0) ** 1.3), z * (1.45 if z > 0 else 1)))
            z, y = .74, -.635
        feet(self, w, .32, -.12, .10, .17)
        self.arms = []
        for s in (-1, 1):
            e = empty("a", B, (s * .66, -.12, .72))
            ball("a", .13, e, w, (s * .02, -.05, -.08), (.8, .85, 1.35), seg=20)
            self.arms.append(e)
        self.face = Face(B, w, r=.18, gap=.26, z=z, y=y, mouth_z=-.25, mouth_y=-.05, cheek="#E9A9A9")
        self.face.toe = .0 if self.kind in ("star", "cube") else .24
        place_cheeks(self.face, .45, .0 if self.kind in ("star", "cube") else .14, -.18, 0 if self.kind in ("star", "cube") else .5)

    def extra(self, clip, t):
        arms_wave(self.arms, dict(idle=.08 * S2(TAU * t), eat=.7 * bump01(t, .5, 1), happy=1.4 * bump01(t, .1, .8), sleepy=0, poke=.8 * bump01(t, 0, .7))[clip])


def spare(k):
    return type("Spare" + k, (Spare,), {"kind": k})


CAST2 = {"chaya": Chaya, "thenga": Thenga, "chakram": Chakram, "autto": Autto, "kavar": Kavar, "minnu": Minnu,
         "loopy": Loopy, "thulasi": Thulasi, "popo": Popo, "aana": Aana, "nidhi": Nidhi, "mystery": Egg,
         "blob": spare("blob"), "star": spare("star"), "cube": spare("cube"), "drop": spare("drop")}
