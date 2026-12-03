from game import GAME
from voices import fm, glide, noise, ping, tone

BELL = ((1.0, 1.0, 1.0), (2.0, 0.3, 0.6), (2.76, 0.22, 0.4), (5.4, 0.06, 0.2))
CHIME = ((1.0, 1.0, 1.0), (2.0, 0.35, 0.5), (3.0, 0.12, 0.3), (4.2, 0.05, 0.2))
MALLET = ((1.0, 1.0, 1.0), (2.0, 0.12, 0.5), (4.0, 0.06, 0.2))
WARM = ((1.0, 1.0, 1.0), (2.0, 0.25, 0.6), (3.0, 0.08, 0.4))
SOFT = ((1.0, 1.0, 1.0), (2.0, 0.18, 0.5), (3.0, 0.04, 0.3))


def level_up(rng):
    buf = []
    for step, freq in enumerate((523.25, 659.26, 783.99, 1046.5)):
        tone(buf, 0.1 * step, 0.5, freq, 0.22, CHIME, attack=0.004, release=0.1, tau=0.25)
    for freq in (1046.5, 1318.51, 1567.98):
        tone(buf, 0.42, 1.08, freq, 0.13, CHIME, attack=0.012, release=0.4, tau=0.55,
             vibrato=0.002)
    for _ in range(12):
        start = 0.45 + rng.random() * 0.85
        freq = 2600.0 + rng.random() * 2600.0
        tone(buf, start, 0.14, freq, 0.025, attack=0.002, release=0.06, tau=0.04)
    return buf


def rest(rng):
    buf = []
    for step, freq in enumerate((174.61, 261.63, 329.63, 440.0)):
        tone(buf, 0.05 * step, 1.6, freq, 0.2, WARM, attack=0.14, release=0.7, tau=0.7)
    noise(buf, 0.0, 0.9, rng, 0.02, attack=0.3, release=0.5, lowpass=700.0, highpass=120.0)
    return buf


def message(rng):
    buf = []
    glide(buf, 0.0, 0.16, 150.0, 55.0, 0.6, attack=0.003, release=0.06, tau=0.05)
    noise(buf, 0.0, 0.07, rng, 0.3, attack=0.001, release=0.03, tau=0.02, lowpass=1800.0,
          highpass=200.0)
    tone(buf, 0.03, 0.48, 293.66, 0.16, WARM, attack=0.02, release=0.2, tau=0.18)
    return buf


def request(rng):
    buf = []
    tone(buf, 0.0, 0.4, 659.26, 0.3, MALLET, attack=0.006, release=0.15, tau=0.18)
    tone(buf, 0.16, 0.5, 880.0, 0.3, MALLET, attack=0.006, release=0.2, tau=0.22)
    return buf


def approved(rng):
    buf = []
    for step, freq in enumerate((523.25, 659.26, 783.99)):
        length = 0.62 if step == 2 else 0.4
        tone(buf, 0.09 * step, length, freq, 0.26, MALLET, attack=0.005, release=0.2,
             tau=0.22)
    return buf


def rejected(rng):
    buf = []
    tone(buf, 0.0, 0.36, 329.63, 0.32, SOFT, attack=0.012, release=0.15, tau=0.2)
    tone(buf, 0.18, 0.5, 277.18, 0.32, SOFT, attack=0.012, release=0.25, tau=0.24)
    return buf


def turn(rng):
    buf = []
    tone(buf, 0.0, 0.95, 1046.5, 0.4, BELL, attack=0.002, release=0.3, tau=0.32)
    noise(buf, 0.0, 0.012, rng, 0.05, attack=0.0005, release=0.008, highpass=3000.0)
    return buf


def shop(rng):
    buf = []
    for start in (0.0, 0.075, 0.16, 0.235):
        start += rng.uniform(-0.01, 0.01)
        carrier = rng.uniform(2600.0, 4200.0)
        ratio = rng.choice((1.414, 2.76, 3.17))
        fm(buf, start + 0.01, 0.24, carrier, ratio, 1.6, 0.22, tau=rng.uniform(0.05, 0.08),
           index_tau=0.025)
        tone(buf, start + 0.01, 0.2, carrier * 1.51, 0.06, attack=0.001, release=0.05, tau=0.04)
        noise(buf, start + 0.01, 0.005, rng, 0.12, attack=0.0005, release=0.003,
              highpass=4000.0)
    return buf


def activation(rng):
    buf = []
    glide(buf, 0.0, 0.62, 520.0, 1900.0, 0.18, WARM, attack=0.08, release=0.3)
    fm(buf, 0.18, 0.55, 1560.0, 2.0, 1.2, 0.08, attack=0.05, release=0.3, tau=0.3,
       index_tau=0.2)
    for step in range(9):
        start = 0.1 + 0.07 * step + rng.uniform(0.0, 0.03)
        freq = 2000.0 + 260.0 * step + rng.uniform(0.0, 300.0)
        tone(buf, start, 0.16, freq, 0.03, attack=0.002, release=0.08, tau=0.05)
    noise(buf, 0.05, 0.6, rng, 0.03, attack=0.1, release=0.3, highpass=3000.0)
    return buf


def dice(rng):
    buf = []
    start = 0.01
    gap = 0.11
    amp = 1.0
    for hit in range(9):
        freq = rng.uniform(1800.0, 3600.0)
        ping(buf, start, 0.05, rng, freq, 9.0, 0.9 * amp)
        noise(buf, start, 0.008, rng, 0.25 * amp, attack=0.0005, release=0.005,
              lowpass=6000.0, highpass=900.0)
        if hit < 3:
            glide(buf, start, 0.05, 170.0, 110.0, 0.25 * amp, attack=0.001, release=0.03,
                  tau=0.015)
        start += gap * rng.uniform(0.85, 1.15)
        gap *= 0.8
        amp *= rng.uniform(0.72, 0.85)
    return buf


CUES = (
    ('level-up', 101, -6.5, level_up),
    ('rest', 202, -10.0, rest),
    ('message', 303, -8.0, message),
    ('request', 404, -8.0, request),
    ('approved', 505, -7.5, approved),
    ('rejected', 606, -8.5, rejected),
    ('turn', 707, -8.0, turn),
    ('shop', 808, -9.0, shop),
    ('activation', 909, -8.5, activation),
    ('dice', 1010, -8.0, dice),
) + GAME
