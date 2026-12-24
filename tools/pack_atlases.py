"""Pack rendered frames into trimmed WebP sheets plus one JSON index.
python tools/pack_atlases.py RENDER_DIR"""
import glob
import json
import math
import os
import sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image

src = sys.argv[1]
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "atlases")
os.makedirs(out, exist_ok=True)


def pack(job):
    name, clip = job
    frames = [Image.open(f).convert("RGBA") for f in sorted(glob.glob(os.path.join(src, name, clip + "_*.png")))]
    W, H = frames[0].size
    # Ignore near-invisible pixels when trimming.
    boxes = [f.getchannel("A").point(lambda a: 255 if a > 4 else 0).getbbox() for f in frames]
    boxes = [b for b in boxes if b]
    x0, y0 = max(0, min(b[0] for b in boxes) - 2), max(0, min(b[1] for b in boxes) - 2)
    x1, y1 = min(W, max(b[2] for b in boxes) + 2), min(H, max(b[3] for b in boxes) + 2)
    w, h, n = x1 - x0, y1 - y0, len(frames)
    cols = max(1, min(n, round(math.sqrt(n * h / w))))
    sheet = Image.new("RGBA", (cols * w, math.ceil(n / cols) * h))
    for i, f in enumerate(frames):
        sheet.paste(f.crop((x0, y0, x1, y1)), ((i % cols) * w, (i // cols) * h))
    info = dict(n=n, cols=cols, cell=[w, h], rect=[round(v, 5) for v in (x0 / W, y0 / H, w / W, h / H)])
    rest = os.path.join(src, name, "idle_00.png")
    if clip != "turn" and os.path.exists(rest):
        # How far the body has moved from its first pose, so a hat can follow.
        def middle(im):
            a = im.getchannel("A").resize((54, 54)).load()
            m = [(a[x, y], x, y) for x in range(54) for y in range(54)]
            t = sum(v for v, _, _ in m) or 1
            return sum(v * x for v, x, _ in m) / t / 54, sum(v * y for v, _, y in m) / t / 54
        ox, oy = middle(Image.open(rest).convert("RGBA"))
        info["sway"] = [[round(p - ox, 4), round(q - oy, 4)] for p, q in map(middle, frames)]
    path = os.path.join(out, f"{name}_{clip}.webp")
    sheet.save(path, quality=90, method=5, alpha_quality=95)
    return name, clip, W / H, info, \
        os.path.getsize(path), sheet.size


jobs = []
for d in sorted(os.listdir(src)):
    # A character without its meta file is still being rendered.
    if glob.glob(os.path.join(src, d, "idle_*.png")) and not glob.glob(os.path.join(src, d, "meta_*.json")):
        print("skipping unfinished", d)
        continue
    if os.path.isdir(os.path.join(src, d)):
        jobs += [(d, c) for c in sorted({os.path.basename(f).rsplit("_", 1)[0] for f in glob.glob(os.path.join(src, d, "*.png"))})]
index, total, mem = {}, 0, 0


def face(name):
    """One small still per character, for lists, pickers and widgets."""
    f = os.path.join(src, name, "idle_00.png")
    if not os.path.exists(f):
        return None
    im = Image.open(f).convert("RGBA")
    b = im.getchannel("A").point(lambda a: 255 if a > 4 else 0).getbbox()
    side = max(b[2] - b[0], b[3] - b[1])
    cx, bottom = (b[0] + b[2]) // 2, b[3]
    box = Image.new("RGBA", (side, side))
    box.paste(im.crop((cx - side // 2, bottom - side, cx - side // 2 + side, bottom)), (0, 0))
    box = box.resize((176, 176), Image.LANCZOS)
    box.save(os.path.join(out, f"{name}_face.webp"), quality=92, method=6, alpha_quality=95)
    return dict(n=1, cols=1, cell=[176, 176], rect=[0, 0, 1, 1])
with ThreadPoolExecutor(6) as ex:
    for name, clip, aspect, info, size, dim in ex.map(pack, jobs):
        s = index.setdefault(name, {"aspect": round(aspect, 5), "clips": {}})
        for m in glob.glob(os.path.join(src, name, "meta_*.json")):
            meta = json.load(open(m))
            s.update({k: meta[k] for k in ("mouth", "ground", "foot")})
            if clip in meta["clips"]:
                info["height"] = meta["clips"][clip]["height"]
        s["clips"][clip] = info
        total += size
        mem += dim[0] * dim[1] * 4
        print(f"{name}_{clip}: {dim[0]}x{dim[1]} {size // 1024} KB")
for name in index:
    if (c := face(name)):
        index[name]["clips"]["face"] = c
json.dump(index, open(os.path.join(out, "atlases.json"), "w"), separators=(",", ":"))
print(f"total {total / 1e6:.1f} MB on disk, {mem / 1e6:.0f} MB if everything were decoded")
