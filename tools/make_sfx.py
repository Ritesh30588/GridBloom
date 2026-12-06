"""GridBloom original sound effects generator.

Synthesises short, royalty-free WAV effects with pure Python stdlib.
Run:  python tools/make_sfx.py
"""

import math
import os
import random
import struct
import wave

SR = 44100
random.seed(12345)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "audio")


def new_buf(duration):
    return [0.0] * int(SR * duration)


def env_ad(t, dur, attack, release):
    if attack > 0.0 and t < attack:
        return t / attack
    rel = min(release, dur * 0.6)
    if rel > 0.0 and t > dur - rel:
        return max(0.0, (dur - t) / rel)
    return 1.0


def add_sine(buf, start, dur, f0, f1=None, amp=0.4, attack=0.004,
             release=0.02, harmonics=(1.0,), vib=0.0, vib_rate=0.0):
    n0 = int(start * SR)
    n = max(1, int(dur * SR))
    phase = 0.0
    for i in range(n):
        t = i / SR
        p = i / n
        f = f0 if f1 is None else f0 + (f1 - f0) * p
        if vib:
            f *= 1.0 + vib * math.sin(2.0 * math.pi * vib_rate * t)
        phase += 2.0 * math.pi * f / SR
        s = 0.0
        for h, ha in enumerate(harmonics, start=1):
            s += math.sin(phase * h) * ha
        idx = n0 + i
        if 0 <= idx < len(buf):
            buf[idx] += s * amp * env_ad(t, dur, attack, release)


def add_noise(buf, start, dur, amp, lowpass=0.3, decay=4.0, attack=0.002):
    n0 = int(start * SR)
    n = max(1, int(dur * SR))
    lp = 0.0
    comp = 1.0 / max(lowpass, 0.05)
    for i in range(n):
        t = i / SR
        w = random.uniform(-1.0, 1.0)
        lp += lowpass * (w - lp)
        s = lp * comp
        idx = n0 + i
        if 0 <= idx < len(buf):
            buf[idx] += s * amp * math.exp(-decay * t / dur) * env_ad(t, dur, attack, 0.01)


def normalize(buf, peak=0.8):
    hi = max((abs(x) for x in buf), default=0.0)
    if hi > 0.0:
        g = peak / hi
        for i in range(len(buf)):
            buf[i] *= g
    # tiny de-click fades
    fade = int(0.002 * SR)
    for i in range(min(fade, len(buf))):
        buf[i] *= i / fade
        buf[-1 - i] *= i / fade
    return buf


def save(name, buf, peak=0.8):
    normalize(buf, peak)
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        frames = bytearray()
        for x in buf:
            v = int(max(-1.0, min(1.0, x)) * 32767)
            frames += struct.pack("<h", v)
        w.writeframes(bytes(frames))
    print("wrote", path, len(buf) / SR, "s")


def sfx_pick():
    b = new_buf(0.10)
    add_sine(b, 0.0, 0.075, 640, 1020, 0.34, attack=0.003, release=0.035,
             harmonics=(1.0, 0.22, 0.08))
    add_noise(b, 0.0, 0.018, 0.10, lowpass=0.55, decay=9.0)
    save("pick", b, 0.55)


def sfx_place():
    b = new_buf(0.18)
    add_sine(b, 0.0, 0.13, 200, 115, 0.55, attack=0.002, release=0.055,
             harmonics=(1.0, 0.35, 0.14))
    add_sine(b, 0.006, 0.06, 860, 680, 0.14, attack=0.002, release=0.03,
             harmonics=(1.0, 0.2))
    add_noise(b, 0.0, 0.035, 0.20, lowpass=0.35, decay=9.0)
    save("place", b, 0.82)


def sfx_invalid():
    b = new_buf(0.22)
    add_sine(b, 0.0, 0.17, 250, 150, 0.40, attack=0.004, release=0.07,
             harmonics=(1.0, 0.45, 0.22))
    add_sine(b, 0.09, 0.12, 175, 118, 0.24, attack=0.004, release=0.05,
             harmonics=(1.0, 0.3))
    save("invalid", b, 0.62)


