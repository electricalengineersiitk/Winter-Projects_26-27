import numpy as np
import matplotlib.pyplot as plt

# Given parameters
N = 10
r = 0.05                # Coil radius in metres
mu0 = 4 * np.pi * 1e-7
L = 25e-6               # Self inductance in Henry

# Distance from 5 cm to 30 cm
d_cm = np.linspace(5, 30, 100)
d = d_cm / 100          # Convert cm to metres

# Calculate mutual inductance
M = (mu0 * np.pi * N**2 * r**4) / (2 * (r**2 + d**2)**1.5)

# Calculate coupling coefficient
k = M / L

# Calculate slope between 20 cm and 30 cm
d1 = 0.20
d2 = 0.30

M1 = (mu0 * np.pi * N**2 * r**4) / (2 * (r**2 + d1**2)**1.5)
M2 = (mu0 * np.pi * N**2 * r**4) / (2 * (r**2 + d2**2)**1.5)

k1 = M1 / L
k2 = M2 / L

slope = np.log(k2 / k1) / np.log(d2 / d1)

print("Coupling coefficient at 20 cm:", k1)
print("Coupling coefficient at 30 cm:", k2)
print("Slope between 20 cm and 30 cm:", slope)
# Plot on log-log axes
plt.figure(figsize=(8, 5))
plt.loglog(d_cm, k, 'b-', linewidth=2)
plt.xlabel("Distance (cm)")
plt.ylabel("Coupling coefficient (k)")
plt.title("WPT: Coupling Coefficient vs Distance - 260872")
plt.grid(True, which="both", linestyle="--")
plt.tight_layout()
plt.savefig("q5_coupling.png", dpi=300)
plt.show()
