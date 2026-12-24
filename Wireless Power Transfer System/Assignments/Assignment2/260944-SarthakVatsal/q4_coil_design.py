import math

def calc_coil(N, f_khz):
    f = f_khz * 1e3
    L = 0.6e-6 * (N ** 2)
    R = 0.03 * N * math.sqrt(f_khz / 100.0)
    w = 2 * math.pi * f
    X_L = w * L
    Q = X_L / R
    C = 1.0 / ((w ** 2) * L)
    return L, R, Q, C

print("--- Part 1: Varying N at f = 100 kHz ---")
print(f"{'N':<5} | {'L (uH)':<10} | {'R (Ohm)':<10} | {'Q':<10} | {'C (nF)':<10}")
print("-" * 55)
for N in (5, 10, 20):
    L, R, Q, C = calc_coil(N, 100)
    print(f"{N:<5} | {L*1e6:<10.2f} | {R:<10.4f} | {Q:<10.2f} | {C*1e9:<10.3f}")

print("\n--- Part 2: Varying f at N = 10 turns ---")
print(f"{'f (kHz)':<8} | {'L (uH)':<10} | {'R (Ohm)':<10} | {'Q':<10} | {'C (nF)':<10}")
print("-" * 58)
for f_khz in (50, 100, 200):
    L, R, Q, C = calc_coil(10, f_khz)
    print(f"{f_khz:<8} | {L*1e6:<10.2f} | {R:<10.4f} | {Q:<10.2f} | {C*1e9:<10.3f}")
