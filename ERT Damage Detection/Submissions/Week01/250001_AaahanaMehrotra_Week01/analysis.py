"""Reproduces all numbers and figures for the Week 1 report.
Run: python analysis.py  (needs week01.py, numpy, matplotlib, scikit-learn)
"""
import json
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sklearn.linear_model import LinearRegression
from week01 import design_matrix, solve_lstsq, fit_bar

DATA = "./250001_AaahanaMehrotra.npz"
D = np.load(DATA)
x, v = D["x"], D["v"]
d, L = float(D["d"]), float(D["L"])
area, I, ns = float(D["area"]), float(D["current"]), float(D["noise_std"])
J = I / area

f2 = fit_bar(x, v, d, L, I, area, offset=False)
f3 = fit_bar(x, v, d, L, I, area, offset=True)

A2 = design_matrix(x, d, L, J, offset=False)
A3 = design_matrix(x, d, L, J, offset=True)
r2 = v - A2 @ solve_lstsq(A2, v)
r3 = v - A3 @ solve_lstsq(A3, v)
rms2 = np.sqrt(np.mean(r2**2))
rms3 = np.sqrt(np.mean(r3**2))

# sklearn default: fit_intercept=True, applied to the design matrix without offset column
lr = LinearRegression().fit(A2, v)
sk = dict(sigma1=1/lr.coef_[0], sigma2=1/lr.coef_[1], v0=lr.intercept_)
lr_noint = LinearRegression(fit_intercept=False).fit(A2, v)
sk_noint = dict(sigma1=1/lr_noint.coef_[0], sigma2=1/lr_noint.coef_[1])

# residual pattern diagnostics
left, right = x < d, x >= d
pattern = dict(
    n_left=int(left.sum()), n_right=int(right.sum()),
    mean_resid2_left_mV=float(r2[left].mean()*1e3),
    mean_resid2_right_mV=float(r2[right].mean()*1e3),
    max_abs_resid2_mV=float(np.abs(r2).max()*1e3),
    sign_changes_resid2=int(np.sum(np.diff(np.sign(r2)) != 0)),
    mean_resid3_left_mV=float(r3[left].mean()*1e3),
    mean_resid3_right_mV=float(r3[right].mean()*1e3),
    max_abs_resid3_mV=float(np.abs(r3).max()*1e3),
    sign_changes_resid3=int(np.sum(np.diff(np.sign(r3)) != 0)),
)

answers = dict(
    sigma1_2param=f2["sigma1"], sigma2_2param=f2["sigma2"],
    sigma1=f3["sigma1"], sigma2=f3["sigma2"], v0=f3["v0"],
    residual_rms_3param=rms3,
    sigma1_sklearn=sk["sigma1"], sigma2_sklearn=sk["sigma2"],
    E1=J/f3["sigma1"], E2=J/f3["sigma2"],
)
with open("answers.json", "w") as fh:
    json.dump({k: float(v_) for k, v_ in answers.items()}, fh, indent=2)

summary = dict(
    noise_std=ns, rms2=rms2, rms3=rms3,
    fit2=f2, fit3=f3, sklearn_default=sk, sklearn_no_intercept=sk_noint,
    pattern=pattern, J=J,
)
with open("results_summary.json", "w") as fh:
    json.dump(summary, fh, indent=2, default=float)

# Figure 1: residuals for the no-offset fit
fig, ax = plt.subplots(figsize=(7, 4))
ax.axhline(0, color="gray", lw=0.8)
ax.axhline(ns*1e3, color="C1", ls=":", lw=1, label="+noise std")
ax.axhline(-ns*1e3, color="C1", ls=":", lw=1, label="-noise std")
ax.axvline(d, color="k", ls="--", lw=1, label="interface x = d")
ax.plot(x, r2*1e3, "o-", ms=4, label="residual (offset=False)")
ax.set_xlabel("x [m]"); ax.set_ylabel("v - v_hat [mV]")
ax.set_title("Residuals, 2-parameter fit"); ax.legend(fontsize=8)
fig.tight_layout(); fig.savefig("figures/residuals_2param.png", dpi=150)

# Figure 2: residuals for the offset fit
fig, ax = plt.subplots(figsize=(7, 4))
ax.axhline(0, color="gray", lw=0.8)
ax.axhline(ns*1e3, color="C1", ls=":", lw=1, label="+noise std")
ax.axhline(-ns*1e3, color="C1", ls=":", lw=1, label="-noise std")
ax.axvline(d, color="k", ls="--", lw=1, label="interface x = d")
ax.plot(x, r3*1e3, "o-", ms=4, color="C2", label="residual (offset=True)")
ax.set_xlabel("x [m]"); ax.set_ylabel("v - v_hat [mV]")
ax.set_title("Residuals, 3-parameter fit"); ax.legend(fontsize=8)
fig.tight_layout(); fig.savefig("figures/residuals_3param.png", dpi=150)

print(json.dumps(answers, indent=2))
print(json.dumps(summary, indent=2, default=float))
