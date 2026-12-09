"""GridBloom sound effects & music generator.

Synthesises short, royalty-free WAV effects with pure Python stdlib.
The Christmas theme is an original bells-only arrangement of the
public-domain melody "Jingle Bells" (1857).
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


def add_bell(buf, start, dur, freq, amp=0.22, decay=3.6):
    """Music-box / sleigh-bell tone with a few soft echoes."""
    partials = ((1.0, 1.0), (2.0, 0.42), (2.76, 0.18), (4.07, 0.07))

    def voice(offset, gain, length):
        n0 = int((start + offset) * SR)
        n = max(1, int(length * SR))
        for i in range(n):
            t = i / SR
            env = min(1.0, t / 0.0035) * math.exp(-decay * t / max(length, 0.02))
            s = 0.0
            for ratio, pa in partials:
                s += math.sin(2.0 * math.pi * freq * ratio * t) * pa
            idx = n0 + i
            if 0 <= idx < len(buf):
                buf[idx] += s * amp * gain * env

    voice(0.0, 1.0, dur)
    voice(0.11, 0.20, dur * 0.65)
    voice(0.23, 0.09, dur * 0.45)


def music_xmas():
    """Jingle Bells (public-domain melody, 1857) arranged for bells only."""
    bpm = 150.0
    beat = 60.0 / bpm
    total_beats = 64
    b = new_buf(total_beats * beat)

    C4 = 261.63
    D4 = 293.66
    E4 = 329.63
    F4 = 349.23
    G4 = 392.00
    C5 = 523.25
    D5 = 587.33
    E5 = 659.25

    events = []

    def add_phrase(start, notes):
        for beat_off, freq, length in notes:
            events.append((start + beat_off, freq, length))

    def line_a(start):
        # "Jingle bells, jingle bells, jingle all the way"
        add_phrase(start, [(0, E4, 0.8), (1, E4, 0.8), (2, E4, 1.5)])
        add_phrase(start + 4, [(0, E4, 0.8), (1, E4, 0.8), (2, E4, 1.5)])
        add_phrase(start + 8, [(0, E4, 0.8), (1, G4, 0.8), (2, C5, 0.8),
                               (3, D5, 0.8), (4, E5, 2.0)])

    def line_b(start):
        # "Oh what fun it is to ride in a one-horse open sleigh, hey!"
        add_phrase(start, [(0, F4, 0.8), (1, F4, 0.8), (2, F4, 0.8), (3, F4, 0.8)])
        add_phrase(start + 4, [(0, F4, 0.8), (1, E4, 0.8), (2, E4, 0.8), (3, E4, 1.2)])
        add_phrase(start + 8, [(0, E4, 0.8), (1, D4, 0.8), (2, D4, 0.8), (3, E4, 0.8)])
        add_phrase(start + 12, [(0, D4, 1.0), (1, G4, 1.8)])

    def line_b_end(start):
        add_phrase(start, [(0, F4, 0.8), (1, F4, 0.8), (2, F4, 0.8), (3, F4, 0.8)])
        add_phrase(start + 4, [(0, F4, 0.8), (1, E4, 0.8), (2, E4, 0.8), (3, E4, 1.2)])
        add_phrase(start + 8, [(0, G4, 0.8), (1, G4, 0.8), (2, F4, 0.8), (3, D4, 0.8)])
        add_phrase(start + 12, [(0, C4, 2.8)])

    line_a(0.0)      # Jingle bells...
    line_b(16.0)     # Oh what fun...
    line_a(32.0)     # Jingle bells...
    line_b_end(48.0) # Jingle all the way -> C

    for start_beat, freq, length in events:
        ring = max(0.26, length * beat * 1.30)
        add_bell(b, start_beat * beat, ring, freq, amp=0.20, decay=3.8)

    # Safety fade so the loop point never clicks.
    fade = int(0.05 * SR)
    for i in range(min(fade, len(b))):
        b[-1 - i] *= i / fade

    save("xmas_theme", b, 0.72)


def sfx_jingle():
    # "Jingle bells, jingle bells" on bells only.
    b = new_buf(1.05)
    for i in range(3):
        add_bell(b, 0.00 + i * 0.13, 0.42, 659.25, 0.20, decay=4.0)
    for i in range(3):
        add_bell(b, 0.50 + i * 0.13, 0.42, 659.25, 0.20, decay=4.0)
    save("jingle", b, 0.72)


def sfx_clear_small():
    b = new_buf(0.40)
    notes = [(783.99, 0.00), (987.77, 0.055), (1174.66, 0.11)]
    for f, st in notes:
        add_sine(b, st, 0.20, f, None, 0.22, attack=0.002, release=0.11,
                 harmonics=(1.0, 0.30, 0.10))
    add_noise(b, 0.04, 0.16, 0.04, lowpass=0.9, decay=4.0)
    save("clear_small", b, 0.78)


def sfx_clear_big():
    b = new_buf(0.88)
    notes = [(523.25, 0.00), (659.25, 0.06), (783.99, 0.12),
             (1046.50, 0.18), (1318.51, 0.24)]
    for f, st in notes:
        add_sine(b, st, 0.30, f, None, 0.23, attack=0.002, release=0.14,
                 harmonics=(1.0, 0.34, 0.12))
    for i in range(8):
        add_sine(b, 0.20 + i * 0.033, 0.22, 1800 + i * 240, None, 0.045,
                 attack=0.002, release=0.11, harmonics=(1.0, 0.2))
    add_noise(b, 0.16, 0.30, 0.06, lowpass=0.95, decay=3.0)
    save("clear_big", b, 0.86)


def sfx_clear_mega():
    b = new_buf(1.15)
    notes = [(392.00, 0.00), (523.25, 0.06), (659.25, 0.12),
             (783.99, 0.18), (1046.50, 0.24), (1318.51, 0.30),
             (1567.98, 0.36)]
    for f, st in notes:
        add_sine(b, st, 0.34, f, None, 0.20, attack=0.002, release=0.16,
                 harmonics=(1.0, 0.36, 0.14))
    add_sine(b, 0.0, 0.55, 110, 70, 0.30, attack=0.002, release=0.25,
             harmonics=(1.0, 0.4))
    for i in range(10):
        add_sine(b, 0.30 + i * 0.035, 0.26, 2000 + i * 220, None, 0.042,
                 attack=0.002, release=0.14, harmonics=(1.0,))
    add_noise(b, 0.20, 0.45, 0.07, lowpass=0.95, decay=2.6)
    save("clear_mega", b, 0.90)


def sfx_board_clear():
    b = new_buf(1.95)
    notes = [(523.25, 0.00), (659.25, 0.10), (783.99, 0.20),
             (1046.50, 0.30), (1318.51, 0.42), (1567.98, 0.54),
             (2093.00, 0.68)]
    for f, st in notes:
        add_bell(b, st, 0.80, f, 0.18, decay=2.8)
        add_sine(b, st, 0.30, f, None, 0.16, attack=0.002, release=0.15,
                 harmonics=(1.0, 0.30))
    add_sine(b, 0.0, 0.70, 95, 48, 0.42, attack=0.002, release=0.35,
             harmonics=(1.0, 0.45, 0.18))
    for i in range(16):
        add_sine(b, 0.35 + i * 0.045, 0.30, 2200 + i * 150, None, 0.035,
                 attack=0.002, release=0.16, harmonics=(1.0,))
    add_noise(b, 0.30, 0.90, 0.05, lowpass=0.98, decay=1.8)
    save("board_clear", b, 0.92)


def sfx_theme():
    b = new_buf(0.80)
    add_sine(b, 0.0, 0.55, 320, 1180, 0.26, attack=0.02, release=0.22,
             harmonics=(1.0, 0.22, 0.08), vib=0.004, vib_rate=6.0)
    add_noise(b, 0.0, 0.65, 0.12, lowpass=0.55, decay=2.2, attack=0.08)
    for i in range(5):
        add_sine(b, 0.18 + i * 0.06, 0.24, 1400 + i * 300, None, 0.055,
                 attack=0.003, release=0.13, harmonics=(1.0, 0.2))
    save("theme", b, 0.72)


def sfx_highscore():
    b = new_buf(1.35)
    notes = [(523.25, 0.00), (659.25, 0.11), (783.99, 0.22),
             (1046.50, 0.33), (1318.51, 0.46), (1567.98, 0.60)]
    for f, st in notes:
        add_sine(b, st, 0.42, f, None, 0.20, attack=0.003, release=0.20,
                 harmonics=(1.0, 0.32, 0.12))
        add_bell(b, st + 0.02, 0.55, f, 0.10, decay=3.2)
    for i in range(10):
        add_sine(b, 0.50 + i * 0.04, 0.26, 2100 + i * 180, None, 0.038,
                 attack=0.002, release=0.14, harmonics=(1.0,))
    save("highscore", b, 0.86)


def sfx_achievement():
    b = new_buf(0.95)
    for i, f in enumerate((659.25, 830.61, 1046.50, 1318.51)):
        add_bell(b, i * 0.075, 0.62, f, 0.16, decay=3.0)
        add_sine(b, i * 0.075, 0.26, f, None, 0.11, attack=0.003,
                 release=0.14, harmonics=(1.0, 0.24))
    save("achievement", b, 0.80)


def sfx_daily():
    b = new_buf(1.05)
    notes = [(523.25, 0.00), (587.33, 0.09), (659.25, 0.18),
             (783.99, 0.27), (1046.50, 0.38)]
    for f, st in notes:
        add_sine(b, st, 0.34, f, None, 0.20, attack=0.004, release=0.18,
                 harmonics=(1.0, 0.28, 0.10))
    add_bell(b, 0.40, 0.60, 1318.51, 0.14, decay=3.4)
    add_noise(b, 0.0, 0.55, 0.035, lowpass=0.9, decay=2.5, attack=0.05)
    save("daily", b, 0.80)


def main():
    os.makedirs(OUT, exist_ok=True)
    sfx_pick()
    sfx_place()
    sfx_invalid()
    sfx_clear()
    sfx_clear_small()
    sfx_clear_big()
    sfx_clear_mega()
    sfx_board_clear()
    sfx_combo()
    sfx_theme()
    sfx_highscore()
    sfx_achievement()
    sfx_daily()
    sfx_bomb()
    sfx_shuffle()
    sfx_gameover()
    sfx_click()
    sfx_power()
    sfx_jingle()
    music_xmas()


if __name__ == "__main__":
    main()
