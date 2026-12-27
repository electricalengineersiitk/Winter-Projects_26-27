import numpy as np
import matplotlib.pyplot as plt


N = 10
r = 0.05
mu_0 = 4 * np.pi * 1e-7
L = 25e-6


d = np.linspace(0.05, 0.30, 500)

# M and k
M = (mu_0 * np.pi * N**2 * r**4) / (2 * (r**2 + d**2)**1.5)
k = M / L


def calc_k(dist_m):
    M_val = (mu_0 * np.pi * N**2 * r**4) / (2 * (r**2 + dist_m**2)**1.5)
    return M_val, M_val / L


M_5, k_5 = calc_k(0.05)
M_10, k_10 = calc_k(0.10)
M_20, k_20 = calc_k(0.20)
M_30, k_30 = calc_k(0.30)

slope_far = (np.log10(k_30) - np.log10(k_20)) / \
    (np.log10(0.30) - np.log10(0.20))
slope_near = (np.log10(k_10) - np.log10(k_5)) / \
    (np.log10(0.10) - np.log10(0.05))

print(f"Slope (20 cm to 30 cm): {slope_far:.4f}")
print(f"Slope (5 cm to 10 cm):  {slope_near:.4f}")

# plot
plt.figure(figsize=(7.5, 5))
plt.loglog(d * 100, k, linewidth=2.2, label=r'$k(d) = M(d)/L$')
plt.scatter([5, 10, 20, 30], [k_5, k_10, k_20, k_30],
            color='#d62728', zorder=5, label='Key points')
plt.grid(True, which='both', linestyle='--', alpha=0.6)
plt.xlabel('Distance d (cm)')
plt.ylabel('Coupling Coefficient k')
plt.title('261088 — Coupling Coefficient k vs Distance d (Log-Log)')
plt.legend()
plt.tight_layout()
plt.savefig('q5_plot.png', dpi=300)
plt.show()
