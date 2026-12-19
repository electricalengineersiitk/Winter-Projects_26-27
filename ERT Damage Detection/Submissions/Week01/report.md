# Week 1 report: least squares on a two-layer bar

## Part A: Physics

**A1.** In steady state with no sources, charge conservation gives ∇·J = 0. With insulated sides, J only has an x-component, so dJ/dx = 0 and J is constant along the bar, including across the interface. Hence J = I/A is the same in both layers.

**A2.** φ (the potential) and J are continuous at x = d; E jumps. Since J = σE and J is the same on both sides, σ1 E1 = σ2 E2, so

E2 / E1 = σ1 / σ2.

(The less conductive layer carries the larger field.)

## Part C: Fit and explain

**C1. Fit without offset** (`offset=False`): σ1 = 1.621 S/m, σ2 = 0.2833 S/m.
Residuals: `figures/residuals_2param.png`

![](figures/residuals_2param.png)

**C2. Pattern.** The residuals are clearly not random. They form a smooth arch: about −10 mV near x ≈ 0.003 m, rising to a peak of about +37 mV near the interface (x = d = 0.0361 m), then falling steadily to about −99 mV at x ≈ 0.092 m. The mean residual is +6.6 mV on the left of d and −36.9 mV on the right. The RMS is 42.6 mV, about 8.5 times noise_std (5 mV), and the residuals are mostly of one sign over long stretches. Pure noise would scatter by about ±5 mV around zero, so the model is missing something systematic.

**C3. Fit with offset** (`offset=True`): σ1 = 1.856 S/m, σ2 = 0.2739 S/m, v0 = −0.112 V, residual RMS = 4.70 mV.
Residuals: `figures/residuals_3param.png`

![](figures/residuals_3param.png)

The residuals are now scattered within about −9 to +7 mV with no visible trend, and the RMS (4.70 mV) is very close to noise_std (5.0 mV). I trust the offset model: it removes the systematic pattern and leaves residuals at the noise level. The no-offset model cannot reach the noise floor and its σ1 is biased (1.62 vs 1.86). A constant offset is plausible physically (e.g. a reference/ground voltage shift or instrument bias); the grounded end is assumed to be exactly 0 V in the model.

**C4. scikit-learn.** `LinearRegression()` on `design_matrix(..., offset=False)` gives σ1 = 1.8565, σ2 = 0.2739, which agrees with my **offset** fit (not the no-offset one). The reason is its default `fit_intercept=True`, which adds a constant column itself, so it is the 3-parameter model (its intercept is −0.1122 V = my v0). With `fit_intercept=False` it reproduces my no-offset result (σ1 = 1.6213, σ2 = 0.2833).

From the offset fit: E1 = J/σ1 = 10.77 V/m, E2 = J/σ2 = 73.01 V/m (J = 20 A/m²). Check: E2/E1 = 6.78 = σ1/σ2. ✓

## Part D: Predict, then check

Prediction: I expected the spread of the σ1 estimates to approximately double when the probe-noise standard deviation doubles. In a linear least-squares fit, parameter uncertainty scales with measurement-noise standard deviation; converting ρ1 to σ1 = 1/ρ1 is nonlinear, so a small deviation from exactly 2 is expected.

Using 500 simulated datasets (random seed 0), the sample standard deviation of σ1 was **0.0183 S/m** at noise_std = 0.005 V and **0.0346 S/m** at twice the noise (0.010 V). The ratio was **1.889**, close to but below 2. This supports the approximate-doubling prediction; the difference is consistent with finite Monte Carlo sampling and the nonlinear reciprocal conversion.

## Part E: AI use

I used an AI tool to review the implementation against the assignment docstrings, check the least-squares calculations, and help edit the explanations. I independently reran the analysis on my supplied data and retained the values produced by that run. One point I checked carefully was scikit-learn's default `fit_intercept=True`: it adds an intercept even though the supplied design matrix has no offset column, so its default result matches the three-parameter fit. I also report the simulated Part D ratio (1.889) rather than claiming the spread doubled exactly.
