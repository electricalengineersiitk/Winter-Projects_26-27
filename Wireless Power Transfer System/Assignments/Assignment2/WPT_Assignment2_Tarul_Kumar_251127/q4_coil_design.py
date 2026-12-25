import math

def compute_coil_params(N, f_hz):
    L = 0.6e-6 * (N ** 2)                         # Inductance in Henries
    R = 0.03 * N * math.sqrt(f_hz / 100e3)        # Resistance in Ohms (skin effect)
    omega = 2 * math.pi * f_hz
    Q = (omega * L) / R                           # Quality factor
    C = 1.0 / ((omega ** 2) * L)                  # Resonant capacitance in Farads
    return L, R, Q, C

print("=== Part 1: Effect of Number of Turns N at f = 100 kHz ===")
print(f"{'N':>4} | {'L (uH)':>10} | {'R (Ohm)':>10} | {'Q':>10} | {'C (nF)':>10}")
print("-" * 55)
for N in [5, 10, 20]:
    L, R, Q, C = compute_coil_params(N, 100e3)
    print(f"{N:>4} | {L*1e6:>10.2f} | {R:>10.4f} | {Q:>10.2f} | {C*1e9:>10.2f}")

print("\n=== Part 2: Effect of Frequency f at N = 10 turns ===")
print(f"{'f (kHz)':>7} | {'L (uH)':>10} | {'R (Ohm)':>10} | {'Q':>10} | {'C (nF)':>10}")
print("-" * 58)
for f_khz in [50, 100, 200]:
    L, R, Q, C = compute_coil_params(10, f_khz * 1e3)
    print(f"{f_khz:>7} | {L*1e6:>10.2f} | {R:>10.4f} | {Q:>10.2f} | {C*1e9:>10.2f}")
