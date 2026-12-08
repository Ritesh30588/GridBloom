"""GridBloom v1.2 "Bloom Candy" background loop generator.

Original cheerful chiptune-style loop written for this project.
Pure Python stdlib, mono 44.1 kHz 16-bit WAV, seamless loop.
Run:  python tools/make_music_v12.py
"""

import math
import os
import random
import struct
import wave

SR = 44100
BPM = 120.0
BEAT = 60.0 / BPM
BARS = 16
DURATION = BARS * 4 * BEAT  # 32 seconds
TAU = math.pi * 2.0

random.seed(20251207)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "audio", "bloom_candy.wav")

NOTE = {
    "G3": 196.00, "A3": 220.00, "B3": 246.94,
    "C4": 261.63, "D4": 293.66, "E4": 329.63, "F4": 349.23,
    "G4": 392.00, "A4": 440.00, "B4": 493.88,
    "C5": 523.25, "D5": 587.33, "E5": 659.25, "F5": 698.46,
    "G5": 783.99, "A5": 880.00, "B5": 987.77, "C6": 1046.50,
}

buf = [0.0] * int(SR * DURATION)


def add_tone(start, dur, freq, amp, attack=0.012, release=0.10,
             harmonics=(1.0, 0.28, 0.10), vib=0.0, vib_rate=5.0):
    n0 = int(start * SR)
    n = max(1, int(dur * SR))
    total = len(buf)
    rel = min(release, dur * 0.7)
    for i in range(n):
        idx = n0 + i
        if idx < 0 or idx >= total:
            continue
        t = i / SR
        if t < attack:
            e = t / attack
        elif t > dur - rel:
            e = max(0.0, (dur - t) / rel)
        else:
            e = 1.0
        f = freq
        if vib:
            f *= 1.0 + vib * math.sin(TAU * vib_rate * t)
        ph = TAU * f * t
        s = 0.0
        for h, hg in enumerate(harmonics, start=1):
            s += hg * math.sin(ph * h)
        buf[idx] += amp * e * s


def add_kick(start, amp=0.40):
    n = int(0.20 * SR)
    n0 = int(start * SR)
    for i in range(n):
        idx = n0 + i
        if idx >= len(buf):
            break
        t = i / SR
        e = math.exp(-t * 22.0)
        f = 130.0 * math.exp(-t * 18.0) + 42.0
        buf[idx] += amp * e * math.sin(TAU * f * t)


def add_snare(start, amp=0.14):
    n = int(0.12 * SR)
    n0 = int(start * SR)
    for i in range(n):
        idx = n0 + i
        if idx >= len(buf):
            break
        t = i / SR
        e = math.exp(-t * 34.0)
        noise = random.uniform(-1.0, 1.0)
        body = math.sin(TAU * 190.0 * t) * 0.35
        buf[idx] += amp * e * (noise * 0.75 + body)


def add_hat(start, amp=0.05):
    n = int(0.045 * SR)
    n0 = int(start * SR)
    for i in range(n):
        idx = n0 + i
        if idx >= len(buf):
            break
        t = i / SR
        e = math.exp(-t * 90.0)
        buf[idx] += amp * e * random.uniform(-1.0, 1.0)


# Chord progression: C - Am - F - G, twice per 8-bar phrase.
CHORDS = [
    ("C4", ["C4", "E4", "G4", "C5"]),
    ("A3", ["A3", "C4", "E4", "A4"]),
    ("F4", ["F4", "A4", "C5", "F5"]),
    ("G4", ["G4", "B4", "D5", "G5"]),
]

