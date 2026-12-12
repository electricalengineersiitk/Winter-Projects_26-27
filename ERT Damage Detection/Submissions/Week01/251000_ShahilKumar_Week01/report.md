# Week 01 — Least squares on a two-layer composite bar

**Dataset:** `251000_ShahilKumar.npz`  
**Dataset ID:** 251000_ShahilKumar  
**Project:** ERT Damage Detection, EEA Winter Projects 2026–27

## Part A — Physics

**A1.** In steady state, charge conservation gives ∇·J = 0. Since the sides are insulated and the bar has a constant cross-sectional area, current flows only along x, so dJ/dx = 0. Thus J = I/A is the same in both layers.

**A2.** The potential φ and the normal current density J are continuous at x = d (assuming ideal electrical contact with no interfacial resistance or singular source). The electric field E = −dφ/dx = J/σ generally jumps because the conductivities differ. Therefore E₂/E₁ = σ₁/σ₂. If the conductivities are equal, E is continuous too.

## Part C — Fit and explain

There are 25 probes. The dataset gives L = 0.100 m, d = 0.0613 m, A = 0.0001 m², I = 0.001 A, J = 10 A/m² and a probe noise standard deviation of 0.005 V (5 mV).

The voltage model is linear in resistivity, ρ = 1/σ. I form the two design-matrix columns J max(d − x, 0) and J [L − max(x, d)]. With an offset, a third column of ones is added. Least squares estimates the resistivities and the intercept by minimizing the sum of squared voltage residuals. I convert the first two coefficients to conductivities by taking their reciprocals. All residuals below are measured voltage minus fitted voltage.

### C1. Fit without an offset

| Quantity | Value |
|---|---:|
| σ₁ | 0.528647861 S/m |
| σ₂ | 0.288378548 S/m |
| Residual RMS | 0.019651127 V (19.651 mV) |

![Residuals without an offset](figures/residuals_2param.png)

### C2. Residual pattern

The two-parameter residuals are not consistent with purely random measurement noise. Several near the interface on the layer-1 side are negative: at x = 0.05854 m the residual is −15.67 mV (3.13 times the supplied noise standard deviation). In layer 2, all seven measured residuals are positive. They grow toward the grounded end, reaching +55.04 mV at x = 0.09047 m and +67.14 mV at x = 0.09377 m. The latter is about 13.43 times the noise standard deviation. The mean residual in layer 2 is +26.40 mV, and the overall RMS of 19.65 mV is 3.93 times the specified 5 mV noise scale.

These systematic residuals indicate a missing term in the model, rather than simply larger random noise. The no-offset model is forced to have zero voltage at x = L and adjusts the fitted slopes to compensate for a nonzero measurement baseline.

### C3. Fit with an offset

| Quantity | Value |
|---|---:|
| σ₁ | 0.522035200 S/m |
| σ₂ | 0.308148121 S/m |
| v₀ | 0.075823729 V (75.824 mV) |
| Residual RMS | 0.004603353 V (4.603 mV) |
| E₁ = J/σ₁ | 19.155796407 V/m |
| E₂ = J/σ₂ | 32.451925963 V/m |

![Residuals with an offset, same scale as C1](figures/residuals_3param.png)

![Residuals with an offset, zoomed to the noise scale](figures/residuals_3param_zoom.png)

The residual RMS falls from 19.651 to 4.603 mV, approximately a 76.6% reduction. The new residuals range from −8.91 to +9.40 mV and the earlier systematic increase near the grounded end is no longer apparent. Their RMS is 0.921 times the specified 5 mV noise standard deviation. It is reasonable for the fitted residual RMS to be slightly lower than the noise standard deviation, because three parameters have been estimated using the same observations. For independent equal-variance noise, the expected residual mean square is (25 − 3)/25 times the noise variance when the model is correct.

I trust the three-parameter fit more because the added constant accounts for the apparent measurement baseline, the residuals are much closer to the independently supplied noise level, and the systematic position-dependent pattern is substantially removed. This does not mean that the physical ground potential is nonzero; v₀ is an additive offset in the measured voltage model. The residual plot supports the offset model but does not prove that every remaining residual is independent Gaussian noise.

### C4. scikit-learn comparison

Using `LinearRegression()` on the two-column design matrix gives coefficients ρ₁ = 1.915579641 Ω·m and ρ₂ = 3.245192596 Ω·m, with `intercept_` = 0.075823729 V. Their reciprocals are σ₁ = 0.522035200 S/m and σ₂ = 0.308148121 S/m. Thus the default scikit-learn fit agrees with the three-parameter fit, up to floating-point rounding, because `fit_intercept=True` by default. With `fit_intercept=False`, the results instead agree with the two-parameter fit.

## Part D — Predict, then check

The proposed prediction in `predictions.md` is that doubling probe noise will approximately double the spread (standard deviation) of the conductivity estimate σ̂₁. The least-squares estimate of resistivity is linear in the measured voltages, and σ̂₁ is approximately linear in the resistivity error for small errors about the fitted value.

I use the three-parameter fitted voltage at each of the 25 original probe positions as the noise-free measurement model, including v₀. I generate 500 independent datasets with zero-mean Gaussian noise at each of the two noise scales, fit all 1,000 datasets with the offset included, convert the first resistivity coefficient to σ̂₁, and compute the sample standard deviation using `ddof=1`. The reproducible random generator is `np.random.default_rng(42)`; the two sets use successive independent draws.

| Probe noise SD | Number of fits | Sample SD of σ̂₁ |
|---|---:|---:|
| 0.005 V | 500 | 0.001460443 S/m |
| 0.010 V | 500 | 0.002995617 S/m |

Observed ratio = 0.002995617 / 0.001460443 ≈ 2.05117. This is about 2.56% above the predicted ratio of 2. The result supports the prediction. The finite sample of 500 simulations causes sampling variation, and conductivity is the reciprocal of resistivity, so the scaling need not be exact. For fixed design matrix M, the covariance of the fitted resistivity/offset vector is s²(MᵀM)⁻¹ under independent equal-variance noise; doubling s therefore doubles its component standard deviations. The first-order relation Δσ₁ ≈ −Δρ₁/ρ₁² explains why the result is approximately the same for conductivity.

## Part E — AI use and hygiene

ChatGPT was used to help derive the model, draft Python implementations and explanations, compute the least-squares estimates, generate residual plots and design the reproducible noise experiment. One limitation of the AI draft was that the original GitHub starter and JSON template were unavailable: its proposed function interfaces and answer keys are therefore not verified against the official files. Before submitting, I need to reconcile these with the official templates, rerun the code and verify the results. I also need to review the prediction and personally commit it to my fork before proceeding with the Part D solution. The draft workspace recorded the proposed prediction before the simulation code was written; this does not replace my own repository commit.

## Reproducing the results

Install `numpy`, `matplotlib` and `scikit-learn`. From this submission folder run `python run_analysis.py` (the default data path assumes the official repository layout), or pass the exact dataset path as the first argument. The script prints the two noise-experiment standard deviations and least-squares results, and regenerates the residual figures and `answers.json` using the draft key mapping. Check that mapping against the official template before submission.
