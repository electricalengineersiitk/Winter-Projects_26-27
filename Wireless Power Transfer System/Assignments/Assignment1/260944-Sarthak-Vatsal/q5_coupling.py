import numpy as np
import matplotlib.pyplot as plt

mu0 = 4 * np.pi * 1e-7
N = 10
r = 0.05
L = 25e-6

d = np.linspace(0.05, 0.30, 500)
M = (mu0 * np.pi * (N**2) * (r**4)) / (2 * ((r**2 + d**2)**1.5))
k = M / L

plt.figure(figsize=(7, 5))
plt.loglog(d * 100, k, linewidth=2, label=r'$k(d) = M(d)/L$')
plt.grid(True, which="both", ls="--", alpha=0.6)
plt.xlabel('Separation Distance d (cm)')
plt.ylabel('Coupling Coefficient k')
plt.title('Coupling Coefficient vs. Distance (Roll No: 260944)')
plt.legend()
plt.tight_layout()
plt.savefig('q5_coupling_plot.png', dpi=300)
plt.show()
