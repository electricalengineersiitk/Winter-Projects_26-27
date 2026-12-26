"""Q4: effect of turns and frequency on Q.
Harsha Vardhan Korabandi | Roll no. 250548
Run: python q4_coil_design.py
"""
from math import pi, sqrt


def coil(N, f):
    L = 0.6e-6 * N**2                  # H
    R = 0.03 * N * sqrt(f / 100e3)     # ohm
    omega = 2 * pi * f
    Q = omega * L / R
    C = 1 / (omega**2 * L)            # F
    return L, R, Q, C


print("Q4 | Roll no. 250548")
print("Part 1: f = 100 kHz")
print(f"{'N':>4} {'L (uH)':>12} {'R (ohm)':>12} {'Q':>12} {'C (nF)':>12}")
for N in (5, 10, 20):
    L, R, Q, C = coil(N, 100e3)
    print(f"{N:4d} {L*1e6:12.3f} {R:12.3f} {Q:12.3f} {C*1e9:12.3f}")

print("\nPart 2: N = 10")
print(f"{'f (kHz)':>8} {'L (uH)':>12} {'R (ohm)':>12} {'Q':>12} {'C (nF)':>12}")
for f in (50e3, 100e3, 200e3):
    L, R, Q, C = coil(10, f)
    print(f"{f/1e3:8.0f} {L*1e6:12.3f} {R:12.3f} {Q:12.3f} {C*1e9:12.3f}")
