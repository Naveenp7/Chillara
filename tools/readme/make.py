"""Draws the README pictures: python tools/readme/make.py <screenshots folder> [names]

Needs the raw renders (see tools/blender) and Chrome. Screens are demo data.
"""
import os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SHOTS = Path(sys.argv[1]).resolve()
OUT = ROOT / "docs/readme"
CHROME = os.environ.get("CHROME", r"C:\Program Files\Google\Chrome\Application\chrome.exe")
R = (ROOT / "renders").as_uri()
F = (ROOT / "assets/fonts").as_uri()

CSS = f"""
@font-face{{font-family:Baloo;src:url('{F}/BalooChettan2.ttf');font-weight:400 800}}
@font-face{{font-family:Manrope;src:url('{F}/Manrope.ttf');font-weight:200 800}}
*{{box-sizing:border-box;margin:0;padding:0}}
body{{background:transparent;overflow:hidden;font-family:Manrope;color:#1F2A37}}
.c{{position:relative;overflow:hidden;border-radius:56px;width:100vw;height:100vh}}
.a{{position:absolute}}
h1,h2,b.n{{font-family:Baloo;font-weight:800;letter-spacing:-.02em;line-height:.95}}
p{{font-weight:600;color:#3D4A5A;line-height:1.4}}
.ph{{position:absolute;background:#1F2A37;padding:9px;border-radius:52px;
  box-shadow:0 2px 0 2px #3a4757 inset,0 50px 70px -22px rgba(20,60,80,.45),0 14px 26px -8px rgba(20,60,80,.28)}}
.ph img{{display:block;width:100%;border-radius:43px}}
.sh{{position:absolute;border-radius:50%;filter:blur(9px)}}
"""

def phone(name, x, y, w, rot=0, z=2):
    return f'<div class="ph" style="left:{x}px;top:{y}px;width:{w}px;transform:rotate({rot}deg);z-index:{z}"><img src="{(SHOTS / name).as_uri()}.png"></div>'

def art(name, x, y, w, clip="loop", n=0, z=3, rot=0, flip=False, shade=None):
    """A render. With a shade it stands: feet at 90% of w, soft contact shadow under them."""
    s = ""
    if shade:
        im = Image.open(ROOT / f"renders/{name}/{clip}_{n:02d}.png")
        l, _, r, foot = im.getchannel("A").point(lambda v: 255 * (v > 40)).getbbox()
        k = w / im.width
        s = f'<div class="sh" style="left:{x+l*k+(r-l)*k*.08}px;top:{y+w*.855}px;width:{(r-l)*k*.84}px;height:{w*.085}px;background:{shade};z-index:{z}"></div>'
        y += w * .9 - foot * k
    t = f"rotate({rot}deg)" + (" scaleX(-1)" if flip else "")
    return s + f'<img class="a" src="{R}/{name}/{clip}_{n:02d}.png" style="left:{x}px;top:{y}px;width:{w}px;transform:{t};z-index:{z}">'

def boat(x, y, w, letter, tint, z=3):
    """The hull, then the white sail tinted the way the app does it."""
    sail = f"{R}/sail/loop_00.png"
    box = f"left:{x}px;top:{y}px;width:{w}px;height:{w}px;z-index:{z}"
    return (art("sailer", x, y, w, z=z)
            + f'<div class="a" style="{box};background:{tint};background-image:url({sail});background-size:100%;background-blend-mode:multiply;-webkit-mask:url({sail}) 0 0/100%"></div>'
            + f'<b class="n a" style="left:{x}px;top:{y+w*.40}px;width:{w}px;text-align:center;font-size:{w*.17}px;z-index:{z}">{letter}</b>')

def beach():
    d = "M0 60 C230 6 420 40 640 22 S1010 0 1240 40 S1480 70 1600 40 V400 H0Z"
    return (f'<svg class="a" style="left:0;top:708px;z-index:2" width="1600" height="200"><defs><linearGradient id="b" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#FBE3A9"/><stop offset="1" stop-color="#F0C67C"/></linearGradient></defs>'
            f'<path d="{d}" fill="#fff" fill-opacity=".65" transform="translate(0,-12)"/><path d="{d}" fill="url(#b)"/></svg>')

def sea(top, h, c1="#54CDBE", c2="#14A8A0", z=1):
    d = "M0 26 C200 0 330 46 560 24 S930 2 1130 26 S1450 44 1600 16 V900 H0Z"
    return (f'<svg class="a" style="left:0;top:{top}px;z-index:{z}" width="1600" height="{h}" viewBox="0 0 1600 {h}">'
            f'<defs><linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{c1}"/><stop offset="1" stop-color="{c2}"/></linearGradient></defs>'
            f'<path d="{d}" fill="url(#s)"/><path d="M0 26 C200 0 330 46 560 24 S930 2 1130 26 S1450 44 1600 16" fill="none" stroke="#fff" stroke-opacity=".6" stroke-width="5"/></svg>')

