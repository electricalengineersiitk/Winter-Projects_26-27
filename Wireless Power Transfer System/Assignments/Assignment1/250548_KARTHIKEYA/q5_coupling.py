"""Q5: Coupling against axial distance | KORRA KARTHIKEYA | 250548"""
import numpy as np
import matplotlib.pyplot as plt

mu0 = 4 * np.pi * 1e-7  # H/m
N = 10
r = 0.05  # m
L = 25e-6  # H

def coupling(d):
    M = mu0 * np.pi * N**2 * r**4 / (2 * (r**2 + d**2)**1.5)
    return M, M / L

d = np.linspace(0.05, 0.30, 501)
M, k = coupling(d)
for a, b in [(0.05, 0.10), (0.20, 0.30)]:
    slope = np.log(coupling(b)[1]/coupling(a)[1])/np.log(b/a)
    print(f"Slope ({a*100:g}-{b*100:g} cm): {slope:.4f}")
plt.figure(figsize=(7, 4.1))
plt.loglog(d*100, k, label='Given approximation', linewidth=2)
points = np.array([0.05, 0.10, 0.20, 0.30])
plt.scatter(points*100, coupling(points)[1], zorder=3)
plt.xlabel('Axial distance d (cm)')
plt.ylabel('Coupling coefficient k')
plt.title('250548 | Q5: Coupling vs distance')
plt.grid(True, which='both', alpha=0.3)
plt.legend()
plt.tight_layout()
plt.savefig('q5_coupling.png', dpi=220)
plt.show()
