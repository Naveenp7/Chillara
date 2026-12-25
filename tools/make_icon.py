"""Every launcher icon layer from one render.
python tools/make_icon.py renders/icon.png [PREVIEW.png]"""
import os
import sys
from PIL import Image, ImageDraw

src = Image.open(sys.argv[1]).convert("RGBA")
res = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "android", "app", "src", "main", "res")
STOPS = (207, 232, 255), (255, 243, 220), (255, 222, 160)


def sky(n):
    g = Image.new("RGBA", (1, n))
    for y in range(n):
        t = y / (n - 1) * 2
        TOP, BOTTOM = STOPS[:2] if t < 1 else STOPS[1:]
        t %= 1
        g.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(TOP, BOTTOM)) + (255,))
    return g.resize((n, n))


def mono(n):
    """One flat shape per part, with gaps where they meet, so it reads in any tint."""
    k = 4 * n / 864
    a = Image.new("L", (4 * n, 4 * n))
    d = ImageDraw.Draw(a)

    def dot(x, y, rx, ry=None, fill=255):
        ry = ry or rx
        d.ellipse([(x - rx) * k, (y - ry) * k, (x + rx) * k, (y + ry) * k], fill=fill)

    leaves = src.split()[3]
    # Chillu, his leaf, then the big coin with a gap around it.
    leaf = Image.new("L", src.size)
    p, q = src.load(), leaf.load()
    for y in range(864):
        for x in range(864):
            r, g, b, al = p[x, y]
            if al > 128 and g > r * 1.12:
                q[x, y] = 255
    a.paste(leaf.resize(a.size, Image.LANCZOS))
    cx, cy, r = FACE
    dot(cx, cy, r)
    for ex in EYES:
        dot(ex[0], ex[1], ex[2], ex[3], 0)
        dot(ex[0] - ex[2] * .28, ex[1] - ex[3] * .42, ex[2] * .36)
    x0, y0, w = MOUTH
    d.arc([(x0 - w) * k, (y0 - w) * k, (x0 + w) * k, (y0 + w) * k], 25, 155, fill=0, width=round(13 * k))
    bx, by, br = COIN
    dot(bx, by, br + 16, fill=0)
    dot(bx, by, br)
    d.arc([(bx - br * .80) * k, (by - br * .80) * k, (bx + br * .80) * k, (by + br * .80) * k], 180, 360, fill=0, width=round(16 * k))
    a = a.resize((n, n), Image.LANCZOS)
    out = Image.new("RGBA", (n, n), (255, 255, 255, 0))
    out.putalpha(a)
    return out


# Where things sit in the 864 px render, from the scene units in render_icon.py.
U = 864 / 3.95


def at(x, z):
    return 432 + x * U, 432 - (z - .30) * U


FACE = (*at(0, .19), .93 * U)
EYES = [(*at(s * .30 + .03, .32), .20 * U, .245 * U) for s in (-1, 1)]
MOUTH = (*at(.03, .02), .13 * U)
COIN = (*at(0, -.30 - 2.13), 2.13 * U)


def rounded(im, n, circle):
    m = Image.new("L", (n * 4, n * 4))
    d = ImageDraw.Draw(m)
    d.ellipse((0, 0, n * 4 - 1, n * 4 - 1), fill=255) if circle else d.rounded_rectangle((0, 0, n * 4 - 1, n * 4 - 1), n * .9, fill=255)
    out = Image.new("RGBA", (n, n))
    out.paste(im, (0, 0), m.resize((n, n), Image.LANCZOS))
    return out


def seen(n):
    """What a launcher shows: the middle 72 of 108 dp."""
    full = sky(864)
    full.alpha_composite(src)
    return full.crop((144, 144, 720, 720)).resize((n, n), Image.LANCZOS)


for name, k in dict(mdpi=1, hdpi=1.5, xhdpi=2, xxhdpi=3, xxxhdpi=4).items():
    d = os.path.join(res, "mipmap-" + name)
    n = round(108 * k)
    src.resize((n, n), Image.LANCZOS).save(os.path.join(d, "ic_launcher_foreground.png"))
    mono(n).save(os.path.join(d, "ic_launcher_monochrome.png"))
    rounded(seen(round(48 * k)), round(48 * k), True).save(os.path.join(d, "ic_launcher.png"))

if len(sys.argv) > 2:
    sheet = Image.new("RGB", (1180, 460), "#EDEFF2")
    x = 20
    for im in (rounded(seen(400), 400, True), rounded(seen(400), 400, False)):
        sheet.paste(im, (x, 30), im)
        x += 420
    y = 30
    for n in (48, 72, 96):
        im = rounded(seen(n), n, True)
        sheet.paste(im, (870, y), im)
        m = mono(864).crop((144, 144, 720, 720)).resize((n, n), Image.LANCZOS)
        t = rounded(Image.new("RGBA", (n, n), "#D7E3FF"), n, True)
        t.paste(Image.new("RGBA", (n, n), "#26437E"), (0, 0), m)
        sheet.paste(t, (1010, y), t)
        y += n + 30
    sheet.save(sys.argv[2])