def sfx_clear():
    b = new_buf(0.62)
    notes = [(523.25, 0.00), (659.25, 0.07), (783.99, 0.14), (1046.50, 0.21)]
    for f, st in notes:
        add_sine(b, st, 0.28, f, None, 0.26, attack=0.003, release=0.14,
                 harmonics=(1.0, 0.32, 0.10))
    for i in range(6):
        add_sine(b, 0.20 + i * 0.035, 0.20, 1700 + i * 240, None, 0.045,
                 attack=0.002, release=0.10, harmonics=(1.0, 0.2))
    add_noise(b, 0.18, 0.22, 0.06, lowpass=0.95, decay=3.0)
    save("clear", b, 0.84)


def sfx_combo():
    b = new_buf(0.85)
    notes = [(523.25, 0.00), (659.25, 0.055), (783.99, 0.11),
             (1046.50, 0.165), (1318.51, 0.22), (1567.98, 0.275)]
    for f, st in notes:
        add_sine(b, st, 0.30, f, None, 0.22, attack=0.003, release=0.15,
                 harmonics=(1.0, 0.30, 0.12))
    for i in range(8):
        add_sine(b, 0.24 + i * 0.035, 0.22, 1900 + i * 260, None, 0.045,
                 attack=0.002, release=0.12, harmonics=(1.0,))
    add_noise(b, 0.2, 0.32, 0.05, lowpass=0.95, decay=2.5)
    save("combo", b, 0.88)


def sfx_bomb():
    b = new_buf(0.68)
    add_noise(b, 0.0, 0.55, 0.95, lowpass=0.12, decay=4.6, attack=0.001)
    add_sine(b, 0.0, 0.50, 95, 38, 0.62, attack=0.001, release=0.25,
             harmonics=(1.0, 0.5, 0.2))
    add_noise(b, 0.0, 0.16, 0.30, lowpass=0.65, decay=7.0)
    save("bomb", b, 0.90)


def sfx_shuffle():
    b = new_buf(0.42)
    for i, f in enumerate((280.0, 420.0, 610.0)):
        add_sine(b, i * 0.06, 0.16, f, f * 1.7, 0.12, attack=0.004,
                 release=0.07, harmonics=(1.0, 0.2))
    add_noise(b, 0.0, 0.32, 0.22, lowpass=0.28, decay=3.2)
    save("shuffle", b, 0.58)


def sfx_gameover():
    b = new_buf(1.00)
    notes = [(440.00, 0.00), (349.23, 0.17), (293.66, 0.34), (220.00, 0.51)]
    for f, st in notes:
        add_sine(b, st, 0.42, f, f * 0.995, 0.30, attack=0.006, release=0.22,
                 harmonics=(1.0, 0.38, 0.14), vib=0.002, vib_rate=5.0)
    save("gameover", b, 0.80)


def sfx_click():
    b = new_buf(0.07)
    add_sine(b, 0.0, 0.040, 1250, 1050, 0.24, attack=0.002, release=0.02,
             harmonics=(1.0, 0.15))
    add_noise(b, 0.0, 0.012, 0.08, lowpass=0.6, decay=10.0)
    save("click", b, 0.50)


def sfx_power():
    b = new_buf(0.50)
    add_sine(b, 0.0, 0.34, 390, 1180, 0.30, attack=0.004, release=0.12,
             harmonics=(1.0, 0.28))
    for i in range(5):
        add_sine(b, 0.05 + i * 0.05, 0.24, 1450 + i * 290, None, 0.075,
                 attack=0.002, release=0.12, harmonics=(1.0, 0.2))
    save("power", b, 0.80)


