import math
import struct

RATE = 48000
TAU = 2.0 * math.pi


def _span(buf, start, length):
    first = int(round(start * RATE))
    count = int(round(length * RATE))
    end = first + count
    if end > len(buf):
        buf.extend([0.0] * (end - len(buf)))
    return first, count


def shape(t, length, attack, release, tau=None):
    gain = 1.0
    if t < attack:
        gain = 0.5 - 0.5 * math.cos(math.pi * t / attack)
    left = length - t
    if left < release:
        gain *= 0.5 - 0.5 * math.cos(math.pi * max(left, 0.0) / release)
    if tau:
        gain *= math.exp(-t / tau)
    return gain


def tone(buf, start, length, freq, amp, partials=((1.0, 1.0, 1.0),), attack=0.005,
         release=0.05, tau=None, vibrato=0.0, rate=5.0):
    first, count = _span(buf, start, length)
    for i in range(count):
        t = i / RATE
        gain = amp * shape(t, length, attack, release)
        wobble = 1.0 + vibrato * math.sin(TAU * rate * t)
        value = 0.0
        for ratio, weight, keep in partials:
            decay = math.exp(-t / (tau * keep)) if tau else 1.0
            value += weight * decay * math.sin(TAU * freq * ratio * t * wobble)
        buf[first + i] += gain * value


def fm(buf, start, length, carrier, ratio, index, amp, attack=0.002, release=0.04,
       tau=0.1, index_tau=0.03):
    first, count = _span(buf, start, length)
    for i in range(count):
        t = i / RATE
        depth = index * math.exp(-t / index_tau)
        mod = depth * math.sin(TAU * carrier * ratio * t)
        buf[first + i] += amp * shape(t, length, attack, release, tau) * math.sin(
            TAU * carrier * t + mod)


def glide(buf, start, length, low, high, amp, partials=((1.0, 1.0, 1.0),), attack=0.01,
          release=0.05, tau=None):
    first, count = _span(buf, start, length)
    phase = 0.0
    for i in range(count):
        t = i / RATE
        freq = low * (high / low) ** (t / length)
        phase += TAU * freq / RATE
        value = 0.0
        for ratio, weight, _ in partials:
            value += weight * math.sin(phase * ratio)
        buf[first + i] += amp * shape(t, length, attack, release, tau) * value


def _coefficient(cutoff):
    return 1.0 - math.exp(-TAU * cutoff / RATE)


def noise(buf, start, length, rng, amp, attack=0.001, release=0.01, tau=None,
          lowpass=None, highpass=None):
    first, count = _span(buf, start, length)
    low_state = 0.0
    high_state = 0.0
    low_k = _coefficient(lowpass) if lowpass else 1.0
    high_k = _coefficient(highpass) if highpass else 0.0
    for i in range(count):
        t = i / RATE
        sample = rng.uniform(-1.0, 1.0)
        low_state += low_k * (sample - low_state)
        high_state += high_k * (low_state - high_state)
        value = low_state - high_state
        buf[first + i] += amp * shape(t, length, attack, release, tau) * value


def ping(buf, start, length, rng, freq, q, amp, burst=0.004, release=0.02):
    first, count = _span(buf, start, length)
    w = TAU * freq / RATE
    alpha = math.sin(w) / (2.0 * q)
    norm = 1.0 + alpha
    b0 = alpha / norm
    a1 = -2.0 * math.cos(w) / norm
    a2 = (1.0 - alpha) / norm
    x1 = x2 = y1 = y2 = 0.0
    hit = int(burst * RATE)
    for i in range(count):
        t = i / RATE
        x = rng.uniform(-1.0, 1.0) * shape(t, burst, burst / 4.0, burst / 2.0) if i < hit else 0.0
        y = b0 * x - b0 * x2 - a1 * y1 - a2 * y2
        x2, x1 = x1, x
        y2, y1 = y1, y
        buf[first + i] += amp * shape(t, length, 0.0005, release) * y


def peak(buf):
    return max(abs(v) for v in buf)


def finish(buf, peak_db, tail=0.005):
    buf.extend([0.0] * int(round(tail * RATE)))
    scale = 10.0 ** (peak_db / 20.0) / peak(buf)
    samples = [max(-32768, min(32767, int(round(v * scale * 32767.0)))) for v in buf]
    return struct.pack('<%dh' % len(samples), *samples)


def measure(pcm):
    samples = struct.unpack('<%dh' % (len(pcm) // 2), pcm)
    top = max(abs(v) for v in samples)
    return {
        'durationMs': int(round(len(samples) * 1000 / RATE)),
        'peakDbfs': round(20.0 * math.log10(top / 32768.0), 2),
    }
