#!/usr/bin/env python3
"""Synthesize the sounds and the western music loop into assets/sfx/*.wav (numpy only)."""
import os
import wave

import numpy as np

SR = 22050
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sfx")
rng = np.random.default_rng(11)


def save(name, x, vol=0.8):
    x = np.asarray(x, dtype=np.float64)
    x = np.clip(x / (np.max(np.abs(x)) or 1.0) * vol, -1, 1)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())


def tl(d):
    return np.arange(int(SR * d)) / SR


def env(n, attack=0.002, decay=0.1):
    t = np.arange(n) / SR
    return np.clip(t / attack, 0, 1) * np.exp(-t / decay)


def noise(d):
    return rng.uniform(-1, 1, int(SR * d))


def lowpass(x, k):
    return np.convolve(x, np.ones(k) / k, mode="same")


def sweep(f0, f1, d, square=False):
    f = np.geomspace(f0, f1, int(SR * d))
    ph = 2 * np.pi * np.cumsum(f) / SR
    return np.sign(np.sin(ph)) * 0.6 if square else np.sin(ph)


def note(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def pluck(freq, d, bright=0.5, decay=0.996):
    """Karplus-Strong string, computed a period at a time."""
    n = int(SR * d)
    p = max(2, int(SR / freq))
    out = np.zeros(n + p)
    out[:p] = lowpass(rng.uniform(-1, 1, p), 1 + int((1 - bright) * 4))
    for i in range(p, n + p, p):
        prev = out[i - p:i]
        nxt = 0.5 * (prev + np.roll(prev, -1)) * decay
        out[i:i + p] = nxt[: len(out[i:i + p])]
    return out[:n]


os.makedirs(OUT, exist_ok=True)
n = noise(0.35)
save("shot", lowpass(n, 2) * env(len(n), 0.001, 0.05) + 0.7 * sweep(220, 60, 0.35) * env(len(n), 0.001, 0.06), 0.8)
n = noise(0.3)
save("eshot", lowpass(n, 5) * env(len(n), 0.001, 0.06) + 0.5 * sweep(160, 50, 0.3) * env(len(n), 0.001, 0.07), 0.6)
x = sweep(900, 400, 0.08) * env(int(SR * 0.08), 0.001, 0.03)
save("hit", x, 0.5)
x = sweep(320, 90, 0.35, True) * env(int(SR * 0.35), 0.003, 0.15)
save("down", x + 0.3 * lowpass(noise(0.35), 6) * env(int(SR * 0.35), 0.001, 0.05), 0.55)
n = noise(1.2)
save("boom", lowpass(n, 10) * env(len(n), 0.002, 0.35) + 0.8 * sweep(90, 30, 1.2) * env(len(n), 0.002, 0.3), 0.95)
x = np.concatenate([np.sin(2 * np.pi * note(m) * tl(0.07)) * env(int(SR * 0.07), 0.002, 0.05) for m in (88, 93)])
save("pick", x, 0.5)
x = np.concatenate([pluck(note(m), 0.12, 0.9) for m in (67, 71, 74, 79)])
save("power", np.concatenate([x, pluck(note(83), 0.5, 0.9)]), 0.7)
x = sweep(500, 150, 0.4, True) * (1 + 0.4 * np.sin(2 * np.pi * 25 * tl(0.4)))
save("hurt", x * env(len(x), 0.003, 0.2), 0.6)
# the boss jingle: a descending minor line on a twangy string
x = np.concatenate([pluck(note(m), d, 0.8, 0.997) for m, d in ((64, 0.22), (63, 0.22), (60, 0.22), (59, 0.7))])
save("boss", x, 0.8)
x = np.concatenate([pluck(note(m), d, 0.9, 0.997) for m, d in ((67, 0.13), (72, 0.13), (76, 0.13), (79, 0.13), (84, 0.6))])
save("clear", x, 0.8)
x = np.concatenate([pluck(note(m), d, 0.7, 0.997) for m, d in ((64, 0.3), (60, 0.3), (57, 0.3), (52, 1.0))])
save("over", x, 0.8)
x = np.concatenate([pluck(note(m), 0.1, 0.9) for m in (64, 67, 71)])
save("start", x, 0.7)
n = noise(0.15)
save("thud", lowpass(n, 8) * env(len(n), 0.001, 0.04) + sweep(140, 70, 0.15) * env(len(n), 0.001, 0.05), 0.6)
n = noise(0.25)
save("throw", (n - lowpass(n, 6)) * np.sin(np.linspace(0, np.pi, len(n))) ** 2, 0.35)

# ---------------------------------------------------------------- music: an original frontier tune
BPM = 132
B = 60 / BPM
BARS = 16
total = int(SR * B * 4 * BARS)
mix = np.zeros(total)


def put(x, start, gain):
    i = int(start * SR)
    j = min(total, i + len(x))
    mix[i:j] += gain * x[: j - i]


# A minor, galloping: bass on the beat, strum on the "gallop" (1 . a 2 . a ...)
CHORDS = ["Am", "Am", "G", "Am", "F", "G", "E", "E", "Am", "Am", "Dm", "Am", "F", "G", "E", "Am"]
TONES = {"Am": [45, 57, 60, 64], "G": [43, 55, 59, 62], "F": [41, 53, 57, 60], "E": [40, 52, 56, 59], "Dm": [38, 50, 53, 57]}
for bar, ch in enumerate(CHORDS):
    t0 = bar * 4 * B
    tones = TONES[ch]
    for beat in range(4):
        tb = t0 + beat * B
        put(pluck(note(tones[0] if beat % 2 == 0 else tones[0] + 7), B * 0.9, 0.4, 0.995), tb, 0.55)
        for k, m in enumerate(tones[1:]):
            put(pluck(note(m), B * 0.5, 0.7, 0.99), tb + B * 0.5 + k * 0.012, 0.18)
            put(pluck(note(m), B * 0.4, 0.7, 0.99), tb + B * 0.75 + k * 0.012, 0.13)
        # hoof-beat percussion: a woody click on the gallop
        c = lowpass(noise(0.05), 3) * env(int(SR * 0.05), 0.001, 0.01)
        put(c, tb, 0.25)
        put(c, tb + B * 0.5, 0.15)
        put(c, tb + B * 0.75, 0.18)

# a whistled melody over the second half
MELODY = [(69, 2), (72, 1), (76, 1), (74, 2), (72, 1), (71, 1), (69, 3), (None, 1),
          (65, 2), (69, 1), (72, 1), (71, 2), (67, 2), (68, 3), (None, 1),
          (69, 2), (72, 1), (76, 1), (77, 2), (76, 1), (74, 1), (72, 2), (74, 2),
          (72, 1), (71, 1), (69, 2), (71, 2), (68, 2), (69, 4), (None, 2)]
pos = 8 * 4 * B
for m, beats in MELODY:
    d = beats * B * 0.5
    if m and pos < total / SR:
        t = tl(d)
        vib = 1 + 0.006 * np.sin(2 * np.pi * 6 * t) * np.clip(t / 0.15, 0, 1)
        ph = 2 * np.pi * np.cumsum(note(m + 12) * vib) / SR
        breath = rng.normal(0, 0.06, len(t))
        x = (np.sin(ph) + lowpass(breath, 3)) * np.clip(t / 0.04, 0, 1) * np.clip((d - t) / 0.06, 0, 1)
        put(x, pos, 0.16)
    pos += d
# a twangy lead answer in the first half
LEAD = [(64, 1), (67, 1), (69, 2), (67, 1), (64, 1), (62, 2), (64, 4),
        (60, 1), (62, 1), (64, 2), (59, 1), (56, 1), (59, 2), (57, 4)]
pos = 0.0
for m, beats in LEAD * 2:
    if pos < 8 * 4 * B:
        put(pluck(note(m + 12), beats * B, 0.95, 0.997), pos, 0.3)
    pos += beats * B
dl = int(SR * B * 0.75)
mix = mix + 0.2 * np.roll(mix, dl)
save("music", mix, 0.75)
print("written to", os.path.normpath(OUT))
