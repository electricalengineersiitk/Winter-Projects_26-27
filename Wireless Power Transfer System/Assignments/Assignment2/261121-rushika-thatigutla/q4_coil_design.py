"""
Q4: How coil parameters and frequency affect Q.
Author: Rushika Thatigutla
Roll No: 261121
"""

import math

def calc_coil(N, f_hz):
    """Compute L, R (with skin effect), Q, and resonant capacitance C."""
    L = 0.6e-6 * (N ** 2)
    R = 0.03 * N * math.sqrt(f_hz / 100e3)
    w = 2.0 * math.pi * f_hz
    Q = (w * L) / R
    C = 1.0 / ((w ** 2) * L)
    return L, R, Q, C

print("=== Q4.1: Varying Turns N at f = 100 kHz ===")
print(f"{'N':>4} | {'L (uH)':>10} | {'R (ohm)':>10} | {'Q':>10} | {'C (nF)':>12}")
print("-" * 56)
for N in [5, 10, 20]:
    L, R, Q, C = calc_coil(N, 100e3)
    print(f"{N:>4} | {L*1e6:>10.2f} | {R:>10.4f} | {Q:>10.2f} | {C*1e9:>12.4f}")

print("\n=== Q4.2: Varying Frequency f at N = 10 ===")
print(f"{'f (kHz)':>7} | {'L (uH)':>10} | {'R (ohm)':>10} | {'Q':>10} | {'C (nF)':>12}")
print("-" * 60)
for f_khz in [50, 100, 200]:
    L, R, Q, C = calc_coil(10, f_khz * 1e3)
    print(f"{f_khz:>7} | {L*1e6:>10.2f} | {R:>10.4f} | {Q:>10.2f} | {C*1e9:>12.4f}")
