
from pathlib import Path

import numpy as np
import matplotlib.pyplot as plt

from week01 import design_matrix, fit_bar

HERE = Path(__file__).resolve().parent
DATA = HERE.parents[2] / "Assignments" / "Week01" / "data" / "250088_AksharaGupta.npz"
D = np.load(DATA)
x, v = D["x"], D["v"]
d, L = float(D["d"]), float(D["L"])
area, current = float(D["area"]), float(D["current"])
noise_std = float(D["noise_std"])
J = current / area


truth = fit_bar(x, v, d, L, current, area, offset=True)
theta_true = np.array([1 / truth["sigma1"], 1 / truth["sigma2"], truth["v0"]])
v_true = design_matrix(x, d, L, J, offset=True) @ theta_true
print(f"Truth: sigma1 = {truth['sigma1']:.6f} S/m, sigma2 = {truth['sigma2']:.6f} S/m, v0 = {truth['v0']*1000:.3f} mV")


rng = np.random.default_rng(0)        
N = 500


def simulate(noise_level):
    sigma1_values = []
    for _ in range(N):
        v_fake = v_true + rng.normal(0, noise_level, size=x.size)
        fit = fit_bar(x, v_fake, d, L, current, area, offset=True)
        sigma1_values.append(fit["sigma1"])
    return np.array(sigma1_values)


s1_noise = simulate(noise_std)
s1_double = simulate(2 * noise_std)

std1 = np.std(s1_noise)
std2 = np.std(s1_double)

print(f"\nnoise_std     = {noise_std*1000:.1f} mV -> std of sigma1 = {std1:.6f} S/m")
print(f"2 x noise_std = {2*noise_std*1000:.1f} mV -> std of sigma1 = {std2:.6f} S/m")
print(f"Ratio (2x noise / 1x noise) = {std2/std1:.3f}")
print(f"Mean sigma1: {s1_noise.mean():.6f} (1x noise), {s1_double.mean():.6f} (2x noise)")


plt.figure(figsize=(7, 4))
bins = np.linspace(min(s1_double), max(s1_double), 40)
plt.hist(s1_double, bins=bins, alpha=0.6, label=f"2 x noise: std = {std2:.4f}")
plt.hist(s1_noise, bins=bins, alpha=0.6, label=f"1 x noise: std = {std1:.4f}")
plt.axvline(truth["sigma1"], color="k", ls="--", label="true sigma1 (offset fit)")
plt.xlabel("fitted sigma1 [S/m]")
plt.ylabel("count (out of 500)")
plt.title("Spread of fitted sigma1 over 500 simulated datasets")
plt.legend()
plt.tight_layout()
plt.savefig(HERE / "figures" / "partD_sigma1_spread.png", dpi=150)
print("\nSaved figures/partD_sigma1_spread.png")


noise_draws = rng.normal(0, noise_std, size=(N, x.size))
same_1x = [fit_bar(x, v_true + e, d, L, current, area)["sigma1"] for e in noise_draws]
same_2x = [fit_bar(x, v_true + 2 * e, d, L, current, area)["sigma1"] for e in noise_draws]
print(f"\nExtra check (same noise draws): std 1x = {np.std(same_1x):.6f}, "
      f"std 2x = {np.std(same_2x):.6f}, ratio = {np.std(same_2x)/np.std(same_1x):.4f}")