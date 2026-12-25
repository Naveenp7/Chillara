"""Still pictures for the widgets: Chillu in three moods at four times of day,
and the picker previews. Uses only the app's own art and fonts."""
import json, pathlib
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / 'android/app/src/main/res/drawable-nodpi'
ATLAS = ROOT / 'assets/atlases'
INFO = json.loads((ATLAS / 'atlases.json').read_text())
W, H = 640, 720

SKY = {'dawn': ('#CFE6FF', '#FFF1D9'), 'day': ('#BFE3FF', '#FFF8EC'), 'dusk': ('#FFD3B0', '#FFF0DC'), 'night': ('#B9B2E8', '#F3E6F6')}
SEA = {'dawn': '#7FCBD2', 'day': '#5FC7C2', 'dusk': '#7DB9BE', 'night': '#7E9BC9'}


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def gradient(size, a, b):
    a, b = rgb(a), rgb(b)
    im = Image.new('RGB', (1, size[1]))
    for y in range(size[1]):
        t = y / (size[1] - 1)
        im.putpixel((0, y), tuple(round(p + (q - p) * t) for p, q in zip(a, b)))
    return im.resize(size).convert('RGBA')


def sprite(name, clip, frame, width):
    s = INFO[name]
    c = s['clips'][clip]
    sheet = Image.open(ATLAS / f'{name}_{clip}.webp').convert('RGBA')
    cw, ch = c['cell']
    x, y = frame % c['cols'] * cw, frame // c['cols'] * ch
    part = sheet.crop((x, y, x + cw, y + ch))
    h = width / s.get('aspect', 1)
    l, t, w, hh = c['rect']
    full = Image.new('RGBA', (round(width), round(h)))
    full.alpha_composite(part.resize((max(1, round(w * width)), max(1, round(hh * h))), Image.LANCZOS), (round(l * width), round(t * h)))
    return full, s.get('ground', 1) * h


def stand(im, name, clip, frame, x, ground, width, shadow=None):
    s, g = sprite(name, clip, frame, width)
    if shadow:
        soft = Image.new('RGBA', im.size)
        ImageDraw.Draw(soft).ellipse((x - width * .25, ground - width * .13, x + width * .25, ground - width * .05), fill=shadow)
        im.alpha_composite(soft.filter(ImageFilter.GaussianBlur(width * .02)))
    top = Image.new('RGBA', im.size)
    top.paste(s, (round(x - width / 2), round(ground - g)))
    im.alpha_composite(top)


def scene(part, mood):
    im = gradient((W, H), *SKY[part])
    d = ImageDraw.Draw(im)
    if part == 'night':
        for i in range(26):
            x, y = (i * 173 + 41) % W, (i * 97 + 23) % 300
            r = 1.5 + i % 3
            d.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, 210))
    stand(im, 'cloud1', 'loop', 0, 96, 330, 210)
    stand(im, 'cloud2', 'loop', 0, 580, 372, 190)
    sea = Image.new('RGBA', im.size)
    ImageDraw.Draw(sea).rectangle((0, 545, W, H), fill=rgb(SEA[part]) + (255,))
    im.alpha_composite(sea)
    # A round green hill, lit from the top left.
    big = Image.new('RGBA', (W * 2, H * 2))
    b = ImageDraw.Draw(big)
    b.ellipse((40, 1070, W * 2 - 40, 1700), fill=(196, 104, 68, 255))
    b.ellipse((40, 1040, W * 2 - 40, 1600), fill=(142, 205, 106, 255))
    b.ellipse((130, 1062, W * 2 - 230, 1420), fill=(166, 221, 126, 255))
    big = big.filter(ImageFilter.GaussianBlur(3)).resize((W, H), Image.LANCZOS)
    im.alpha_composite(big)
    n = INFO['chillu']['clips'][mood]['n']
    frame = {'happy': round(n * .30), 'idle': 0, 'sleepy': n // 2}[mood]
    stand(im, 'chillu', mood, frame, W / 2, 690, 450, (74, 92, 30, 120))
    if part == 'night':
        im = Image.blend(im.convert('RGB'), Image.new('RGB', im.size, (92, 84, 168)), .13).convert('RGBA')
    return im


def font(name, size):
    f = ImageFont.truetype(str(ROOT / f'assets/fonts/{name}.ttf'), size)
    f.set_variation_by_axes([700])
    return f


def words(im, big, small, x, y, size, anchor):
    d = ImageDraw.Draw(im)
    d.text((x, y), small, font=font('Manrope', round(size * .5)), fill='#4F5B69', anchor=anchor[0] + 's')
    d.text((x, y + size), big, font=font('BalooChettan2', size), fill='#1F2A37', anchor=anchor[0] + 's')


def rounded(im, r):
    m = Image.new('L', im.size)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, im.width - 1, im.height - 1), r, fill=255)
    im = im.convert('RGBA')
    im.putalpha(m)
    return im


def save(im, name, alpha=False):
    (im if alpha else im.convert('RGB')).save(OUT / f'{name}.webp', quality=88, method=6)


OUT.mkdir(parents=True, exist_ok=True)
for part in SKY:
    for mood in ('happy', 'idle', 'sleepy'):
        save(scene(part, mood), f'scene_{part}_{mood}')

p = scene('day', 'happy')
words(p, '₹640', 'Safe today', W / 2, 130, 128, 'm')
save(rounded(p, 96), 'widget_chillu', True)

p = gradient((1040, 260), '#FFF7E6', '#DFF3FF')
for i, (s, n) in enumerate([('biri', 'Food'), ('chaya', 'Tea & snacks'), ('autto', 'Travel'), ('thenga', 'Groceries')]):
    face = Image.open(ATLAS / f'{s}_face.webp').convert('RGBA')
    face = face.resize((180, round(180 * face.height / face.width)), Image.LANCZOS)
    p.alpha_composite(face, (260 * i + 40, 14))
    ImageDraw.Draw(p).text((260 * i + 130, 236), n, font=font('Manrope', 30), fill='#1F2A37', anchor='ms')
save(rounded(p, 96), 'widget_feed', True)

p = Image.open(ROOT / 'build/widgets/map.png').convert('RGBA')
words(p, 'Thrissur', '₹8,240', 72, 190, 104, 'l')
save(rounded(p, 96), 'widget_map', True)

p = Image.open(ROOT / 'build/widgets/garage.png').convert('RGBA')
words(p, '39% yours', '19 months left', 280, 450, 76, 'm')
save(rounded(p, 84), 'widget_garage', True)
print(sum(f.stat().st_size for f in OUT.glob('*.webp')) // 1024, 'KB')
