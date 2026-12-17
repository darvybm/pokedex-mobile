"""Synthesizes the battle scene's sound effects (all original, made here).

Run from the repo root: python tool/sfx/synth.py
Writes 16-bit mono WAV files to assets/battle/sfx/.
"""
import os
import wave

import numpy as np

RATE = 22050
OUT = os.path.join('assets', 'battle', 'sfx')
rng = np.random.default_rng(7)


def t(duration):
    return np.arange(int(RATE * duration)) / RATE


def env(n, attack=0.005, decay=0.1, sustain=0.0):
    x = np.arange(n) / RATE
    a = np.clip(x / max(attack, 1e-4), 0, 1)
    d = np.exp(-np.maximum(x - attack, 0) / decay)
    return a * (sustain + (1 - sustain) * d)


def osc(freq, kind='sine'):
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    if kind == 'sine':
        return np.sin(phase)
    if kind == 'square':
        return np.sign(np.sin(phase)) * 0.6
    if kind == 'triangle':
        return 2 / np.pi * np.arcsin(np.sin(phase))
    if kind == 'saw':
        return 2 * ((phase / (2 * np.pi)) % 1) - 1
    raise ValueError(kind)


def sweep(f0, f1, n, curve='exp'):
    x = np.linspace(0, 1, n)
    return f0 * (f1 / f0) ** x if curve == 'exp' else f0 + (f1 - f0) * x


def noise(n):
    return rng.uniform(-1, 1, n)


def lowpass(x, cutoff):
    """One-pole lowpass; cutoff may be an array (sweeps)."""
    cutoff = np.broadcast_to(cutoff, x.shape)
    alpha = 1 - np.exp(-2 * np.pi * cutoff / RATE)
    y = np.zeros_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += alpha[i] * (v - acc)
        y[i] = acc
    return y


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def pad(x, duration):
    n = int(RATE * duration)
    return np.pad(x, (0, max(0, n - len(x))))[:n]


def at(x, offset, total):
    out = np.zeros(int(RATE * total))
    start = int(RATE * offset)
    end = min(len(out), start + len(x))
    out[start:end] += x[: end - start]
    return out


def echo(x, delay=0.07, feedback=0.35, taps=4):
    out = x.copy()
    d = int(RATE * delay)
    for k in range(1, taps + 1):
        shifted = np.zeros_like(x)
        if d * k < len(x):
            shifted[d * k:] = x[: len(x) - d * k]
        out += shifted * feedback ** k
    return out


def note(freq, duration, kind='triangle', decay=0.15, attack=0.004):
    n = int(RATE * duration)
    return osc(np.full(n, freq), kind) * env(n, attack, decay)


def hz(name):
    names = {'C': -9, 'D': -7, 'E': -5, 'F': -4, 'G': -2, 'A': 0, 'B': 2}
    semis = names[name[0]] + (int(name[-1]) - 4) * 12
    return 440 * 2 ** (semis / 12)


