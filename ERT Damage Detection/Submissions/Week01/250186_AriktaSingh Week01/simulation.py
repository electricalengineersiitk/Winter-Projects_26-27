
import numpy as np
from week01 import fit_bar, design_matrix

data = np.load("250186_AriktaSingh.npz")

x, v = data["x"], data["v"]
d, L = float(data["d"]), float(data["L"])
area = float(data["area"])
current = float(data["current"])
noise = float(data["noise_std"])

J = current / area

# Use the fitted model as the underlying true signal
fit = fit_bar(x, v, d, L, current, area, offset=True)
A = design_matrix(x, d, L, J, offset=True)

theta = np.array([
    1 / fit["sigma1"],
    1 / fit["sigma2"],
    fit["v0"]
])

v_true = A @ theta

rng = np.random.default_rng(42)
normal, doubled = [], []

for i in range(500):
    v1 = v_true + rng.normal(0, noise, len(x))
    v2 = v_true + rng.normal(0, 2 * noise, len(x))

    normal.append(fit_bar(x, v1, d, L, current, area)["sigma1"])
    doubled.append(fit_bar(x, v2, d, L, current, area)["sigma1"])

s1 = np.std(normal, ddof=1)
s2 = np.std(doubled, ddof=1)

print("Simulations completed: 500")
print("Original noise SD:", s1)
print("Double noise SD:", s2)
print("Ratio:", s2 / s1)
