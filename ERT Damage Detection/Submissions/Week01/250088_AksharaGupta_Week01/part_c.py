import json
from pathlib import Path

import numpy as np
import matplotlib.pyplot as plt
from sklearn.linear_model import LinearRegression

from week01 import design_matrix, fit_bar


HERE = Path(__file__).resolve().parent                  
ERT = HERE.parents[2]                                    
DATA = ERT / "Assignments" / "Week01" / "data" / "250088_AksharaGupta.npz"
FIG = HERE / "figures"
FIG.mkdir(exist_ok=True)

D = np.load(DATA)
x = D["x"]
v = D["v"]
d = float(D["d"])
L = float(D["L"])
area = float(D["area"])
current = float(D["current"])
noise_std = float(D["noise_std"])
J = current / area

print("Number of probes:", len(x))
print(f"d = {d} m, L = {L} m, J = {J} A/m^2, noise_std = {noise_std*1000:.3f} mV")


def predict(fit, offset):
    """Voltages the fitted model predicts at every probe."""
    rho = [1 / fit["sigma1"], 1 / fit["sigma2"]]
    if offset:
        rho.append(fit["v0"])
    return design_matrix(x, d, L, J, offset=offset) @ np.array(rho)


def residual_plot(r, title, filename):
    plt.figure(figsize=(7, 4))
    plt.plot(x * 100, r * 1000, "o")
    plt.axhline(0, color="gray", lw=0.8)
    plt.axvline(d * 100, color="red", ls="--", label=f"interface x = d = {d*100:g} cm")
    plt.xlabel("probe position x [cm]")
    plt.ylabel("residual v - v_hat [mV]")
    plt.title(title)
    plt.legend()
    plt.tight_layout()
    plt.savefig(FIG / filename, dpi=150)
    plt.close()


# ---------- C1. Fit WITHOUT offset (2 unknowns) ----------
fit2 = fit_bar(x, v, d, L, current, area, offset=False)
r2 = v - predict(fit2, offset=False)
rms2 = np.sqrt(np.mean(r2**2))
residual_plot(r2, "Residuals, 2-parameter fit (no offset)", "residuals_2param.png")

print("\nC1/C2: fit without offset")
print(f"  sigma1 = {fit2['sigma1']:.6f} S/m, sigma2 = {fit2['sigma2']:.6f} S/m")
print(f"  residual RMS = {rms2*1000:.3f} mV  (= {rms2/noise_std:.2f} x noise_std)")
print(f"  residual range: {r2.min()*1000:.3f} to {r2.max()*1000:.3f} mV")

# ---------- C3. Fit WITH offset (3 unknowns) ----------
fit3 = fit_bar(x, v, d, L, current, area, offset=True)
r3 = v - predict(fit3, offset=True)
rms3 = np.sqrt(np.mean(r3**2))
residual_plot(r3, "Residuals, 3-parameter fit (with offset v0)", "residuals_3param.png")

print("\nC3: fit with offset")
print(f"  sigma1 = {fit3['sigma1']:.6f} S/m, sigma2 = {fit3['sigma2']:.6f} S/m")
print(f"  v0 = {fit3['v0']*1000:.3f} mV")
print(f"  residual RMS = {rms3*1000:.3f} mV  (= {rms3/noise_std:.2f} x noise_std)")


X = design_matrix(x, d, L, J, offset=False)
sk = LinearRegression().fit(X, v)                       # default settings
sk_off = LinearRegression(fit_intercept=False).fit(X, v)
sigma1_sk, sigma2_sk = 1 / sk.coef_[0], 1 / sk.coef_[1]

print("\nC4: scikit-learn LinearRegression")
print(f"  default:              sigma1 = {sigma1_sk:.6f}, sigma2 = {sigma2_sk:.6f}, intercept = {sk.intercept_*1000:.3f} mV")
print(f"  fit_intercept=False:  sigma1 = {1/sk_off.coef_[0]:.6f}, sigma2 = {1/sk_off.coef_[1]:.6f}")


E1 = J / fit3["sigma1"]
E2 = J / fit3["sigma2"]
print(f"\nE1 = {E1:.6f} V/m, E2 = {E2:.6f} V/m, E2/E1 = {E2/E1:.4f}, sigma1/sigma2 = {fit3['sigma1']/fit3['sigma2']:.4f}")

answers = {
    "sigma1_2param": fit2["sigma1"],
    "sigma2_2param": fit2["sigma2"],
    "sigma1": fit3["sigma1"],
    "sigma2": fit3["sigma2"],
    "v0": fit3["v0"],
    "residual_rms_3param": float(rms3),
    "sigma1_sklearn": float(sigma1_sk),
    "sigma2_sklearn": float(sigma2_sk),
    "E1": float(E1),
    "E2": float(E2),
}
with open(HERE / "answers.json", "w") as f:
    json.dump(answers, f, indent=2)
print("\nSaved answers.json and figures/residuals_2param.png, figures/residuals_3param.png")