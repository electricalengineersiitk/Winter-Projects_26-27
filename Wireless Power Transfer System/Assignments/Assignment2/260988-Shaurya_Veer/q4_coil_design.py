import numpy as np

f = 100e3
for N in [5, 10, 20]:
    L = 0.6e-6 * N * N
    R = 0.03 * N * np.sqrt(f / 100e3)
    Q = (2 * np.pi * f * L) / R
    C = 1 / ((2 * np.pi * f)**2 * L)
    print(f"N={N:2d}  L={L*1e6:6.2f} uH  R={R:4.2f} Ohm  Q={Q:6.2f}  C={C*1e9:6.2f} nF")


N = 10
L = 0.6e-6 * N**2
for f in [50e3, 100e3, 200e3]:
    R = 0.03 * N * np.sqrt(f / 100e3)
    Q = (2 * np.pi * f * L) / R
    C = 1 / ((2 * np.pi * f)**2 * L)
    print(f"f={f/1e3:3.0f} kHz  L={L*1e6:6.2f} uH  R={R:6.2f} Ohm  Q={Q:6.2f}  C={C*1e9:6.2f} nF")
