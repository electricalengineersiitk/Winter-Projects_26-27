
import numpy as np
import matplotlib.pyplot as plt
import json
from week01 import fit_bar, design_matrix

data = np.load("250186_AriktaSingh.npz")
x, v = data["x"], data["v"]
d, L = float(data["d"]), float(data["L"])
area, current = float(data["area"]), float(data["current"])
noise_std = float(data["noise_std"])
J = current / area

fit2 = fit_bar(x, v, d, L, current, area, offset=False)
fit3 = fit_bar(x, v, d, L, current, area, offset=True)

def predict(fit, offset):
    A = design_matrix(x, d, L, J, offset)
    theta = [1/fit["sigma1"], 1/fit["sigma2"]]
    if offset:
        theta.append(fit["v0"])
    return A @ np.array(theta)

pred2 = predict(fit2, False)
pred3 = predict(fit3, True)

r2 = (v - pred2) * 1000
r3 = (v - pred3) * 1000
rms3 = np.sqrt(np.mean((v-pred3)**2))

import os
os.makedirs("figures", exist_ok=True)

plt.figure()
plt.scatter(x, r2)
plt.axhline(0)
plt.axvline(d, linestyle="--")
plt.xlabel("Probe position x (m)")
plt.ylabel("Residual (mV)")
plt.title("Residuals without offset")
plt.savefig("figures/residuals_without_offset.png", dpi=200)
plt.close()

plt.figure()
plt.scatter(x, r3)
plt.axhline(0)
plt.axvline(d, linestyle="--")
plt.xlabel("Probe position x (m)")
plt.ylabel("Residual (mV)")
plt.title("Residuals with offset")
plt.savefig("figures/residuals_with_offset.png", dpi=200)
plt.close()

print("WITHOUT OFFSET:", fit2)
print("WITH OFFSET:", fit3)
print("Residual RMS (3 parameter):", rms3)
print("Noise standard deviation (mV):", noise_std*1000)

try:
    from sklearn.linear_model import LinearRegression
    A2 = design_matrix(x, d, L, J, offset=False)
    model = LinearRegression()
    model.fit(A2, v)
    print("SKLEARN sigma1:", 1/model.coef_[0])
    print("SKLEARN sigma2:", 1/model.coef_[1])
    print("SKLEARN intercept:", model.intercept_)
except ImportError:
    print("Scikit-learn not installed. Install with: python -m pip install scikit-learn")

E1 = J / fit3["sigma1"]
E2 = J / fit3["sigma2"]

answers = {
    "sigma1_2param": float(fit2["sigma1"]),
    "sigma2_2param": float(fit2["sigma2"]),
    "sigma1": float(fit3["sigma1"]),
    "sigma2": float(fit3["sigma2"]),
    "v0": float(fit3["v0"]),
    "residual_rms_3param": float(rms3),
    "sigma1_sklearn": None,
    "sigma2_sklearn": None,
    "E1": float(E1),
    "E2": float(E2)
}

try:
    answers["sigma1_sklearn"] = float(1/model.coef_[0])
    answers["sigma2_sklearn"] = float(1/model.coef_[1])
except (NameError, AttributeError):
    pass

with open("answers.json", "w") as f:
    json.dump(answers, f, indent=4)

print("\nanswers.json created.")
print("Figures saved in figures/.")
