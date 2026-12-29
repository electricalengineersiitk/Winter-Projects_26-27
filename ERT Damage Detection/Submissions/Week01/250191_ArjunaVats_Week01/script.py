import json, numpy as np, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sklearn.linear_model import LinearRegression
from week01 import design_matrix, fit_bar, solve_lstsq, solve_normal

import os
_p = "../../../Assignments/Week01/data/250191_ArjunaVats.npz"  # path inside the repo
D = np.load(_p if os.path.exists(_p) else "250191_ArjunaVats.npz")
x, v = D["x"], D["v"]
d, L, area, I, ns = [float(D[k]) for k in ("d", "L", "area", "current", "noise_std")]
J = I / area

def resid(offset):
    f = fit_bar(x, v, d, L, I, area, offset)
    A = design_matrix(x, d, L, J, offset)
    th = np.array([1/f["sigma1"], 1/f["sigma2"]] + ([f["v0"]] if offset else []))
    return f, v - A @ th

f2, r2 = resid(False)
f3, r3 = resid(True)
rms2 = np.sqrt(np.mean(r2**2)); rms3 = np.sqrt(np.mean(r3**2))
print("2param", f2, "rms mV", rms2*1e3, "max|r| mV", abs(r2).max()*1e3)
print("3param", f3, "rms mV", rms3*1e3)
print("noise_std mV", ns*1e3, "J", J)
# normal vs lstsq check
A3 = design_matrix(x, d, L, J, True)
print("normal vs lstsq", solve_normal(A3, v), solve_lstsq(A3, v))

for name, r, rms, fn in (("C1_residuals_no_offset", r2, rms2, "figures/residuals_2param.png"),
                         ("C3_residuals_offset", r3, rms3, "figures/residuals_3param.png")):
    plt.figure(figsize=(6, 3.8))
    plt.plot(x, r*1e3, "o-")
    plt.axvline(d, color="r", ls="--", label=f"interface d = {d} m")
    plt.axhline(0, color="k", lw=.5)
    plt.xlabel("x [m]"); plt.ylabel("residual v - v_hat [mV]")
    plt.title(name.replace("_", " ")); plt.legend(); plt.tight_layout()
    plt.savefig(fn, dpi=130); plt.close()

# sklearn
A2 = design_matrix(x, d, L, J, False)
lr = LinearRegression().fit(A2, v)
s1_sk, s2_sk = 1/lr.coef_[0], 1/lr.coef_[1]
print("sklearn default", s1_sk, s2_sk, "intercept", lr.intercept_)
lr2 = LinearRegression(fit_intercept=False).fit(A2, v)
print("sklearn fit_intercept=False", 1/lr2.coef_[0], 1/lr2.coef_[1])

E1, E2 = J/f3["sigma1"], J/f3["sigma2"]
print("E1,E2", E1, E2, "E2/E1", E2/E1, "sigma1/sigma2", f3["sigma1"]/f3["sigma2"])

# residual pattern numbers
left = x < d
print("2param resid left mean mV", r2[left].mean()*1e3, "right mean mV", r2[~left].mean()*1e3)
print("2param resid range mV", r2.min()*1e3, r2.max()*1e3)
print("3param resid range mV", r3.min()*1e3, r3.max()*1e3)
print("n left/right", left.sum(), (~left).sum())

# Part D
def sim(noise, N=500, seed=0):
    rng = np.random.default_rng(seed)
    A = design_matrix(x, d, L, J, True)
    th = np.array([1/f3["sigma1"], 1/f3["sigma2"], f3["v0"]])
    vt = A @ th
    s1 = []
    for _ in range(N):
        vv = vt + rng.normal(0, noise, size=x.size)
        s1.append(fit_bar(x, vv, d, L, I, area, True)["sigma1"])
    return np.std(s1, ddof=1), np.mean(s1)
sd1, m1 = sim(ns); sd2, m2 = sim(2*ns)
print("D: std sigma1", sd1, "2x noise", sd2, "ratio", sd2/sd1, "means", m1, m2)

ans = dict(sigma1_2param=f2["sigma1"], sigma2_2param=f2["sigma2"],
           sigma1=f3["sigma1"], sigma2=f3["sigma2"], v0=f3["v0"],
           residual_rms_3param=float(rms3),
           sigma1_sklearn=float(s1_sk), sigma2_sklearn=float(s2_sk),
           E1=float(E1), E2=float(E2))
json.dump(ans, open("answers.json", "w"), indent=2)
print(json.dumps(ans, indent=2))
