
import numpy as np
import pandas as pd

# Q4: Coil parameters and frequency dependence

def calculate_coil(N, f):
    L = 0.6e-6 * N**2
    R = 0.03 * N * np.sqrt(f / 100e3)
    Q = (2 * np.pi * f * L) / R
    C = 1 / ((2 * np.pi * f)**2 * L)

    return L, R, Q, C


# Q4.1: Different number of turns at 100 kHz
print("Q4.1: Coil parameters at 100 kHz")

data1 = []

for N in [5, 10, 20]:
    L, R, Q, C = calculate_coil(N, 100e3)
    data1.append([N, L * 1e6, R, Q, C * 1e9])

df1 = pd.DataFrame(
    data1,
    columns=["Turns", "L (uH)", "R (Ohm)", "Q", "C (nF)"]
)

print(df1.round(3).to_string(index=False))


# Q4.2: Different frequencies for 10 turns
print("\nQ4.2: Coil parameters for N = 10")

data2 = []

for f in [50e3, 100e3, 200e3]:
    L, R, Q, C = calculate_coil(10, f)
    data2.append([f / 1000, Q, C * 1e9])

df2 = pd.DataFrame(
    data2,
    columns=["Frequency (kHz)", "Q", "C (nF)"]
)

print(df2.round(3).to_string(index=False))


import numpy as np
import pandas as pd

# Q4: Coil parameters and frequency dependence

def calculate_coil(N, f):
    L = 0.6e-6 * N**2
    R = 0.03 * N * np.sqrt(f / 100e3)
    Q = (2 * np.pi * f * L) / R
    C = 1 / ((2 * np.pi * f)**2 * L)

    return L, R, Q, C


# Q4.1: Different number of turns at 100 kHz
print("Q4.1: Coil parameters at 100 kHz")

data1 = []

for N in [5, 10, 20]:
    L, R, Q, C = calculate_coil(N, 100e3)
    data1.append([N, L * 1e6, R, Q, C * 1e9])

df1 = pd.DataFrame(
    data1,
    columns=["Turns", "L (uH)", "R (Ohm)", "Q", "C (nF)"]
)

print(df1.round(3).to_string(index=False))


# Q4.2: Different frequencies for 10 turns
print("\nQ4.2: Coil parameters for N = 10")

data2 = []

for f in [50e3, 100e3, 200e3]:
    L, R, Q, C = calculate_coil(10, f)
    data2.append([f / 1000, Q, C * 1e9])

df2 = pd.DataFrame(
    data2,
    columns=["Frequency (kHz)", "Q", "C (nF)"]
)

print(df2.round(3).to_string(index=False))
