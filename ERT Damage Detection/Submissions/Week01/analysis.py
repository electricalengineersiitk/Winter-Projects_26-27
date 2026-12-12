import json, numpy as np
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sklearn.linear_model import LinearRegression
from week01 import design_matrix, solve_normal, solve_lstsq, fit_bar

D = np.load("250535_Khushi.npz")
x, v = D["x"], D["v"]; d, L, area, I, ns = (float(D[k]) for k in ["d","L","area","current","noise_std"])
J = I / area

def resid_plot(offset, fname):
    A = design_matrix(x, d, L, J, offset)
    th = solve_lstsq(A, v); r = v - A @ th
    o = np.argsort(x)
    plt.figure(figsize=(6,3.5))
    plt.plot(x[o], r[o]*1e3, "o-"); plt.axhline(0, c="gray", lw=.5)
    plt.axvline(d, c="r", ls="--", label=f"x = d = {d}")
    plt.xlabel("x [m]"); plt.ylabel("residual [mV]")
    plt.title(f"Residuals, offset={offset}"); plt.legend(); plt.tight_layout()
    plt.savefig(fname, dpi=150); plt.close()
    return th, r

th2, r2 = resid_plot(False, "figures/residuals_2param.png")
th3, r3 = resid_plot(True, "figures/residuals_3param.png")
f2 = fit_bar(x, v, d, L, I, area, False); f3 = fit_bar(x, v, d, L, I, area, True)
rms2 = np.sqrt(np.mean(r2**2)); rms3 = np.sqrt(np.mean(r3**2))
# sklearn default (fit_intercept=True) on the no-offset matrix
A2 = design_matrix(x, d, L, J, False)
lr = LinearRegression().fit(A2, v)
s1sk, s2sk = 1/lr.coef_[0], 1/lr.coef_[1]
lr0 = LinearRegression(fit_intercept=False).fit(A2, v)
# normal vs lstsq agreement
A3 = design_matrix(x, d, L, J, True)
print("normal vs lstsq max diff", np.abs(solve_normal(A3, v)-solve_lstsq(A3, v)).max())
print("2param", f2, "rms mV", rms2*1e3)
print("3param", f3, "rms mV", rms3*1e3, "noise mV", ns*1e3)
print("sklearn default", s1sk, s2sk, "intercept", lr.intercept_)
print("sklearn fit_intercept=False", 1/lr0.coef_[0], 1/lr0.coef_[1])
print("resid 2p: left of d mean/right mean (mV)", r2[x<d].mean()*1e3, r2[x>d].mean()*1e3, "min/max", r2.min()*1e3, r2.max()*1e3)
print("n left/right", (x<d).sum(), (x>d).sum())
print("resid 3p min/max mV", r3.min()*1e3, r3.max()*1e3)
ans = {"sigma1_2param": f2["sigma1"], "sigma2_2param": f2["sigma2"],
       "sigma1": f3["sigma1"], "sigma2": f3["sigma2"], "v0": f3["v0"],
       "residual_rms_3param": float(rms3),
       "sigma1_sklearn": float(s1sk), "sigma2_sklearn": float(s2sk),
       "E1": float(J/f3["sigma1"]), "E2": float(J/f3["sigma2"])}
json.dump(ans, open("answers.json","w"), indent=2); print(ans)