def write(name, x, gain=0.85):
    x = np.tanh(x * 1.2)
    peak = np.max(np.abs(x)) or 1
    x = x / peak * gain
    fade = min(len(x), int(RATE * 0.01))
    x[-fade:] *= np.linspace(1, 0, fade)
    data = (x * 32767).astype('<i2').tobytes()
    with wave.open(os.path.join(OUT, f'{name}.wav'), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(data)


def thump(duration=0.22, f0=170, f1=45, decay=0.09):
    n = int(RATE * duration)
    body = osc(sweep(f0, f1, n), 'sine') * env(n, 0.002, decay)
    crack = lowpass(noise(n), 2600) * env(n, 0.001, 0.025) * 1.4
    return body + crack


def build():
    os.makedirs(OUT, exist_ok=True)

    write('hit', thump())

    n = int(RATE * 0.3)
    zap = osc(sweep(1400, 180, n), 'square') * env(n, 0.002, 0.08) * 0.5
    fizz = highpass(noise(n), 1800) * env(n, 0.002, 0.06) * 0.6
    write('hit_special', zap + fizz + pad(thump(0.2, 140, 50, 0.07), 0.3) * 0.8)

    total = 0.38
    strong = at(thump(0.3, 220, 40, 0.12) * 1.3, 0, total) + at(thump(0.25, 260, 60, 0.08), 0.055, total)
    n = int(RATE * total)
    strong += highpass(noise(n), 3000) * env(n, 0.001, 0.03)
    write('hit_super', strong, gain=0.95)

    write('hit_weak', lowpass(thump(0.18, 120, 50, 0.06), 700), gain=0.55)

    n = int(RATE * 0.45)
    ring = sum(osc(np.full(n, f), 'sine') * env(n, 0.001, d) for f, d in [(1760, 0.18), (2640, 0.12), (4150, 0.08)])
    click = highpass(noise(n), 2500) * env(n, 0.0005, 0.015) * 2
    write('crit', click + ring * 0.5 + pad(thump(0.2, 200, 60, 0.06), 0.45))

    n = int(RATE * 0.34)
    shape = np.sin(np.linspace(0, np.pi, n)) ** 2
    write('whoosh', lowpass(noise(n), 400 + 3200 * shape) * shape, gain=0.5)

    n = int(RATE * 0.36)
    vib = 1 + 0.03 * np.sin(2 * np.pi * 18 * np.arange(n) / RATE)
    rise = osc(sweep(320, 1300, n) * vib, 'triangle') * env(n, 0.03, 0.3, 0.3)
    write('charge', rise + lowpass(noise(n), 2000) * 0.15 * env(n, 0.02, 0.2), gain=0.5)

    seq = [hz('E5'), hz('G5'), hz('B5'), hz('E6')]
    total = 0.5
    x = sum(at(note(f, 0.2, 'triangle', 0.08), i * 0.055, total) for i, f in enumerate(seq))
    write('status_move', echo(x, 0.06, 0.3), gain=0.5)

    n = int(RATE * 0.45)
    wob = sweep(620, 240, n) * (1 + 0.08 * np.sin(2 * np.pi * 13 * np.arange(n) / RATE))
    write('status', lowpass(osc(wob, 'square'), 1500) * env(n, 0.005, 0.3, 0.2), gain=0.5)

    for name, notes in [('stat_up', ['C6', 'E6', 'G6']), ('stat_down', ['G5', 'E5', 'C5'])]:
        total = 0.36
        x = sum(at(note(hz(m), 0.1, 'square', 0.05), i * 0.075, total) for i, m in enumerate(notes))
        write(name, lowpass(x, 3500), gain=0.42)

    total = 0.8
    bell = sum(
        at(note(hz(m), 0.6, 'sine', 0.25) + pad(note(hz(m) * 2.01, 0.4, 'sine', 0.1), 0.6) * 0.3, i * 0.08, total)
        for i, m in enumerate(['C6', 'E6', 'G6', 'C7'])
    )
    write('heal', echo(bell, 0.09, 0.25), gain=0.45)

    total = 0.4
    pop = at(highpass(noise(int(RATE * 0.03)), 1500), 0, total) * 0.8
    pop += at(osc(sweep(700, 1700, int(RATE * 0.06)), 'sine') * env(int(RATE * 0.06), 0.001, 0.04), 0.005, total)
    sparkle = sum(at(note(f, 0.12, 'sine', 0.05), 0.07 + i * 0.04, total) * 0.35 for i, f in enumerate([2093, 2637, 3136, 4186]))
    write('ball', pop + sparkle, gain=0.6)

    n = int(RATE * 0.75)
    fall = lowpass(osc(sweep(520, 70, n), 'square'), 1200) * env(n, 0.01, 0.5, 0.0)
    write('faint', fall, gain=0.5)

    total = 1.3
    n = int(RATE * 1.0)
    riser = lowpass(osc(sweep(180, 1500, n), 'saw') * 0.4 + noise(n) * 0.3, sweep(400, 5000, n)) * np.linspace(0.2, 1, n)
    chord = sum(note(hz(m), 0.6, 'triangle', 0.3) for m in ['C5', 'E5', 'G5', 'C6'])
    write('mega', at(riser, 0, total) + at(echo(chord, 0.08, 0.3), 0.95, total), gain=0.6)

    total = 1.6
    lead = [('C5', 0, 0.12), ('E5', 0.12, 0.12), ('G5', 0.24, 0.12), ('C6', 0.36, 0.9)]
    fan = sum(at(note(hz(m), d + 0.1, 'square', 0.12 if d < 0.5 else 0.5) * 0.5, s, total) for m, s, d in lead)
    fan += sum(at(note(hz(m), 1.0, 'triangle', 0.45), 0.36, total) * 0.5 for m in ['E5', 'G5'])
    fan += at(thump(0.3, 120, 40, 0.15) * 0.7, 0.36, total)
    write('win', echo(lowpass(fan, 4000), 0.1, 0.2), gain=0.6)

    total = 1.5
    sad = [('E5', 0, 0.22), ('C5', 0.24, 0.22), ('A4', 0.48, 0.22), ('G#4', 0.72, 0.7)]
    lose = sum(at(note(hz(m.replace('#', '')) * (2 ** (1 / 12) if '#' in m else 1), d + 0.1, 'triangle', 0.2 if d < 0.5 else 0.5) * 0.6, s, total) for m, s, d in sad)
    write('lose', echo(lowpass(lose, 2500), 0.12, 0.25), gain=0.5)

    total = 0.9
    boom = thump(0.7, 110, 32, 0.3) * 1.2
    boom += lowpass(noise(len(boom)), 500) * env(len(boom), 0.002, 0.2)
    write('vs', echo(pad(boom, total), 0.12, 0.3, 3), gain=0.8)

    n = int(RATE * 0.08)
    write('turn', lowpass(osc(np.full(n, 880), 'sine') * env(n, 0.001, 0.02), 3000), gain=0.25)


if __name__ == '__main__':
    build()
    print(sorted(os.listdir(OUT)))
