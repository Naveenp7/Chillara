"""Interim launcher icon from a Chillu frame. The final icon is phase 9.
python tools/make_icon.py renders"""
import os
import sys
from PIL import Image, ImageDraw

src = Image.open(os.path.join(sys.argv[1], "chillu", "idle_00.png")).convert("RGBA")
src = src.crop(src.getbbox())
res = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "android", "app", "src", "main", "res")


def fit(box):
    k = min(box / src.width, box / src.height)
    return src.resize((round(src.width * k), round(src.height * k)), Image.LANCZOS)


for name, k in dict(mdpi=1, hdpi=1.5, xhdpi=2, xxhdpi=3, xxxhdpi=4).items():
    d = os.path.join(res, "mipmap-" + name)
    n = round(108 * k)
    fg, c = Image.new("RGBA", (n, n)), fit(n * .60)
    fg.alpha_composite(c, ((n - c.width) // 2, (n - c.height) // 2))
    fg.save(os.path.join(d, "ic_launcher_foreground.png"))
    n = round(48 * k)
    big = Image.new("RGBA", (n * 4, n * 4))
    ImageDraw.Draw(big).ellipse((0, 0, n * 4 - 1, n * 4 - 1), fill="#FFE9BF")
    old, c = big.resize((n, n), Image.LANCZOS), fit(n * .82)
    old.alpha_composite(c, ((n - c.width) // 2, (n - c.height) // 2))
    old.save(os.path.join(d, "ic_launcher.png"))
