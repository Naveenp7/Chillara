"""Four short sounds, made from nothing but maths. python tools/make_sounds.py"""
import os
import subprocess
import wave
import numpy as np

RATE = 44100
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "android", "app", "src", "main", "res", "raw")
rng = np.random.default_rng(7)


def t(sec):
    return np.arange(int(RATE * sec)) / RATE


def partials(x, base, parts):
    return sum(a * np.sin(2 * np.pi * base * k * x) * np.exp(-x * d) for k, a, d in parts)


def wood():
    # A toy block set down: a dull knock and two quick woody tones.
    x = t(.16)
    knock = np.convolve(rng.normal(size=x.size), np.ones(24) / 24, "same") * np.exp(-x * 190) * .9
    return knock + partials(x, 410, [(1, .8, 48), (2.57, .32, 80), (4.3, .10, 130)])


def bubble():
    # Pitch climbs quickly, as when a bubble comes up.
    x = t(.17)
    f = 330 + 560 * (x / x[-1]) ** 1.6
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.minimum(x / .012, 1) * np.exp(-x * 17)


def coin():
    # Two small coins touching, slightly apart.
    x = t(.55)
    ring = lambda s, f: np.where(x >= s, partials(np.maximum(x - s, 0), f, [(1, .6, 11), (1.51, .34, 15), (2.43, .22, 24), (3.61, .10, 40)]), 0)
    return ring(0, 2090) * .8 + ring(.055, 2637)


def pop():
    x = t(.09)
    f = 900 * np.exp(-x * 26) + 190
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.minimum(x / .002, 1) * np.exp(-x * 42)


for name, loud in (("wood", .55), ("bubble", .42), ("coin", .34), ("pop", .5)):
    s = globals()[name]()
    n = int(RATE * .012)
    s[-n:] *= np.linspace(1, 0, n)
    s = s / np.abs(s).max() * loud
    tmp = os.path.join(out, name + ".wav")
    with wave.open(tmp, "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((s * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis", "-q:a", "4", "-map_metadata", "-1", os.path.join(out, name + ".ogg")], check=True)
    os.remove(tmp)
    print(name, f"{s.size / RATE:.2f}s peak {np.abs(s).max():.2f} rms {np.sqrt((s ** 2).mean()):.3f}", os.path.getsize(os.path.join(out, name + ".ogg")), "bytes")
