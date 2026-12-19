"""Produces every number and figure for the Week 1 report (ID 250782_Poonam)."""
import json
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sklearn.linear_model import LinearRegression
from week01 import design_matrix, solve_lstsq, solve_normal, fit_bar

# Path to your data file; change if your folder layout differs
D = np.load("../../../Assignments/Week01/data/250782_Poonam.npz")
x, v = D["x"], D["v"]
d, L, area, current = float(D["d"]), float(D["L"]), float(D["area"]), float(D["current"])
noise_std = float(D["noise_std"])
J = current / area

# C1: no offset
A2 = design_matrix(x, d, L, J, offset=False)
fit2 = fit_bar(x, v, d, L, current, area, offset=False)
r2 = v - A2 @ solve_lstsq(A2, v)

# C3: with offset
A3 = design_matrix(x, d, L, J, offset=True)
th3 = solve_lstsq(A3, v)
fit3 = fit_bar(x, v, d, L, current, area, offset=True)
r3 = v - A3 @ th3
rms2 = float(np.sqrt(np.mean(r2**2)))
rms3 = float(np.sqrt(np.mean(r3**2)))
print("normal eq check:", solve_normal(A3, v), th3)

# C4: sklearn default (fit_intercept=True)
lr = LinearRegression().fit(A2, v)
sk1, sk2 = 1 / lr.coef_[0], 1 / lr.coef_[1]
lr0 = LinearRegression(fit_intercept=False).fit(A2, v)

E1, E2 = J / fit3["sigma1"], J / fit3["sigma2"]

print(f"2-param: s1={fit2['sigma1']:.6g} s2={fit2['sigma2']:.6g} RMS={rms2*1e3:.4f} mV")
print(f"3-param: s1={fit3['sigma1']:.6g} s2={fit3['sigma2']:.6g} v0={fit3['v0']:.6g} RMS={rms3*1e3:.4f} mV")
print(f"noise_std={noise_std*1e3} mV, N={len(x)}, x in [{x.min():.4f},{x.max():.4f}], n(x<d)={np.sum(x<d)}")
print(f"sklearn default: s1={sk1:.6g} s2={sk2:.6g} intercept={lr.intercept_:.6g}")
print(f"sklearn no intercept: s1={1/lr0.coef_[0]:.6g} s2={1/lr0.coef_[1]:.6g}")
print(f"E1={E1:.6g} E2={E2:.6g}, E2/E1={E2/E1:.4f}, s1/s2={fit3['sigma1']/fit3['sigma2']:.4f}")
# residual pattern details (no-offset fit)
o = np.argsort(x)
print("2-param residuals [mV] sorted by x:")
for xi, ri in zip(x[o], r2[o]*1e3): print(f"  {xi:.4f}  {ri:+.3f}")
print(f"mean residual (2p) layer1={r2[x<d].mean()*1e3:+.3f} layer2={r2[x>=d].mean()*1e3:+.3f} mV")
print(f"max|r| 2p={np.abs(r2).max()*1e3:.3f} 3p={np.abs(r3).max()*1e3:.3f} mV")

def resid_plot(r, title, fname):
    plt.figure(figsize=(6.5, 3.8))
    plt.axhline(0, color="k", lw=0.8)
    plt.axvline(d, color="r", ls="--", label=f"interface x = d = {d} m")
    plt.plot(x[o], r[o]*1e3, "o-", ms=5)
    plt.axhspan(-noise_std*1e3, noise_std*1e3, color="gray", alpha=0.2, label="±noise_std")
    plt.xlabel("x [m]"); plt.ylabel("residual v - v̂ [mV]"); plt.title(title)
    plt.legend(); plt.tight_layout(); plt.savefig(fname, dpi=150); plt.close()

resid_plot(r2, "Residuals, 2-parameter fit (no offset)", "figures/residuals_2param.png")
resid_plot(r3, "Residuals, 3-parameter fit (with offset v0)", "figures/residuals_3param.png")

# Part D: Monte Carlo
rng = np.random.default_rng(0)
v_true = A3 @ th3
def mc(sd, n=500):
    s = np.empty(n)
    for k in range(n):
        s[k] = fit_bar(x, v_true + rng.normal(0, sd, x.size), d, L, current, area, offset=True)["sigma1"]
    return s
s_a, s_b = mc(noise_std), mc(2 * noise_std)
print(f"MC std sigma1: noise={s_a.std(ddof=1):.6g}  2*noise={s_b.std(ddof=1):.6g}  ratio={s_b.std(ddof=1)/s_a.std(ddof=1):.4f}")
print(f"MC mean sigma1: {s_a.mean():.6g}, {s_b.mean():.6g}")
plt.figure(figsize=(6.5, 3.8))
plt.hist(s_a, 40, alpha=0.6, label=f"noise_std, std={s_a.std(ddof=1):.4g}")
plt.hist(s_b, 40, alpha=0.6, label=f"2×noise_std, std={s_b.std(ddof=1):.4g}")
plt.xlabel("σ̂1 [S/m]"); plt.ylabel("count"); plt.legend(); plt.tight_layout()
plt.savefig("figures/monte_carlo_sigma1.png", dpi=150); plt.close()

ans = {
    "sigma1_2param": fit2["sigma1"], "sigma2_2param": fit2["sigma2"],
    "sigma1": fit3["sigma1"], "sigma2": fit3["sigma2"], "v0": fit3["v0"],
    "residual_rms_3param": rms3,
    "sigma1_sklearn": float(sk1), "sigma2_sklearn": float(sk2),
    "E1": float(E1), "E2": float(E2),
}
with open("answers.json", "w") as f:
    json.dump(ans, f, indent=2)
print(json.dumps(ans, indent=2))