def words(x, y, w, head, body, size=104, ink="#1F2A37", soft="#3D4A5A"):
    return (f'<div class="a" style="left:{x}px;top:{y}px;width:{w}px;z-index:5"><h2 style="font-size:{size}px;color:{ink}">{head}</h2>'
            f'<p style="font-size:31px;margin-top:22px;color:{soft}">{body}</p></div>')

def card(bg, inner):
    return f'<div class="c" style="background:{bg}">{inner}</div>'

G = {}

G["banner"] = (1600, 860, card(
    "radial-gradient(circle at 8% -10%,#FFF3CF 0,#FFF3CF00 46%),linear-gradient(180deg,#CFE9FF 0,#EAF6FF 45%,#FFF8EC 80%)",
    art("cloud1", 560, 50, 260, z=1) + art("cloud2", 1370, 70, 240, z=1) + art("cloud1", -70, 330, 200, z=1)
    + sea(610, 260)
    + '<div class="a" style="left:92px;top:118px;z-index:5"><h1 style="font-size:216px">Chillara</h1>'
      '<p style="font-size:43px;font-weight:700;color:#1F2A37;margin-top:4px">Every rupee feeds somebody.</p>'
      '<p style="font-size:29px;margin-top:14px;width:640px">The money tracker that is a small living world.</p></div>'
    + phone("world", 1010, 62, 400, 4, 2)
    + beach() + boat(60, 470, 230, "A", "#FFD27A", 1)
    + art("biri", 215, 575, 230, "happy", 6, 4, shade="#8a5a2a77")
    + art("chaya", 440, 600, 220, "idle", 0, 5, shade="#8a5a2a77")
    + art("theepori", 615, 520, 300, "idle", 0, 6, shade="#8a5a2a77")
    + art("chillu", 855, 572, 260, "idle", 0, 7, shade="#8a5a2a77")
    + art("minnu", 830, 350, 170, "idle", 4, 6)
    + art("autto", 1315, 570, 265, "idle", 0, 5, shade="#8a5a2a77")
    + art("coin", 960, 150, 84, n=3, z=6) + art("coin", 905, 262, 60, n=9, z=6) + art("coin", 1440, 330, 74, n=6, z=6)))

G["throw"] = (1600, 900, card(
    "linear-gradient(120deg,#FFC83F,#FFB012)",
    words(96, 130, 700, "Type it.<br>Throw it.<br>Done.", "Flick the coins at a creature and the expense is saved. No forms, no save button, and one tap to undo.", 150, soft="#1F2A37")
    + phone("add", 900, 90, 400, -5, 2)
    + art("biri", 1240, 380, 330, "eat", 8, 4, shade="#8a540066")
    + art("coin", 820, 560, 96, n=2, z=5, rot=-14) + art("coin", 850, 340, 72, n=7, z=5) + art("coin", 1330, 240, 100, n=4, z=5, rot=20) + art("coin", 1450, 130, 66, n=10, z=5)))

G["days"] = (1600, 900, card(
    "linear-gradient(180deg,#F6EFD9 0,#A9E6DA 38%,#3FBFB3 100%)",
    phone("week", 90, 70, 380, -4, 2) + phone("month", 420, 150, 380, 4, 3)
    + words(890, 150, 640, "Every day is an island.", "Pinch to see the week. Pinch again and the whole month floats by. Tap any island to land on that day.", 116)
    + art("isle_palm", 880, 590, 260, z=2) + art("isle_flower", 1130, 650, 220, z=3) + art("isle_hut", 1330, 560, 240, z=2)))

G["where"] = (1600, 900, card(
    "linear-gradient(135deg,#EAF6FF,#D5ECE2)",
    words(96, 130, 620, "See where it all went.", "Kerala rises in relief where you spend. Your salary falls as a river, and each stream is drawn to scale.", 116)
    + phone("map", 770, 60, 385, -3, 2) + phone("flow", 1150, 130, 385, 4, 3)
    + art("nidhi", 110, 610, 230, "happy", 5, 4, shade="#5a8a7766") + art("kavar", 320, 630, 210, "idle", 0, 5, shade="#5a8a7766") + art("aana", 510, 610, 235, "happy", 3, 4, shade="#5a8a7766")))

