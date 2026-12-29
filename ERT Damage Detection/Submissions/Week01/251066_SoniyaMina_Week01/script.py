"""Reproduce all Week 1 numbers and figures for 251066_SoniyaMina.

Run from the submission folder:  python analysis.py [path/to/251066_SoniyaMina.npz]
"""
import json
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from sklearn.linear_model import LinearRegression

from week01 import design_matrix, fit_bar, solve_lstsq, solve_normal

HERE = Path(__file__).resolve().parent
default = HERE / "../../../Assignments/Week01/data/251066_SoniyaMina.npz"
D = np.load(sys.argv[1] if len(sys.argv) > 1 else default)
x, v = D["x"], D["v"]
d, L, area, current, noise = (float(D[k]) for k in ("d", "L", "area", "current", "noise_std"))
J = current / area
(HERE / "figures").mkdir(exist_ok=True)


def fit(offset):
    A = design_matrix(x, d, L, J, offset)
    theta = solve_lstsq(A, v)
    assert np.allclose(theta, solve_normal(A, v))
    return fit_bar(x, v, d, L, current, area, offset), v - A @ theta


def rms(r):
    return float(np.sqrt(np.mean(r ** 2)))


def plot(r, title, name):
    plt.figure(figsize=(8, 4.5))
    plt.axhspan(-noise * 1e3, noise * 1e3, color="0.9", label="±noise std")
    plt.axhline(0, color="k", lw=0.8)
    plt.axvline(d, color="tab:red", ls="--", label="interface x = d")
    plt.plot(x, r * 1e3, "o")
    plt.xlabel("x (m)")
    plt.ylabel("residual v - v_hat (mV)")
    plt.title(title)
    plt.legend()
    plt.tight_layout()
    plt.savefig(HERE / "figures" / name, dpi=150)
    plt.close()


f2, r2 = fit(False)
f3, r3 = fit(True)
plot(r2, "Fit without offset", "residuals_2param.png")
plot(r3, "Fit with offset", "residuals_3param.png")

sk = LinearRegression().fit(design_matrix(x, d, L, J, offset=False), v)

answers = {
    "sigma1_2param": f2["sigma1"], "sigma2_2param": f2["sigma2"],
    "sigma1": f3["sigma1"], "sigma2": f3["sigma2"], "v0": f3["v0"],
    "residual_rms_3param": rms(r3),
    "sigma1_sklearn": float(1 / sk.coef_[0]), "sigma2_sklearn": float(1 / sk.coef_[1]),
    "E1": J / f3["sigma1"], "E2": J / f3["sigma2"],
}
(HERE / "answers.json").write_text(json.dumps(answers, indent=2) + "\n")
print(json.dumps(answers, indent=2))
print("sklearn intercept", sk.intercept_)
print("J", J, "noise", noise)
for name, r in (("2param", r2), ("3param", r3)):
    print(name, "rms mV", rms(r) * 1e3, "mean mV", r.mean() * 1e3)
    for xi, ri in zip(x, r):
        print(f"   {xi:.4f} {ri*1e3:8.2f}")

# Part D: Monte Carlo, taking the offset fit as the truth
A = design_matrix(x, d, L, J, offset=True)
v_true = A @ np.array([1 / f3["sigma1"], 1 / f3["sigma2"], f3["v0"]])
rng = np.random.default_rng(251066)
spread = {}
for factor in (1, 2):
    s1 = [fit_bar(x, v_true + rng.normal(0, factor * noise, x.size),
                  d, L, current, area)["sigma1"] for _ in range(500)]
    spread[factor] = np.std(s1, ddof=1)
    print(f"noise x{factor}: std(sigma1) = {spread[factor]:.5g} S/m, mean = {np.mean(s1):.5g}")
print("ratio", spread[2] / spread[1])


# Diagram: the bar, with phi, E and J from the offset fit
fig, ax = plt.subplots(4, 1, figsize=(8, 9), sharex=True,
                       gridspec_kw={"height_ratios": [1, 2.2, 1.4, 1.2]})
for left, right, color, label in ((0, d, "#cfe3f5", f"layer 1: σ1 = {f3['sigma1']:.3f} S/m"),
                                  (d, L, "#f8dcc0", f"layer 2: σ2 = {f3['sigma2']:.3f} S/m")):
    ax[0].axvspan(left, right, 0, 1, color=color)
    ax[0].text((left + right) / 2, 0.72, label, ha="center")
ax[0].annotate("", xy=(0.075, 0.3), xytext=(0.025, 0.3), arrowprops={"arrowstyle": "->", "lw": 2})
ax[0].text(0.05, 0.08, "I = 1 mA", ha="center")
ax[0].text(L, 0.3, "ground  ", ha="right")
ax[0].set_ylim(0, 1)
ax[0].set_yticks([])
ax[0].set_title("Two-layer bar (offset fit)")

xx = np.linspace(0, L, 500)
ax[1].plot(xx, design_matrix(xx, d, L, J) @ np.array([1 / f3["sigma1"], 1 / f3["sigma2"], f3["v0"]]),
           label="fitted φ(x) + v0")
ax[1].plot(x, v, "o", ms=4, label="measured v")
ax[1].set_ylabel("voltage (V)")
ax[1].legend()

E1, E2 = J / f3["sigma1"], J / f3["sigma2"]
ax[2].plot([0, d], [E1, E1], "C0", lw=2)
ax[2].plot([d, L], [E2, E2], "C0", lw=2)
ax[2].text(d / 2, E1 + 8, f"E1 = {E1:.1f}", ha="center")
ax[2].text((d + L) / 2, E2 + 8, f"E2 = {E2:.1f}", ha="center")
ax[2].set_ylim(0, E2 * 1.3)
ax[2].set_ylabel("E (V/m)")

ax[3].plot([0, L], [J, J], "C0", lw=2)
ax[3].set_ylim(0, 2 * J)
ax[3].set_ylabel("J (A/m²)")
ax[3].set_xlabel("x (m)")
for a in ax:
    a.axvline(d, color="tab:red", ls="--")
    a.set_xlim(0, L)
plt.tight_layout()
plt.savefig(HERE / "figures" / "diagram.png", dpi=150)
plt.close()
