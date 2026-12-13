#!/usr/bin/env python3
"""Synthesizes Poopsweeper's sound effects from scratch.

Everything here is generated from sine/triangle oscillators and seeded white noise:
no samples, no downloaded audio. Output is deterministic (fixed random seed).

Usage:
    python3 Tools/Sound/synthesize_sfx.py              # writes App/Resources/Sounds/*.caf (macOS)
    python3 Tools/Sound/synthesize_sfx.py --wav DIR    # writes plain .wav files to DIR (any OS)

The .caf conversion uses macOS's built-in `afconvert` (IMA4 ADPCM: small, and unlike AAC
it has no encoder delay, so short taps play instantly). Requires only the Python 3 stdlib.
"""

import argparse
import math
import os
import random
import shutil
import struct
import subprocess
import sys
import tempfile
import wave

RATE = 44_100
TAU = 2 * math.pi


# ---------------------------------------------------------------------------
# Building blocks. A "signal" is a plain list of floats in -1…1.
# ---------------------------------------------------------------------------

def silence(seconds):
    return [0.0] * int(seconds * RATE)


def tone(freq_start, freq_end, seconds, shape="sine", vibrato=0.0, vibrato_rate=6.0):
    """An oscillator gliding exponentially from freq_start to freq_end."""
    count = int(seconds * RATE)
    out = []
    phase = 0.0
    for i in range(count):
        t = i / max(count - 1, 1)
        freq = freq_start * (freq_end / freq_start) ** t
        if vibrato:
            freq *= 1 + vibrato * math.sin(TAU * vibrato_rate * i / RATE)
        phase += freq / RATE
        p = phase % 1.0
        if shape == "sine":
            out.append(math.sin(TAU * p))
        elif shape == "triangle":
            out.append(4 * abs(p - 0.5) - 1)
        else:
            raise ValueError(shape)
    return out


def noise(seconds, rng):
    return [rng.uniform(-1, 1) for _ in range(int(seconds * RATE))]


def lowpass(signal, cutoff):
    """One-pole low-pass filter. `cutoff` may be a number or a function of 0…1 progress."""
    out = []
    y = 0.0
    count = len(signal)
    for i, x in enumerate(signal):
        fc = cutoff(i / max(count - 1, 1)) if callable(cutoff) else cutoff
        a = 1 - math.exp(-TAU * fc / RATE)
        y += a * (x - y)
        out.append(y)
    return out


def highpass(signal, cutoff):
    low = lowpass(signal, cutoff)
    return [x - l for x, l in zip(signal, low)]


def envelope(signal, attack, decay_power=1.0, release=0.005):
    """Linear attack, then a power-curve decay to zero over the rest of the signal."""
    count = len(signal)
    attack_n = max(int(attack * RATE), 1)
    release_n = max(int(release * RATE), 1)
    out = []
    for i, x in enumerate(signal):
        if i < attack_n:
            gain = i / attack_n
        else:
            remaining = 1 - (i - attack_n) / max(count - attack_n, 1)
            gain = max(remaining, 0) ** decay_power
        if i >= count - release_n:
            gain *= (count - i) / release_n
        out.append(x * gain)
    return out


def pluck(freq, seconds, brightness=0.35, bell=0.0):
    """A soft plucked/bell note: fundamental + octave + optional inharmonic 'bell' partial."""
    base = tone(freq, freq, seconds)
    octave = tone(freq * 2, freq * 2, seconds)
    signal = [b + brightness * o for b, o in zip(base, octave)]
    if bell:
        partial = envelope(tone(freq * 2.76, freq * 2.76, seconds), 0.001, 3.0)
        signal = [s + bell * p for s, p in zip(signal, partial)]
    return envelope(signal, 0.004, 2.2)


def gain(signal, amount):
    return [x * amount for x in signal]


def mix(*layers):
    """Mixes (offset_seconds, signal) pairs."""
    length = max(int(offset * RATE) + len(sig) for offset, sig in layers)
    out = [0.0] * length
    for offset, sig in layers:
        start = int(offset * RATE)
        for i, x in enumerate(sig):
            out[start + i] += x
    return out


def normalize(signal, peak_db=-3.0):
    peak = max(abs(x) for x in signal) or 1.0
    target = 10 ** (peak_db / 20)
    return [x / peak * target for x in signal]


def note(name):
    """Note name like 'C5' or 'F#4' to frequency (A4 = 440 Hz)."""
    names = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    semis = names[name[0]]
    rest = name[1:]
    if rest.startswith("#"):
        semis += 1
        rest = rest[1:]
    elif rest.startswith("b"):
        semis -= 1
        rest = rest[1:]
    octave = int(rest)
    return 440.0 * 2 ** ((semis + 12 * (octave - 4)) / 12)


# ---------------------------------------------------------------------------
# The effects.
# ---------------------------------------------------------------------------

def scoop(rng):
    """A soft 'shff' of litter plus a tiny plastic tock."""
    grit = highpass(noise(0.14, rng), 900)
    grit = lowpass(grit, lambda t: 5200 - 3800 * t)
    grit = envelope(grit, 0.008, 1.8)
    tock = envelope(tone(300, 170, 0.05), 0.001, 2.5)
    return normalize(mix((0, gain(grit, 0.9)), (0, gain(tock, 0.5))), -4)


