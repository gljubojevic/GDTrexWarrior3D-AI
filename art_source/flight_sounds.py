"""Generate the Manta's two turbine loops and two hull impacts with Python 3."""
from array import array
from math import cos, exp, sin, tau, tanh
from pathlib import Path
from random import Random
import struct
import sys
import wave

RATE = 48000
OUT = Path(__file__).resolve().parents[1] / "vehicles" / "audio"


def write(name, samples, loop=False):
    peak = max(map(abs, samples))
    pcm = array("h", (round(x * 30000 / peak) for x in samples))
    if sys.byteorder == "big":
        pcm.byteswap()
    path = OUT / (name + ".wav")
    with wave.open(str(path), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        file.writeframes(pcm.tobytes())
    if loop:
        # A forward sample loop covering the entire WAV, including its last frame.
        with path.open("r+b") as file:
            file.seek(0, 2)
            file.write(struct.pack("<4s16I", b"smpl", 60, 0, 0, round(1e9 / RATE),
                                   60, 0, 0, 0, 1, 0, 0, 0, 0, len(pcm)-1, 0, 0))
            size = file.tell() - 8
            file.seek(4)
            file.write(struct.pack("<I", size))


def resonance(frequency, bandwidth):
    """Filter white noise into a narrow band with a specified width in Hz."""
    radius = exp(-tau * bandwidth / (2 * RATE))
    a = 2 * radius * cos(tau * frequency / RATE)
    b = radius * radius
    gain = (1 - b) ** .5
    previous = older = 0.

    def filter_sample(noise):
        nonlocal previous, older
        current = noise + a * previous - b * older
        output = gain * (current - older)
        older, previous = previous, current
        return output

    return filter_sample


def turbine(exhaust):
    rng = Random(8601 if exhaust else 8611)
    count = 4 * RATE
    overlap = RATE // 2
    rumble = resonance(82, 95)
    plume = resonance(235, 280)
    fan = resonance(665, 42)
    compressor = resonance(1230, 65)
    intake = resonance(2360, 420)
    low = mid = high = 0.
    samples = []
    for i in range(count + overlap):
        noise = rng.uniform(-1, 1)
        low += .008 * (noise - low)
        mid += .045 * (noise - mid)
        high += .19 * (noise - high)
        # All oscillators complete a whole number of turns in four seconds.
        t = tau * i / RATE
        if exhaust:
            # Broadband air over a bass-heavy, irregular jet plume.
            roar = .37*rumble(noise) + .21*plume(noise)
            air = .52*(high-mid) + .09*(noise-high)
            sound = (roar + air) * (1 + .12*sin(1.75*t) + .07*sin(3.25*t))
        else:
            # Narrow bands soften the blade tones as the compressor spins up.
            drift = 1.5*sin(.75*t) + .6*sin(1.75*t)
            blades = .105*sin(665*t + drift) + .059*sin(1230*t + 1.9*drift)
            hiss = .28*(high-low) + .115*intake(noise) + .08*(noise-high)
            sound = blades + .14*fan(noise) + .12*compressor(noise) + hiss
        samples.append(tanh(sound))
    # Crossfade the filtered noise at the seam.
    for i in range(overlap):
        weight = i / overlap
        samples[i] = samples[i] * weight + samples[count+i] * (1-weight)
    write("exhaust" if exhaust else "turbine", samples[:count], True)


def impact(heavy):
    rng = Random(8713 if heavy else 8714)
    low = mid = 0.
    seconds = .84 if heavy else .45
    samples = []
    for i in range(round(RATE * seconds)):
        t = i / RATE
        noise = rng.uniform(-1, 1)
        low += .013 * (noise - low)
        mid += .18 * (noise - mid)
        rattle = 0.
        for delay, gain in [(0, 1), (.029, .58), (.083, .34), (.146, .18)]:
            x = t - delay
            if x >= 0:
                rattle += gain * exp(-65*x) * min(1., x*2500)
        plate = sum(sin(t*tau*f) for f in (241, 391, 618, 971, 1363))
        hit = (mid*2 + .76*noise) * rattle + plate*.115*exp(-14*t)
        if heavy:
            hit += .96*sin(tau*(49*t + 2.8*(1-exp(-42*t))))*exp(-11*t)
            hit += (low*4 + mid*.75)*exp(-6*t)
        else:
            hit += (mid-low)*.68*exp(-13*t)
        samples.append(tanh(hit) * min(1., t/.001, (seconds-t)/.03))
    write("hull_slam" if heavy else "hull_clang", samples)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for variant in (False, True):
        turbine(variant)
        impact(variant)