G["friends"] = (1600, 900, card(
    "linear-gradient(180deg,#CDE8FF 0,#FBEBD3 47%,#54CDBE 47.2%,#17A79D 100%)",
    phone("boats", 1110, 80, 395, 4, 3)
    + words(96, 76, 860, "Friends who owe you sail back.", "Split a bill and a boat leaves with their share. When they pay, it comes home.", 112)
    + boat(70, 500, 330, "R", "#FFB3A6") + boat(410, 560, 310, "V", "#B5E39B") + boat(740, 500, 280, "A", "#FFD27A")))

G["know"] = (1600, 900, card(
    "linear-gradient(135deg,#FFE3CF,#FFF3E2 60%,#EADFFF)",
    phone("focus", 80, 70, 385, -4, 2) + phone("diary", 440, 150, 385, 3, 3)
    + words(890, 130, 650, "They keep a diary<br>about you.", "Hold a creature to see its month. Every finished week it writes one line, from your real payments only.", 78)
    + art("theepori", 900, 580, 290, "idle", 0, 4, shade="#b0785266") + art("diary", 1200, 610, 240, z=3, rot=6)))

G["buy"] = (1600, 900, card(
    "linear-gradient(135deg,#E4F3FF,#FFF8EC)",
    words(96, 130, 640, "Can I<br>buy this?", "Type a price and watch the days ahead shrink. The garage shows how much of your scooter is really yours.", 140)
    + phone("buy", 770, 60, 385, -4, 2) + phone("garage", 1150, 130, 385, 4, 3)
    + art("tag", 130, 640, 210, z=4, rot=-8) + art("chillu", 360, 610, 260, "idle", 0, 4, shade="#7f96a866")))

CAST = [("biri", "Biri", "Food"), ("chaya", "Chaya", "Tea &amp; snacks"), ("thenga", "Thenga", "Groceries"), ("autto", "Autto", "Travel"),
        ("theepori", "Theepori", "Fuel"), ("chakram", "Chakram", "Vehicle"), ("kavar", "Kavar", "Shopping"), ("minnu", "Minnu", "Bills"),
        ("loopy", "Loopy", "Subscriptions"), ("thulasi", "Thulasi", "Health"), ("popo", "Popo", "Fun"), ("aana", "Aana", "Family"),
        ("nidhi", "Nidhi", "Savings"), ("mystery", "Mystery", "Not sure yet")]
def shelf(row, y):
    s = f'<div class="a" style="left:60px;right:60px;top:{y+190}px;height:26px;border-radius:9px;background:linear-gradient(#D99A5B,#B8743A);box-shadow:0 20px 26px -8px #8a5a2a55;z-index:2"></div>'
    for i, (k, n, c) in enumerate(row):
        x = 78 + i * 209
        s += art(k, x - 32, y - 28, 254, "happy" if i % 2 and k != "chakram" else "idle", 0 if k == "chakram" else 4, 4, shade="#6b3d1488")
        s += f'<div class="a" style="left:{x-10}px;top:{y+232}px;width:210px;text-align:center;z-index:5"><b class="n" style="font-size:38px">{n}</b><p style="font-size:23px;margin-top:2px">{c}</p></div>'
    return s
G["cast"] = (1600, 860, card("linear-gradient(180deg,#EAF6FF,#FFF8EC)",
    '<h2 class="a" style="left:92px;top:56px;font-size:96px">Meet the residents</h2>' + shelf(CAST[:7], 178) + shelf(CAST[7:], 500)))

def step(x, inner, head, body):
    return (f'<div class="a" style="left:{x}px;top:70px;width:420px;height:270px;z-index:3">{inner}</div>'
            f'<div class="a" style="left:{x}px;top:352px;width:420px;text-align:center;z-index:4"><h2 style="font-size:50px">{head}</h2><p style="font-size:25px;margin-top:8px">{body}</p></div>')
ARROW = '<svg class="a" style="left:{}px;top:178px;z-index:2" width="110" height="50"><path d="M6 32 Q52 -2 96 24" fill="none" stroke="#1F2A37" stroke-width="6" stroke-linecap="round" stroke-dasharray="1 15"/><path d="M84 8 L100 26 L78 34" fill="none" stroke="#1F2A37" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></svg>'
SMS = ('<div class="a" style="left:30px;top:48px;width:360px;background:#fff;border-radius:30px 30px 30px 8px;padding:26px 28px;box-shadow:0 22px 34px -12px #1f2a3744">'
       '<p style="font-size:20px">Bank message</p><p style="font-size:25px;color:#1F2A37;line-height:1.35;margin-top:6px"><b style="font-family:Baloo;font-size:34px">₹180.00</b> paid by UPI<br>to Sree Krishna Bakery</p></div>')
