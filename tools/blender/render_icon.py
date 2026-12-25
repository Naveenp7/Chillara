"""Launcher icon: Chillu peeking over the edge of a big coin.
blender -b -P render_icon.py -- OUT.png"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *
from creatures import Chillu

ORTHO = 3.95
reset(864, ORTHO, (0, 0, .30), 4)
c = Chillu()
c.pose("idle", 0)
c.root.rotation_euler = (0, 0, .10)
c.root.location = (0, 0, -.86)
c.face.set(look=(0, -.25), wide=1.06)
c.tuft.rotation_euler = (0, .16, 0)

# The big coin in front, tipped back a little so its rim catches the light.
gold = clay("big", "#F7A70C", rough=.28, metal=.18, coat=.7, sss=0, bump=.02)
deep = clay("bigd", "#E8900A", rough=.34, metal=.15, coat=.5, sss=0, bump=.02)
R = 2.15
b = empty("b", None, (0, -.95, -.30 - R))
b.rotation_euler = (-.16, 0, 0)
q = math.pi / 2
h = [(0, .10), (1.70, .10), (1.76, .12), (1.82, .20), (1.92, .23), (2.06, .21), (R, .12)]
lathe("rim", h + [(r, -z) for r, z in reversed(h)], b, gold, rot=(q, 0, 0))
lathe("plate", [(0, .115), (1.60, .115), (1.70, .10), (1.74, .06)], b, deep, rot=(q, 0, 0))
for i in range(90):
    a = TAU * i / 90
    ball("mill", .045, b, deep, (R * math.cos(a), 0, R * math.sin(a)), (.5, 2.4, .8), (0, -a, 0), seg=10)
# Two small hands holding on.
hand = clay("hand", "#FFC928", rough=.24, metal=.18, coat=.8, sss=.05, bump=0)
for s in (-1, 1):
    ball("hand", .17, None, hand, (s * .66, -1.10, -.43), (1.15, 1.2, .82), seg=28)
render(os.path.abspath(sys.argv[sys.argv.index("--") + 1]))
