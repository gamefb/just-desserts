#!/usr/bin/env python3
"""Generates the chiptune-style sound effects for Just Desserts.

Usage:  python3 make_sfx.py <path-to-project>
"""
import os
import sys
import wave

import numpy as np

SR = 22050
rng = np.random.default_rng(7)


def t(dur):
    return np.arange(int(SR * dur)) / SR


def osc(freq, dur, kind="square", duty=0.5):
    """freq may be a number or an array (one value per sample) for sweeps."""
    n = int(SR * dur)
    f = np.full(n, float(freq)) if np.isscalar(freq) else np.asarray(freq, float)[:n]
    phase = np.cumsum(f) / SR
    frac = phase % 1.0
    if kind == "square":
        return np.where(frac < duty, 1.0, -1.0)
    if kind == "tri":
        return 4 * np.abs(frac - 0.5) - 1
    if kind == "saw":
        return 2 * frac - 1
    return np.sin(2 * np.pi * phase)


def env(sig, attack=0.004, decay=None, release=0.02):
    n = len(sig)
    e = np.ones(n)
    a = max(1, int(SR * attack))
    e[:a] = np.linspace(0, 1, a)
    if decay:
        e *= np.exp(-np.arange(n) / (SR * decay))
    r = max(1, min(n, int(SR * release)))
    e[-r:] *= np.linspace(1, 0, r)
    return sig * e


def note(freq, dur, kind="square", vol=0.5, decay=None, duty=0.5):
    return env(osc(freq, dur, kind, duty), decay=decay) * vol


def seq(*parts):
    return np.concatenate(parts)


def gap(dur):
    return np.zeros(int(SR * dur))


def sweep(f0, f1, dur):
    return np.linspace(f0, f1, int(SR * dur))


def gurgle():
    """A stomach that has made a terrible discovery."""
    dur = 1.15
    x = t(dur)
    wob = 85 + 40 * np.sin(2 * np.pi * 5.5 * x) + 25 * np.sin(2 * np.pi * 9.1 * x + 1)
    wob += np.linspace(30, -25, len(x))
    body = osc(wob, dur, "sine") * 0.55 + osc(wob * 2.01, dur, "tri") * 0.18
    pulse = 0.55 + 0.45 * np.sin(2 * np.pi * 7 * x) ** 2
    out = env(body * pulse, attack=0.05, release=0.25)
    for start, f0, f1 in ((0.18, 180, 420), (0.47, 150, 380), (0.78, 210, 520)):
        b = env(osc(sweep(f0, f1, 0.07), 0.07, "sine"), decay=0.05) * 0.35
        i = int(SR * start)
        out[i:i + len(b)] += b
    return out * 0.9


def thud():
    dur = 0.35
    x = t(dur)
    low = osc(sweep(140, 45, dur), dur, "sine") * np.exp(-x / 0.09)
    noise = rng.uniform(-1, 1, len(x)) * np.exp(-x / 0.03) * 0.5
    return (low * 0.9 + noise) * 0.8


SOUNDS = {
    "click": seq(note(700, 0.03, vol=0.3), note(930, 0.035, vol=0.3)),
    "add": seq(note(523, 0.05, vol=0.3), note(784, 0.07, vol=0.3, decay=0.06)),
    "remove": seq(note(784, 0.05, vol=0.3), note(440, 0.07, vol=0.3, decay=0.06)),
    "deny": seq(note(120, 0.09, "saw", 0.35), gap(0.03), note(100, 0.12, "saw", 0.35)),
    "tick": note(1100, 0.012, vol=0.12),
    "serve": note(1319, 0.7, "sine", 0.45, decay=0.22) + note(2637, 0.7, "sine", 0.18, decay=0.12),
    "yum": seq(*[note(f, 0.07, "tri", 0.45) for f in (659, 784, 988)], note(1319, 0.2, "tri", 0.45, decay=0.12)),
    "gurgle": gurgle(),
    "revenge": seq(*[note(f, 0.085, vol=0.3, duty=0.25) for f in (523, 659, 784)],
                   note(1047, 0.1, vol=0.3, duty=0.25), note(784, 0.07, vol=0.3, duty=0.25),
                   note(1047, 0.38, vol=0.32, duty=0.25, decay=0.25)),
    "fail": seq(*[note(f, 0.16, "saw", 0.3) for f in (392, 370, 349)], note(sweep(330, 230, 0.45), 0.45, "saw", 0.3, decay=0.3)),
    "karma": seq(note(1047, 0.12, "sine", 0.35, decay=0.2), note(1319, 0.12, "sine", 0.35, decay=0.2),
                 note(1568, 0.45, "sine", 0.38, decay=0.22)),
    "star": note(1760, 0.16, "sine", 0.35, decay=0.07) + note(3520, 0.16, "sine", 0.12, decay=0.04),
    "alarm": seq(*[seq(note(660, 0.13, vol=0.28), note(880, 0.13, vol=0.28)) for _ in range(4)]),
    "day": seq(note(1319, 0.22, "sine", 0.4, decay=0.2), note(1047, 0.6, "sine", 0.4, decay=0.3)),
    "stamp": thud(),
    "win": seq(*[note(f, 0.11, vol=0.3, duty=0.25) for f in (523, 523, 523)], note(659, 0.22, vol=0.3, duty=0.25),
               note(587, 0.11, vol=0.3, duty=0.25), note(659, 0.11, vol=0.3, duty=0.25),
               note(784, 0.6, vol=0.32, duty=0.25, decay=0.4)),
}


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    out = os.path.join(sys.argv[1], "assets", "sfx")
    os.makedirs(out, exist_ok=True)
    for name, sig in SOUNDS.items():
        sig = np.clip(sig, -1, 1)
        pcm = (sig * 32000).astype("<i2")
        with wave.open(os.path.join(out, name + ".wav"), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
    print(f"wrote {len(SOUNDS)} sounds into {out}")


if __name__ == "__main__":
    main()