MELODY = [
    # (bar, beat, dur_beats, note)
    (0, 0.0, 0.5, "E5"), (0, 0.5, 0.5, "G5"), (0, 1.0, 0.5, "A5"), (0, 1.5, 0.5, "G5"),
    (0, 2.0, 1.0, "E5"), (0, 3.0, 0.5, "D5"), (0, 3.5, 0.5, "E5"),
    (1, 0.0, 1.0, "C5"), (1, 1.0, 1.0, "E5"), (1, 2.0, 1.5, "G5"),
    (2, 0.0, 0.5, "A5"), (2, 0.5, 0.5, "G5"), (2, 1.0, 0.5, "E5"), (2, 1.5, 0.5, "D5"),
    (2, 2.0, 1.0, "C5"), (2, 3.0, 0.5, "D5"), (2, 3.5, 0.5, "E5"),
    (3, 0.0, 1.0, "D5"), (3, 1.0, 1.0, "G4"), (3, 2.0, 2.0, "C5"),
    (4, 0.0, 0.5, "E5"), (4, 0.5, 0.5, "G5"), (4, 1.0, 0.5, "A5"), (4, 1.5, 0.5, "G5"),
    (4, 2.0, 1.0, "E5"), (4, 3.0, 0.5, "D5"), (4, 3.5, 0.5, "E5"),
    (5, 0.0, 1.0, "C6"), (5, 1.0, 1.0, "B5"), (5, 2.0, 1.5, "G5"),
    (6, 0.0, 0.5, "A5"), (6, 0.5, 0.5, "G5"), (6, 1.0, 0.5, "E5"), (6, 1.5, 0.5, "D5"),
    (6, 2.0, 1.0, "C5"), (6, 3.0, 0.5, "E5"), (6, 3.5, 0.5, "G5"),
    (7, 0.0, 1.0, "A5"), (7, 1.0, 1.0, "G5"), (7, 2.0, 2.0, "C5"),
]

for phrase in range(2):
    bar_off = phrase * 8
    for bar in range(8):
        b = bar_off + bar
        chord_root, tones = CHORDS[bar % 4]
        t0 = b * 4 * BEAT

        # Bass: root + fifth, warm triangle-ish
        add_tone(t0, BEAT * 0.92, NOTE[chord_root] * 0.5, 0.20,
                 attack=0.008, release=0.10, harmonics=(1.0, 0.18, 0.05))
        add_tone(t0 + 2 * BEAT, BEAT * 0.92, NOTE[chord_root] * 0.5, 0.18,
                 attack=0.008, release=0.10, harmonics=(1.0, 0.18, 0.05))
        fifth = NOTE[tones[2]] * 0.5
        add_tone(t0 + 1.5 * BEAT, BEAT * 0.45, fifth, 0.09,
                 attack=0.008, release=0.08, harmonics=(1.0, 0.15))

        # Arpeggio: gentle 8th-note pluck
        pattern = [tones[0], tones[1], tones[2], tones[3], tones[2], tones[1], tones[3], tones[2]]
        for step, note in enumerate(pattern):
            add_tone(t0 + step * BEAT * 0.5, BEAT * 0.42, NOTE[note], 0.085,
                     attack=0.004, release=0.12, harmonics=(1.0, 0.22, 0.06))

        # Drums
        add_kick(t0)
        add_kick(t0 + 2 * BEAT)
        add_snare(t0 + BEAT)
        add_snare(t0 + 3 * BEAT)
        for step in range(8):
            if step % 2 == 1:
                add_hat(t0 + step * BEAT * 0.5)

# Lead melody (twice)
for phrase in range(2):
    for bar, beat, dur, note in MELODY:
        if phrase == 0 and bar >= 8:
            continue
        start = (bar + phrase * 8) * 4 * BEAT + beat * BEAT
        amp = 0.26 if phrase == 0 else 0.24
        add_tone(start, dur * BEAT * 0.94, NOTE[note], amp,
                 attack=0.015, release=0.14, harmonics=(1.0, 0.30, 0.12, 0.05),
                 vib=0.004, vib_rate=5.2)

# Master: gentle soft-clip and normalise.
peak = 0.0
for s in buf:
    peak = max(peak, abs(s))
scale = 0.88 / peak if peak > 0.0 else 1.0

# 8 ms fade at both ends keeps the loop click-free.
fade = int(0.008 * SR)
n_total = len(buf)
for i in range(fade):
    g = i / fade
    buf[i] *= g * scale
    buf[n_total - 1 - i] *= g * scale
for i in range(fade, n_total - fade):
    buf[i] *= scale

os.makedirs(os.path.dirname(OUT), exist_ok=True)
with wave.open(OUT, "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    frames = bytearray()
    for s in buf:
        v = int(max(-1.0, min(1.0, s)) * 32767.0)
        frames += struct.pack("<h", v)
    w.writeframes(bytes(frames))

print("WROTE", OUT, "seconds", round(DURATION, 2), "bytes", os.path.getsize(OUT))
