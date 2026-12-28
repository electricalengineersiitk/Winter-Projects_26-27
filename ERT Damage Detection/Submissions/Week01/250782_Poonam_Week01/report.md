# Week 1 report – Least squares on a two-layer composite bar
**ID:** 250782_Poonam  
All numbers come from `analysis.py` (run from this folder: `python analysis.py`).

Data: 25 probes, x from 0.0063 m to 0.0953 m, d = 0.031 m, L = 0.1 m, A = 1×10⁻⁴ m², I = 2 mA, so J = I/A = 20 A/m². noise_std = 5 mV. Only 7 of the 25 probes lie in layer 1 (x < d).

---

## Part A: Physics

**A1.** In steady state there is no charge build-up, so ∇·J = 0. The sides are insulated, so J has only an x-component and ∇·J = dJₓ/dx = 0, i.e. Jₓ is constant along the bar. It therefore has the same value I/A in both layers, regardless of their conductivities.

**A2.** At x = d:
- **φ is continuous** (a jump would mean an infinite field at the interface).
- **J is continuous** (normal component, from ∇·J = 0 / charge conservation; here it is constant everywhere).
- **E jumps**, because J = σE with the same J on both sides: σ1E1 = σ2E2, so

  **E2/E1 = σ1/σ2**.

  (A surface charge sits at the interface to produce this jump.) For my data, E2/E1 = 181.43/12.749 = 14.23 = σ1/σ2, so the voltage drops ~14× faster per metre in layer 2.

---

## Part C: Fit and explain

### C1. Fit without offset (2 parameters)
| | value |
|---|---|
| σ1 | **2.2406 S/m** |
| σ2 | **0.10857 S/m** |
| residual RMS | 59.57 mV |

![2-parameter residuals](figures/residuals_2param.png)

### C2. Residual pattern
The residuals are clearly **not random noise**:
- They form a smooth, systematic curve rather than scatter. In layer 2 they increase almost linearly with x: −46.3 mV at x = 0.0333 m, +3.9 mV at 0.0511 m, +55.5 mV at 0.0724 m, up to **+123.9 mV at x = 0.0953 m** (the probe closest to the grounded end).
- Just to the right of the interface they are strongly negative (−51.6 mV at x = 0.0288 m, −46.3 mV at 0.0333 m), and the first probe (x = 0.0063 m) is +38.9 mV. Mean residual is −22.9 mV in layer 1 and +44.9 mV in layer 2.
- Their RMS is 59.6 mV and the largest is 123.9 mV, i.e. **~12× and ~25× noise_std (5 mV)**. Almost every residual lies far outside the ±5 mV band.

The fit is being forced to φ(L) = 0, but the data near x = L is not going to zero: the residuals grow towards the grounded end, which is what you get if every reading is shifted by a constant. The fit then tilts both slopes to compensate, which also corrupts σ1.

### C3. Fit with offset v0 (3 parameters)
| | value |
|---|---|
| σ1 | **1.5688 S/m** |
| σ2 | **0.11023 S/m** |
| v0 | **0.13636 V (136.4 mV)** |
| residual RMS | **3.41 mV** |

![3-parameter residuals](figures/residuals_3param.png)

The residuals are now scattered around zero with no visible trend on either side of the interface; the largest is 7.2 mV (≈1.4·noise_std). The RMS of 3.41 mV is of the same order as noise_std = 5 mV (with 25 points and 3 parameters one expects about 5·√(22/25) ≈ 4.7 mV; mine is a little low, which is within what chance allows for 25 points, or means noise_std is slightly conservative).

**I trust the offset model.** Its residuals look like the stated noise, whereas the 2-parameter residuals are 12× too large and structured. A constant offset of 136 mV is physically reasonable (e.g. the voltmeter reference / ground not at exactly the same potential as x = L, or a contact potential). Ignoring it biased σ1 by +43 % (2.24 vs 1.57 S/m); σ2 changed only by 1.5 %, because layer 2 has many probes spread over a long length and its slope is well determined, while layer 1 has only 7 probes and the offset is absorbed mostly into ρ1.

