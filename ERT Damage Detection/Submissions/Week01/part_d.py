"""Part D check. Run ONLY after predictions.md is committed."""
import numpy as np
from week01 import design_matrix, fit_bar
D = np.load("250535_Khushi.npz")
x, v = D["x"], D["v"]; d, L, area, I, ns = (float(D[k]) for k in ["d","L","area","current","noise_std"])
truth = fit_bar(x, v, d, L, I, area, True)
J = I/area
v_true = design_matrix(x, d, L, J, True) @ np.array([1/truth["sigma1"], 1/truth["sigma2"], truth["v0"]])
rng = np.random.default_rng(0)
def spread(noise, n=500):
    s = [fit_bar(x, v_true + rng.normal(0, noise, x.size), d, L, I, area, True)["sigma1"] for _ in range(n)]
    return np.std(s, ddof=1)
s1, s2 = spread(ns), spread(2*ns)
print(f"std(sigma1) at noise_std : {s1:.4f}\nstd(sigma1) at 2*noise_std: {s2:.4f}\nratio: {s2/s1:.3f}")
