import math

def coil(N, f):
    L = 0.6e-6 * N**2                      # inductance (H)
    R = 0.03 * N * math.sqrt(f / 100e3)    # resistance (ohm)
    w = 2 * math.pi * f
    Q = w * L / R                          # quality factor
    C = 1 / (w**2 * L)                     # resonant capacitor (F)
    return L, R, Q, C

def table(title, cases):
    print(title)
    print(f"{'N':>4}{'f (kHz)':>10}{'L (uH)':>10}{'R (ohm)':>10}{'Q':>10}{'C (nF)':>10}")
    for N, f in cases:
        L, R, Q, C = coil(N, f)
        print(f"{N:>4}{f/1e3:>10.0f}{L*1e6:>10.1f}{R:>10.4f}{Q:>10.2f}{C*1e9:>10.2f}")
    print()

table("Part 1: f = 100 kHz", [(N, 100e3) for N in (5, 10, 20)])
table("Part 2: N = 10", [(10, f) for f in (50e3, 100e3, 200e3)])