def music_xmas():
    """Original looping Christmas bell melody (composed for GridBloom)."""
    bpm = 120.0
    beat = 60.0 / bpm
    bars = 8
    dur = bars * 4.0 * beat
    b = new_buf(dur)

    # Warm pad: C - Am - F - G, repeated twice
    chords = [
        (261.63, 329.63, 392.00),  # C
        (220.00, 261.63, 329.63),  # Am
        (174.61, 220.00, 261.63),  # F
        (196.00, 246.94, 293.66),  # G
    ]
    for bar in range(bars):
        root, third, fifth = chords[bar % 4]
        st = bar * 4.0 * beat
        for f in (root * 0.5, third * 0.5, fifth * 0.5):
            add_sine(b, st, 4.0 * beat, f, None, 0.085,
                     attack=0.28, release=0.55,
                     harmonics=(1.0, 0.20, 0.09))

    # Original bell melody, one bar per chord
    melody = [
        # C
        [(659.25, 0.0, 0.9), (783.99, 1.0, 0.9), (1046.50, 2.0, 0.9), (783.99, 3.0, 0.9)],
        # Am
        [(880.00, 0.0, 0.9), (1046.50, 1.0, 0.9), (1318.51, 2.0, 0.9), (1046.50, 3.0, 1.4)],
        # F
        [(698.46, 0.0, 0.9), (880.00, 1.0, 0.9), (1046.50, 2.0, 0.9), (880.00, 3.0, 0.9)],
        # G
        [(783.99, 0.0, 0.9), (987.77, 1.0, 0.9), (1174.66, 2.0, 0.9), (987.77, 3.0, 1.4)],
        # C (higher variation)
        [(1046.50, 0.0, 0.8), (1318.51, 1.0, 0.8), (1567.98, 2.0, 1.2), (1318.51, 3.4, 0.6)],
        # Am
        [(880.00, 0.0, 0.8), (1046.50, 1.0, 0.8), (1318.51, 2.0, 1.2), (1046.50, 3.4, 0.6)],
        # F
        [(698.46, 0.0, 0.8), (880.00, 1.0, 0.8), (1046.50, 2.0, 1.0), (1396.91, 3.0, 1.0)],
        # G -> resolve to C
        [(1174.66, 0.0, 0.7), (987.77, 1.0, 0.7), (783.99, 2.0, 0.7), (659.25, 3.0, 0.9)],
    ]
    for bar in range(bars):
        st = bar * 4.0 * beat
        for f, beat_off, length in melody[bar]:
            add_sine(b, st + beat_off * beat, length * beat, f, None, 0.20,
                     attack=0.004, release=length * beat * 0.8,
                     harmonics=(1.0, 0.40, 0.18, 0.07))

    # Sleigh-bell shimmer on every beat
    for i in range(bars * 4):
        st = i * beat
        add_noise(b, st, 0.07, 0.030, lowpass=0.92, decay=7.0, attack=0.001)
        add_sine(b, st, 0.10, 3100.0, None, 0.020,
                 attack=0.001, release=0.09, harmonics=(1.0, 0.25))

    save("xmas_theme", b, 0.55)


def sfx_jingle():
    b = new_buf(1.10)
    notes = [(783.99, 0.00), (1046.50, 0.14), (1318.51, 0.28), (1567.98, 0.42)]
    for f, st in notes:
        add_sine(b, st, 0.42, f, None, 0.24, attack=0.003, release=0.30,
                 harmonics=(1.0, 0.35, 0.15))
    for i in range(6):
        add_sine(b, 0.42 + i * 0.04, 0.18, 2400 + i * 220, None, 0.04,
                 attack=0.002, release=0.12, harmonics=(1.0,))
    save("jingle", b, 0.72)


def main():
    os.makedirs(OUT, exist_ok=True)
    sfx_pick()
    sfx_place()
    sfx_invalid()
    sfx_clear()
    sfx_combo()
    sfx_bomb()
    sfx_shuffle()
    sfx_gameover()
    sfx_click()
    sfx_power()
    sfx_jingle()
    music_xmas()


if __name__ == "__main__":
    main()
