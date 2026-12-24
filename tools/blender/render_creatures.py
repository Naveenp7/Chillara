"""blender -b -P render_creatures.py -- OUT [--only chillu] [--clips eat,idle] [--frames 0,6] [--res 384]"""
import argparse
import json
import math
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from common import *
from creatures import CAST, CLIPS
from creatures2 import CAST2

CAST = {**CAST, **CAST2}

p = argparse.ArgumentParser()
p.add_argument("out")
p.add_argument("--only", default=",".join(CAST))
p.add_argument("--clips", default=",".join(CLIPS) + ",turn")
p.add_argument("--frames")
p.add_argument("--res", type=int, default=432)
a = p.parse_args(sys.argv[sys.argv.index("--") + 1:])
a.out = os.path.abspath(a.out)

for name in a.only.split(","):
    cls = CAST[name]
    reset(a.res, cls.ortho)
    c = cls()
    folder = os.path.join(a.out, name)
    os.makedirs(folder, exist_ok=True)
    meta = {"clips": {}, "foot": cls.foot / cls.ortho}
    e = math.radians(11)
    # Project scene points into 0..1 frame space for the app.
    def uv(pt):
        x, y, z = pt
        z -= FRAME_Z
        return [.5 + x / cls.ortho, .5 - (z * math.cos(e) + y * math.sin(e)) / cls.ortho]
    meta["mouth"] = uv(cls.mouth)
    meta["ground"] = uv((0, 0, 0))[1]
    for clip in a.clips.split(","):
        n = 24 if clip == "turn" else CLIPS[clip]
        want = [int(x) for x in a.frames.split(",")] if a.frames else range(n)
        heights = []
        # Turntables are shown large, so they get more pixels.
        r = bpy.context.scene.render
        r.resolution_x = r.resolution_y = a.res * 2 if clip == "turn" else a.res
        t0 = time.time()
        for i in range(n):
            if clip == "turn":
                c.spin(c.yaw + TAU * i / n)
            else:
                c.pose(clip, i / n)
            heights.append(round(c.height, 3))
            target = os.path.join(folder, f"{clip}_{i:02d}.png")
            # RESUME=1 continues an interrupted run and keeps finished frames.
            if i in want and not (os.environ.get("RESUME") and os.path.exists(target)):
                render(target)
        meta["clips"][clip] = {"n": n, "height": heights}
        print(f"@@ {name} {clip} {time.time() - t0:.1f}s", flush=True)
    if not a.frames:
        json.dump(meta, open(os.path.join(folder, f"meta_{a.clips.replace(',', '-')}.json"), "w"))