def cascade(rng):
    """A flood reveal: a quick rising run of bright plinks over a sweep of litter."""
    sweep = highpass(noise(0.42, rng), 700)
    sweep = lowpass(sweep, lambda t: 1800 + 4200 * t)
    sweep = envelope(sweep, 0.05, 1.6)
    layers = [(0, gain(sweep, 0.35))]
    for i, name in enumerate(["C6", "D6", "E6", "G6", "A6", "C7"]):
        layers.append((0.02 + i * 0.045, gain(pluck(note(name), 0.18, 0.2), 0.42)))
    return normalize(mix(*layers), -4)


def mark_on(rng):
    """A squishy paw-pad 'boop' with a little bounce."""
    boop = envelope(tone(720, 430, 0.11), 0.003, 1.6)
    body = envelope(tone(360, 215, 0.11), 0.003, 1.8)
    tap = envelope(lowpass(noise(0.012, rng), 3000), 0.0005, 2)
    return normalize(mix((0, boop), (0, gain(body, 0.4)), (0, gain(tap, 0.25))), -4)


def mark_off(rng):
    """The paw lifting off: a quieter, upward 'bip'."""
    bip = envelope(tone(420, 640, 0.08), 0.004, 1.5)
    return normalize(gain(bip, 0.8), -7)


def lose(rng):
    """A comic squelch followed by a descending, wobbly 'wah-wah-wahh'."""
    squelch = lowpass(noise(0.26, rng), lambda t: 900 + 600 * math.sin(TAU * 9 * t) ** 2)
    squelch = envelope(squelch, 0.01, 1.4)
    blorp = envelope(tone(180, 70, 0.22, vibrato=0.08, vibrato_rate=22), 0.005, 1.2)
    layers = [(0, gain(squelch, 0.8)), (0, gain(blorp, 0.6))]
    for i, (name, length) in enumerate([("G4", 0.18), ("E4", 0.18), ("C4", 0.42)]):
        voice = tone(note(name), note(name) * 0.985, length, shape="triangle", vibrato=0.012, vibrato_rate=5.5)
        voice = lowpass(voice, 2200)
        layers.append((0.28 + i * 0.2, gain(envelope(voice, 0.02, 0.9, release=0.03), 0.45)))
    return normalize(mix(*layers), -3)


def win(rng):
    """A short, bouncy celebration: a rising arpeggio that lands on a sparkly chord."""
    layers = []
    melody = [("G5", 0.00), ("C6", 0.09), ("E6", 0.18), ("D6", 0.27), ("G6", 0.36)]
    for name, at in melody:
        layers.append((at, gain(pluck(note(name), 0.3, 0.3, bell=0.15), 0.5)))
    for name in ["C5", "E5", "G5", "C6"]:
        layers.append((0.48, gain(pluck(note(name), 0.9, 0.25, bell=0.2), 0.28)))
    shimmer = highpass(noise(0.6, rng), 6000)
    shimmer = envelope(shimmer, 0.1, 2.0)
    layers.append((0.48, gain(shimmer, 0.08)))
    return normalize(mix(*layers), -3)


def tap(rng):
    """A tiny, dry UI tick."""
    click = envelope(tone(1900, 1500, 0.03), 0.0005, 3.0)
    grit = envelope(highpass(noise(0.01, rng), 2500), 0.0003, 2.0)
    return normalize(mix((0, click), (0, gain(grit, 0.3))), -9)


EFFECTS = {
    "scoop": scoop,
    "cascade": cascade,
    "mark-on": mark_on,
    "mark-off": mark_off,
    "lose": lose,
    "win": win,
    "tap": tap,
}


# ---------------------------------------------------------------------------
# Output.
# ---------------------------------------------------------------------------

def write_wav(path, signal):
    with wave.open(path, "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        frames = b"".join(struct.pack("<h", int(max(-1, min(1, x)) * 32767)) for x in signal)
        out.writeframes(frames)


def main():
    root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--wav", metavar="DIR", help="write .wav files to DIR instead of .caf files into the app")
    parser.add_argument("--out", default=os.path.join(root, "App", "Resources", "Sounds"), help="directory for .caf files")
    args = parser.parse_args()

    if not args.wav and not shutil.which("afconvert"):
        sys.exit("afconvert not found (macOS only). Use --wav DIR to write .wav files instead.")

    with tempfile.TemporaryDirectory() as scratch:
        wav_dir = args.wav or scratch
        os.makedirs(wav_dir, exist_ok=True)
        if not args.wav:
            os.makedirs(args.out, exist_ok=True)
        for name, make in EFFECTS.items():
            rng = random.Random(f"poopsweeper-{name}")
            signal = make(rng)
            wav_path = os.path.join(wav_dir, f"{name}.wav")
            write_wav(wav_path, signal)
            if args.wav:
                print(f"wrote {wav_path} ({len(signal) / RATE:.2f}s)")
                continue
            caf_path = os.path.join(args.out, f"{name}.caf")
            subprocess.run(["afconvert", "-f", "caff", "-d", "ima4", wav_path, caf_path], check=True)
            print(f"wrote {caf_path} ({len(signal) / RATE:.2f}s, {os.path.getsize(caf_path)} bytes)")


if __name__ == "__main__":
    main()
