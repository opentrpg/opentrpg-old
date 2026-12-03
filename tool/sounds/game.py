from voices import glide, noise, ping, tone

GEM = ((1.0, 1.0, 1.0), (2.76, 0.3, 0.5), (5.4, 0.08, 0.3))
GLASS = ((1.0, 1.0, 1.0), (2.32, 0.28, 0.6), (4.25, 0.1, 0.35))
WARM = ((1.0, 1.0, 1.0), (2.0, 0.25, 0.6), (3.0, 0.08, 0.4))
SOFT = ((1.0, 1.0, 1.0), (2.0, 0.18, 0.5), (3.0, 0.04, 0.3))
BODY = ((1.0, 1.0, 1.0), (2.0, 0.35, 0.6), (3.0, 0.15, 0.4))


def spend(rng):
    buf = []
    tone(buf, 0.0, 0.12, 2349.32, 0.3, GEM, attack=0.001, release=0.05, tau=0.025)
    noise(buf, 0.0, 0.006, rng, 0.08, attack=0.0005, release=0.004, highpass=3500.0)
    return buf


def recover(rng):
    buf = []
    glide(buf, 0.0, 0.42, 392.0, 587.33, 0.1, SOFT, attack=0.08, release=0.2)
    for step, freq in enumerate((783.99, 880.0, 1046.5, 1174.66, 1318.51)):
        tone(buf, 0.04 + 0.055 * step, 0.2, freq, 0.07, SOFT, attack=0.006, release=0.1,
             tau=0.08)
    noise(buf, 0.02, 0.38, rng, 0.015, attack=0.1, release=0.2, lowpass=4000.0,
          highpass=1500.0)
    return buf


def damage(rng):
    buf = []
    glide(buf, 0.0, 0.26, 120.0, 52.0, 0.6, BODY, attack=0.004, release=0.1, tau=0.07)
    noise(buf, 0.0, 0.09, rng, 0.35, attack=0.001, release=0.05, tau=0.025, lowpass=500.0,
          highpass=60.0)
    return buf


def heal(rng):
    buf = []
    tone(buf, 0.0, 0.34, 349.23, 0.24, WARM, attack=0.04, release=0.16, tau=0.25,
         vibrato=0.002)
    tone(buf, 0.17, 0.48, 523.25, 0.24, WARM, attack=0.04, release=0.24, tau=0.3,
         vibrato=0.002)
    noise(buf, 0.0, 0.5, rng, 0.012, attack=0.12, release=0.25, lowpass=2500.0,
          highpass=500.0)
    return buf


def down(rng):
    buf = []
    for start, amp in ((0.0, 0.55), (0.2, 0.4)):
        glide(buf, start, 0.2, 95.0, 48.0, amp, BODY, attack=0.004, release=0.08, tau=0.06)
        noise(buf, start, 0.05, rng, 0.15 * amp, attack=0.001, release=0.03, lowpass=400.0,
              highpass=50.0)
    glide(buf, 0.06, 0.72, 233.08, 155.56, 0.16, SOFT, attack=0.06, release=0.35)
    noise(buf, 0.06, 0.6, rng, 0.01, attack=0.1, release=0.3, lowpass=900.0, highpass=150.0)
    return buf


def concentration(rng):
    buf = []
    tone(buf, 0.0, 0.3, 1567.98, 0.18, GLASS, attack=0.02, release=0.08, vibrato=0.003,
         rate=7.0)
    noise(buf, 0.24, 0.03, rng, 0.12, attack=0.0005, release=0.02, tau=0.008,
          highpass=2500.0)
    for _ in range(3):
        start = 0.24 + rng.uniform(0.0, 0.04)
        ping(buf, start, 0.05, rng, rng.uniform(3800.0, 5600.0), 12.0, 0.25)
    glide(buf, 0.26, 0.24, 1396.91, 987.77, 0.1, GLASS, attack=0.004, release=0.12, tau=0.08)
    noise(buf, 0.26, 0.22, rng, 0.01, attack=0.01, release=0.1, highpass=3000.0)
    return buf


GAME = (
    ('spend', 1111, -14.0, spend),
    ('recover', 1212, -12.0, recover),
    ('damage', 1313, -11.0, damage),
    ('heal', 1414, -12.0, heal),
    ('down', 1515, -10.5, down),
    ('concentration', 1616, -13.0, concentration),
)
