# Week 1 report – 250191 Arjuna Vats

Data: d = 0.0622 m, L = 0.1 m, A = 1e-4 m², I = 0.002 A (so J = I/A = 20 A/m²), noise std = 5 mV, 25 probes.
Code: `week01.py` (functions) and `script.py` (produces every number and plot below, and `answers.json`).

## Part A: Physics

**A1.** The sides are insulated and there is no source inside the bar, so ∇·J = 0. In 1D this
is dJ/dx = 0, so J is constant along x. Across the interface the current entering equals the
current leaving, hence J = I/A is the same in layer 1 and layer 2 (even though σ differs).

**A2.** φ is continuous (otherwise E would be infinite at the interface). J is also continuous
(from A1, J1 = J2). E jumps, because E = J/σ: E1 = J/σ1 and E2 = J/σ2, so
**E2/E1 = σ1/σ2**. The field is larger in the less conductive layer.

## Part C: Fit and explain

**C1 (no offset).** σ1 = 1.993 S/m, σ2 = 0.3532 S/m. Residual RMS = 21.3 mV.
Plot: `figures/residuals_2param.png`

![residuals without offset](figures/residuals_2param.png)

**C2.** It is **not** random noise; there is a clear systematic pattern. For x < d (14 probes) the
residuals are mostly negative, mean −4.0 mV, dipping to about −15.8 mV near x = 0.048 m, and
they are about −6 to −8 mV just before the interface. Right after the interface (x = 0.0786 m) they jump to
+16.5 mV and then rise steadily to about +49 to +50 mV at the far end (x = 0.095–0.097 m);
the mean for x > d is +22.8 mV. The overall RMS (21.3 mV) is about 4 times the stated noise
std (5 mV), and the largest residual (49.9 mV) is about 10 sigma. Random noise would scatter
around zero with ±5 mV and no trend, so the model is missing something systematic.

**C3 (with offset).** σ1 = 1.935 S/m, σ2 = 0.3646 S/m, v0 = 0.0555 V (55.5 mV),
residual RMS = 4.22 mV.
Plot: `figures/residuals_3param.png`

![residuals with offset](figures/residuals_3param.png)

The residuals now scatter randomly around zero (range −10.1 to +5.1 mV, no trend, no jump at d).
The RMS 4.22 mV is close to noise std = 5 mV (slightly lower, as expected because 3 parameters
were fitted from 25 points: 5·sqrt(22/25) ≈ 4.7 mV). **I trust the offset model**: its residuals
are consistent with the known noise and show no structure, while the no-offset model leaves a
pattern 4x bigger than the noise. A constant offset (e.g. a meter zero error or a reference
voltage shift) is physically plausible, and the ground at x = L is then not exactly at 0 V in the readings.
The no-offset fit's σ1, σ2 are biased by about 3% (σ1) and 3% (σ2) because they try to absorb the offset.

**C4 (scikit-learn).** `LinearRegression()` on `design_matrix(..., offset=False)` gives
σ1 = 1.9347, σ2 = 0.3646, matching my **offset (3-parameter) fit**, not the no-offset one.
The reason is the default `fit_intercept=True`: sklearn adds its own constant term
(intercept = 0.0555 V = v0). With `fit_intercept=False` it reproduces my no-offset values
(σ1 = 1.9931, σ2 = 0.3532).

**Electric fields (offset fit):** E1 = J/σ1 = 10.34 V/m, E2 = J/σ2 = 54.85 V/m
(E2/E1 = 5.31 = σ1/σ2, as predicted in A2).

## Part D: Predict, then check

**Prediction (committed beforehand in `predictions.md`):** doubling the noise doubles the
spread of σ1 (factor 2).

**Check:** truth = offset fit; 500 simulated datasets at my 25 probe positions, each refit with `fit_bar`
(offset=True), seed 0.

| noise | std of σ̂1 over 500 fits |
|---|---|
| 5 mV (noise std) | 0.01230 S/m |
| 10 mV (2×) | 0.02462 S/m |

Ratio = 2.001, matching the prediction. What I learned: least squares is linear in the data,
so the estimate's error scales exactly with noise; the tiny deviation from 2.000 comes from
using only 500 samples and from σ = 1/ρ being only approximately linear. The mean of σ̂1 (1.9348 and 1.9350) stays
near the true 1.9347, so the estimator is essentially unbiased here. The noise-doubling
effect cannot be fixed by the fit: only more or better-placed probes reduce the spread.

## Part E: AI use

I used an AI assistant (Claude) to write the first version of `week01.py`, the analysis script, and a draft of the report,
and to explain the Git submission steps. One thing to be upfront about: the AI ran the full analysis (including the Part D simulation) in one go while preparing the files, before the prediction text was written, so the prediction in `predictions.md` is my linear-least-squares reasoning, but it was not a blind prediction made before any results existed. I committed `predictions.md` as a separate first commit, as required. Something I had to check/change: the PDF
names the folder `<ID> Week01`, while the WhatsApp message uses underscores; I used
`250191_ArjunaVats_Week01` to match the group's convention. I also checked the code myself:
`solve_normal` and `solve_lstsq` give identical results, and the sklearn agreement is explained by `fit_intercept`
(not just assumed).