### C4. scikit-learn
`LinearRegression()` on `design_matrix(..., offset=False)` gives σ1 = 1.5688 S/m and σ2 = 0.11023 S/m, with `intercept_` = 0.13636 V. This **agrees with my offset (3-parameter) fit**, not the 2-parameter one, even though I gave it only the two physics columns.

The reason is the default **`fit_intercept=True`**: scikit-learn adds its own constant term, which is exactly v0. With `LinearRegression(fit_intercept=False)` it reproduces the 2-parameter result (σ1 = 2.2406, σ2 = 0.10857 S/m).

### Fields (offset fit)
E1 = J/σ1 = **12.749 V/m**, E2 = J/σ2 = **181.43 V/m**.

---

## Part D: Predict, then check
**Prediction** (in `predictions.md`): the spread of σ̂1 would **double**, because ρ̂ is linear in the data and δσ1 ≈ σ1²δρ1 for small errors.

**Check:** using the offset fit as the truth, 500 synthetic datasets at my 25 probe positions (seed 0):

| noise | std of σ̂1 |
|---|---|
| noise_std = 5 mV | **0.02762 S/m** |
| 2 × noise_std = 10 mV | **0.05154 S/m** |
| ratio | **1.87** |

![Monte Carlo](figures/monte_carlo_sigma1.png)

The measured ratio is 1.87 rather than exactly 2. The linearised prediction from the covariance σ²(AᵀA)⁻¹ gives 0.02666 S/m at 5 mV and therefore 0.0533 S/m at 10 mV; both Monte Carlo values are within about 3.5 % of these. With 500 samples the standard deviation itself is only known to about 1/√(2·499) ≈ 3.2 %, so the ratio of two independent estimates carries ~4.5 % uncertainty, and 1.87 vs 2 is mostly sampling scatter (here the first estimate came out a bit high and the second a bit low). I expected any deviation to be *above* 2 because of the 1/ρ curvature; at these noise levels the relative error in ρ1 is under 4 %, so that effect is too small to see under the Monte Carlo noise. Lesson: the doubling holds, but a 500-sample standard deviation is itself a noisy number, and I should quote an uncertainty on it before reading meaning into a difference. The mean of σ̂1 (1.568, 1.573 S/m) stays at the truth 1.569 S/m, so doubling the noise widens the estimate but does not noticeably bias it.

---

## Part E: AI use
**What I used AI for.** I used Claude (Anthropic) for most of this assignment: it wrote the four functions in `week01.py`, the analysis script `analysis.py` (fits, residual plots, scikit-learn comparison, Monte Carlo), the numbers in `answers.json`, and the first draft of this report and of `predictions.md`. I checked the code by confirming that `solve_normal` and `solve_lstsq` give the same parameters on my data, and that scikit-learn with `fit_intercept=False` reproduces the 2-parameter fit.

**What it got wrong / what I had to change.**
- The first version of `analysis.py` loaded the data file from the script's own folder, which would fail when the mentors rerun it from `Submissions/Week01/250782_Poonam_Week01/`. I changed it to load `../../../Assignments/Week01/data/250782_Poonam.npz`.
- In Part D its reasoning said that, if anything, the ratio of spreads should come out slightly *above* 2 because of the 1/ρ curvature. The Monte Carlo gave 1.87, below 2. The curvature effect is too small to see at this noise level, and the gap is explained by the sampling uncertainty of a 500-sample standard deviation (≈3 % each), so the expectation of "above 2" was not supported by the result.
- Honesty note: the AI drafted the prediction in the same session in which it ran the fits, so the prediction was not formed fully independently of the code; I committed `predictions.md` first in git, before the other files.

**Hygiene.** Branch `week1/poonam-least-squares`; all files are inside `Submissions/Week01/250782_Poonam_Week01/`; no notebook is used (plain `analysis.py`), so there are no notebook outputs to clear.
