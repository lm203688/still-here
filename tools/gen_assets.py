#!/usr/bin/env python3
"""Generate short, soft synthesized cues for Echoes: Still Here.

Pure stdlib (wave/math/struct). Only writes the .wav files under assets/audio/.
"""
from __future__ import annotations

import math
import os
import struct
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "audio")
SR = 22050


def tone(freq0: float, freq1: float, dur: float, amp: float = 0.5, shape: str = "sine", decay: float = 3.0, delay: float = 0.0) -> list[float]:
    n = int(SR * dur)
    out = [0.0] * n
    phase = 0.0
    for i in range(n):
        t = i / max(1, n - 1)
        f = freq0 + (freq1 - freq0) * t
        phase += 2.0 * math.pi * f / SR
        if shape == "sine":
            s = math.sin(phase)
        elif shape == "tri":
            s = 2.0 / math.pi * math.asin(math.sin(phase))
        else:
            s = math.sin(phase)
        env = math.exp(-decay * t) * min(1.0, t * 45.0) * min(1.0, (1.0 - t) * 22.0)
        out[i] = s * env * amp
    if delay > 0.0:
        pad = [0.0] * int(SR * delay)
        return pad + out
    return out


def mix(*tracks: list[float]) -> list[float]:
    n = max(len(t) for t in tracks)
    out = [0.0] * n
    for t in tracks:
        for i, v in enumerate(t):
            out[i] += v
    return out


def write_wav(name: str, samples: list[float]) -> None:
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name + ".wav")
    peak = max(0.001, max(abs(s) for s in samples))
    norm = 0.80 / peak if peak > 0.80 else 1.0
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        frames = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s * norm)) * 32767)) for s in samples)
        w.writeframes(frames)
    print("wrote", os.path.relpath(path, ROOT), len(samples), "frames")


def main() -> None:
    # A soft wooden tap when a clue card or button is pressed.
    write_wav("tap", tone(520, 620, 0.065, 0.38, "sine", 8.0))
    # A single low, rounded note for a slip — never harsh.
    write_wav("slip", mix(tone(294, 247, 0.18, 0.34, "sine", 4.0), tone(220, 196, 0.24, 0.22, "sine", 3.4, 0.06)))
    # A two-note rising chime when an anchor takes hold.
    write_wav("hold", mix(tone(523.25, 523.25, 0.20, 0.33, "sine", 2.8), tone(659.25, 659.25, 0.24, 0.30, "sine", 2.6, 0.09), tone(783.99, 783.99, 0.28, 0.18, "sine", 2.8, 0.16)))
    # A warm three-note arpeggio for finishing a room.
    write_wav("chapter", mix(tone(392.0, 392.0, 0.24, 0.30, "sine", 2.4), tone(523.25, 523.25, 0.28, 0.28, "sine", 2.3, 0.10), tone(659.25, 659.25, 0.34, 0.27, "sine", 2.1, 0.20), tone(783.99, 783.99, 0.44, 0.22, "sine", 1.9, 0.31)))
    # A full, gentle phrase for a held anchor or the ending.
    write_wav("complete", mix(tone(523.25, 523.25, 0.24, 0.26, "sine", 2.2), tone(659.25, 659.25, 0.28, 0.25, "sine", 2.0, 0.10), tone(783.99, 783.99, 0.32, 0.25, "sine", 1.9, 0.20), tone(1046.5, 1046.5, 0.46, 0.22, "sine", 1.7, 0.30), tone(1318.5, 1318.5, 0.52, 0.15, "sine", 1.8, 0.42)))


if __name__ == "__main__":
    main()