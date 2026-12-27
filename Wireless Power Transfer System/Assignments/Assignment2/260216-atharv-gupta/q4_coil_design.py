import numpy as np
import pandas as pd

# Q4
# part 1
def eqns(N, f):
    L = 0.6e-6 * (N ** 2)
    R = 0.03 * N * np.sqrt(f / 100e3)
    w = 2 * np.pi * f
    Q = (w * L) / R
    C = 1.0 / ((w ** 2) * L)
    return L, R, Q, C

f = 100e3
rows = []
for N in [5, 10, 20]:
    L, R, Q, C = eqns(N, f)
    rows.append({'N': N, 'L_uH': L * 1e6, 'R_ohm': R, 'Q': Q, 'C_nF': C * 1e9})

df = pd.DataFrame(rows)
print(df)

# part 2
N = 10
rows = []
for f in [50e3, 100e3, 200e3]:
    L, R, Q, C = eqns(N, f)
    rows.append({'f_kHz': f / 1e3, 'Q': Q, 'C_nF': C * 1e9})

df = pd.DataFrame(rows)
print(df)