G["upi"] = (1600, 540, card("linear-gradient(120deg,#E9E1FF,#EAF6FF 50%,#DDF5EE)",
    step(70, SMS, "You pay as usual", "UPI app or bank SMS")
    + ARROW.format(500)
    + step(590, art("mystery", 60, -10, 300, "poke", 4, 4, shade="#6b5a9a66"), "An egg arrives", "Read on the phone, never sent")
    + ARROW.format(1020)
    + step(1110, art("chaya", 60, -10, 300, "eat", 8, 4, shade="#4a7f7566") + art("coin", 20, 10, 76, n=3, z=5), "Hand it over", "It remembers the shop")))

G["download"] = (760, 190, '<div style="position:absolute;left:20px;top:14px;width:720px;height:150px;border-radius:75px;background:linear-gradient(#FFC93F,#FFB81C);box-shadow:0 12px 0 #DE980B,0 5px 0 #FFE08A inset"></div>'
    + '<div class="a" style="left:42px;top:30px;width:118px;height:118px;border-radius:50%;background:#EAF6FF"></div>' + art("chillu", 16, -4, 170, "idle", 0, 3)
    + '<div class="a" style="left:214px;top:34px;z-index:4"><b class="n" style="font-size:56px;display:block">Download the app</b><p style="font-size:25px;color:#1F2A37;margin-top:8px">Android 11 or newer · 78 MB</p></div>')

def make(name):
    w, h, body = G[name]
    with tempfile.TemporaryDirectory() as d:
        page, png = Path(d, "p.html"), Path(d, "p.png")
        page.write_text(f'<!doctype html><meta charset="utf-8"><style>{CSS}</style>{body}', encoding="utf8")
        subprocess.run([CHROME, "--headless=new", f"--user-data-dir={d}/u", "--allow-file-access-from-files", "--hide-scrollbars",
                        "--default-background-color=00000000", f"--window-size={w},{h}", "--virtual-time-budget=4000",
                        f"--screenshot={png}", page.as_uri()], capture_output=True, timeout=60)
        Image.open(png).crop((0, 0, w, h)).save(OUT / f"{name}.webp", quality=88, method=6)
    print(name, (OUT / f"{name}.webp").stat().st_size // 1024, "KB")

def clip(name, a, b, width=330, fps=16):
    """Part of a screen recording, in a phone frame, as a looping picture. Reads <name>.mp4 beside the screenshots."""
    import cv2
    from PIL import ImageDraw
    v, frames, due = cv2.VideoCapture(str(SHOTS / f"{name}.mp4")), [], a
    h, m = width * 20 // 9, 7
    big = Image.new("L", ((width + 2 * m) * 4, (h + 2 * m) * 4))
    body = big.copy()
    ImageDraw.Draw(big).rounded_rectangle((m * 4, m * 4, (width + m) * 4, (h + m) * 4), 150, 255)
    ImageDraw.Draw(body).rounded_rectangle((0, 0, big.width - 1, big.height - 1), 176, 255)
    hole, body = (i.resize((width + 2 * m, h + 2 * m), Image.LANCZOS) for i in (big, body))
    last = None
    while due < b:
        ok, f = v.read()
        t = v.get(cv2.CAP_PROP_POS_MSEC) / 1000
        while due < b and last is not None and (not ok or t > due):
            im = Image.new("RGBA", hole.size, "#1F2A37")
            shot = Image.new("RGBA", hole.size)
            shot.paste(Image.fromarray(cv2.cvtColor(cv2.resize(last, (width, h), interpolation=cv2.INTER_AREA), cv2.COLOR_BGR2RGB)), (m, m))
            im.paste(shot, (0, 0), hole)
            im.putalpha(body)
            frames.append(im)
            due += 1 / fps
        if not ok and last is None:
            raise SystemExit(f"no video: {name}")
        last = f if ok else last
    out = OUT / f"{name}.webp"
    frames[0].save(out, save_all=True, append_images=frames[1:], duration=round(1000 / fps), loop=0, quality=62, method=4)
    print(name, len(frames), "frames", out.stat().st_size // 1024, "KB")

CLIPS = {"clip-throw": (1.6, 9.4), "clip-days": (0.9, 9.6)}
if "clips" in sys.argv:
    for n, (a, b) in CLIPS.items():
        clip(n, a, b)
    sys.exit()

with ThreadPoolExecutor(3) as pool:
    list(pool.map(make, sys.argv[2:] or G))
