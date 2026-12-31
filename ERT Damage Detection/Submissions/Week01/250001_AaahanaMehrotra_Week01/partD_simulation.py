"""Part D: Monte Carlo check of the spread of sigma1_hat.
Run ONLY after committing predictions.md.
Truth = offset fit on your data. 500 fake datasets at your probe positions.
"""
import numpy as np
from week01 import design_matrix, fit_bar, solve_lstsq

D = np.load("./250001_AaahanaMehrotra.npz")
x, v = D["x"], D["v"]
d, L = float(D["d"]), float(D["L"])
area, I, ns = float(D["area"]), float(D["current"]), float(D["noise_std"])
J = I / area
rng = np.random.default_rng(2026)

truth = fit_bar(x, v, d, L, I, area, offset=True)
A3 = design_matrix(x, d, L, J, offset=True)
theta_true = np.array([1/truth["sigma1"], 1/truth["sigma2"], truth["v0"]])
v_clean = A3 @ theta_true

def sd_sigma1(noise):
    s = []
    for _ in range(500):
        vf = v_clean + rng.normal(0, noise, size=len(x))
        s.append(fit_bar(x, vf, d, L, I, area, offset=True)["sigma1"])
    return np.std(s, ddof=1), np.mean(s)

sd1, m1 = sd_sigma1(ns)
sd2, m2 = sd_sigma1(2*ns)
print(f"noise {ns*1e3:.1f} mV: sd(sigma1) = {sd1:.5f} S/m, mean = {m1:.4f}")
print(f"noise {2*ns*1e3:.1f} mV: sd(sigma1) = {sd2:.5f} S/m, mean = {m2:.4f}")
print(f"ratio = {sd2/sd1:.3f}")
