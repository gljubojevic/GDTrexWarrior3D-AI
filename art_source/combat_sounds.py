"""Rebuild the original mono combat one-shots with Python 3, no dependencies."""
from array import array
from math import exp, sin, tau, tanh
from pathlib import Path
from random import Random
import sys
import wave

RATE = 48000
OUT = Path(__file__).resolve().parents[1] / "combat" / "audio"


def sweep(t, start, end, fall, phase=0):
    """Sine oscillator with a continuous phase through an exponential pitch drop."""
    return sin(tau * (end * t + (start - end) * fall * (1 - exp(-t / fall))) + phase)


def pulse(t, dust, crack):
    bolt = sweep(t, 1450, 144, .037, .76 * sin(tau * 94 * t))
    return (bolt * .56 * exp(-24*t) + sweep(t, 290, 63, .014) * .94 * exp(-32*t)
            + crack * 1.65 * exp(-175*t) + dust * .6 * exp(-25*t))


def beam(t, dust, crack):
    # A wider, rising electrical whine separates incoming fire from the wing guns.
    whine = sweep(t, 180, 810, .051, 1.15 * sin(tau * 72 * t))
    return (whine * .43 * exp(-11*t) + sweep(t, 460, 92, .055) * .78 * exp(-15*t)
            + dust * 1.25 * exp(-11*t) + crack * .52 * exp(-54*t))


def shield(t, dust, crack):
    body = sweep(t, 245, 51, .025)
    ripple = sweep(t, 580, 108, .125, 1.6 * sin(tau * 31 * t))
    return (body * 1.12 * exp(-14*t) + ripple * .29 * exp(-8*t)
            + dust * 2.3 * exp(-15*t) + crack * .95 * exp(-85*t))


def drone(t, dust, crack):
    # Let the resonant shell speak just after the firing transient.
    ring = sum(sin(tau * hz * t) for hz in (794, 1061, 1801, 2549))
    ring *= min(1., t/.028)
    return (ring * .25 * exp(-12*t) + sweep(t, 550, 108, .012) * .67 * exp(-36*t)
            + crack * 1.2 * exp(-75*t) + dust * 1.2 * exp(-26*t))


def sparks(t, dust, crack):
    grit = crack * (1 + .6 * sin(tau * 64 * t))
    return (grit * exp(-36*t) + dust * 1.4 * exp(-19*t)
            + sweep(t, 3110, 770, .053) * .32 * exp(-15*t))


def blast(t, dust, crack):
    thump = sweep(t, 172, 37, .04)
    return (thump * .86 * exp(-7*t) + dust * 3.9 * exp(-5*t)
            + crack * 1.1 * exp(-18*t) + dust * 1.7 * exp(-35*abs(t-.108)))


def render(sound, seconds, seed):
    rng = Random(seed)
    low = mid = 0.0
    samples = []
    for i in range(round(seconds * RATE)):
        t = i / RATE
        noise = rng.uniform(-1, 1)
        low += .015 * (noise - low)
        mid += .21 * (noise - mid)
        x = sound(t, mid - low, noise - mid)
        samples.append(tanh(x) * min(1., t/.001, (seconds-t)/.03))
    # A few early reflections give the transient space without a long reverb tail.
    dry = samples.copy()
    for delay, gain in ((.019, .19), (.033, -.115), (.054, .074)):
        offset = round(delay * RATE)
        for i in range(offset, len(samples)):
            samples[i] += dry[i-offset] * gain
    peak = max(map(abs, samples))
    pcm = array("h", (round(x * 30000 / peak) for x in samples))
    if sys.byteorder == "big":
        pcm.byteswap()
    with wave.open(str(OUT / (sound.__name__ + ".wav")), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        file.writeframes(pcm.tobytes())


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for cue, length, seed in [(pulse, .26, 11), (beam, .46, 12), (shield, .59, 13),
                              (drone, .43, 14), (sparks, .32, 15), (blast, .99, 16)]:
        render(cue, length, seed)
