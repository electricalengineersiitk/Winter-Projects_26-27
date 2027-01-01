import math

F_REF = 100e3


def coil_metrics(n_turns: float, freq_hz: float):
    l_h = 0.6e-6 * (n_turns ** 2)
    r_ohm = 0.03 * n_turns * math.sqrt(freq_hz / F_REF)
    omega = 2 * math.pi * freq_hz
    q_factor = (omega * l_h) / r_ohm
    c_res = 1.0 / ((omega ** 2) * l_h)
    return l_h, r_ohm, q_factor, c_res


print("Part 1: f = 100 kHz")
print(f"{'N':>4} {'L(uH)':>10} {'R(ohm)':>10} {'Q':>10} {'C(nF)':>10}")
for n in (5, 10, 20):
    l_h, r_ohm, q_val, c_res = coil_metrics(n, 100e3)
    print(f"{n:4d} {l_h*1e6:10.3f} {r_ohm:10.4f} {q_val:10.2f} {c_res*1e9:10.3f}")

print("\nPart 2: N = 10")
print(f"{'f(kHz)':>8} {'L(uH)':>10} {'R(ohm)':>10} {'Q':>10} {'C(nF)':>10}")
for f_khz in (50, 100, 200):
    l_h, r_ohm, q_val, c_res = coil_metrics(10, f_khz * 1e3)
    print(f"{f_khz:8d} {l_h*1e6:10.3f} {r_ohm:10.4f} {q_val:10.2f} {c_res*1e9:10.3f}")
