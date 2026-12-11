# Week 01 — Least squares on a two-layer composite bar

**Name:** Vibek Kumar  
**Roll number:** 251174  
**Dataset:** `251174_VibekKumar.npz`  
**Project:** ERT Damage Detection, EEA Winter Projects 2026–27

## Part A — Physics

**A1.** Steady-state charge conservation gives ∇·J = 0. The insulated sides and uniform cross-section reduce this to dJ/dx = 0, so J = I/A is constant in both layers.

**A2.** For ideal electrical contact, potential φ and normal current density J are continuous at x = d. The electric field E = −dφ/dx = J/σ generally jumps when conductivity changes. Thus E₂/E₁ = σ₁/σ₂; if the conductivities are equal, E is continuous too.

## Part C — Fit and explain

The dataset has 25 probes (16 in layer 1 and 9 in layer 2), L = 0.1 m, d = 0.0603 m, A = 0.0001 m², I = 0.001 A and noise standard deviation 0.005 V. Therefore J = 10 A/m². The design matrix has columns J max(d − x, 0) and J [L − max(x, d)]. The offset fit adds a column of ones. Least squares estimates resistivities and optionally the constant voltage offset by minimizing the squared voltage residuals. Conductivities are reciprocals of the fitted resistivities.

### C1. Two-parameter fit (no offset)

| Quantity | Result |
|---|---:|
| σ₁ | 1.154149030 S/m |
| σ₂ | 0.076075552 S/m |
| Residual RMS | 0.030654138 V (30.654 mV) |

![Residuals without offset](figures/residuals_2param.png)

### C2. Residual pattern

Residuals (measured minus fitted voltage) show a strong systematic pattern. In layer 1 they begin negative (−15.22 mV at x = 0.00431 m), become positive, and reach +34.89 mV at x = 0.05195 m. In layer 2 they decrease from +19.81 mV at x = 0.06387 m to −67.84 mV at the last probe (x = 0.08884 m). Seven of the nine layer-2 residuals are negative, with a layer-2 mean of −35.55 mV. The last residual is about 13.57 times the 5 mV noise scale in magnitude. The overall RMS is 6.13 times that scale. These trends suggest a missing additive baseline: the no-offset fit forces zero predicted voltage at the grounded end and compensates by changing the resistivity slopes.

### C3. Three-parameter fit (with offset)

| Quantity | Result |
|---|---:|
| σ₁ | 1.279753589 S/m |
| σ₂ | 0.073969635 S/m |
| v₀ | −0.112569586 V |
| Residual RMS | 0.003743164 V (3.743 mV) |
| E₁ = J/σ₁ | 7.814004261 V/m |
| E₂ = J/σ₂ | 135.190608766 V/m |

![Offset-fit residuals at the same scale](figures/residuals_3param.png)

![Offset-fit residuals at a finer scale](figures/residuals_3param_zoom.png)

The fitted offset is −112.57 mV. The residual RMS falls by about 87.79%, to 0.749 times the given noise standard deviation. Residuals range from −6.72 to +8.91 mV. The last probe now has a residual of +2.96 mV rather than −67.84 mV. The layer means are +0.35 and −0.63 mV, respectively. I prefer the offset model because it explains the large systematic trend and leaves scatter comparable to the specified noise. Estimating three parameters from 25 measurements also reduces the expected residual mean square to (25−3)/25 times the noise variance for independent equal-variance errors and a correct full-rank model. The residual plot alone cannot establish that the noise is Gaussian or independent. The offset represents a measurement baseline rather than a change in the physical grounding condition.

### C4. scikit-learn comparison

`LinearRegression()` on the two-column matrix yields ρ₁ ≈ 0.78140043 Ω·m, ρ₂ ≈ 13.51906088 Ω·m and intercept −0.112569586 V. The reciprocal conductivities are 1.279753589 and 0.073969635 S/m. This agrees with the three-parameter fit because the default is `fit_intercept=True`. Setting `fit_intercept=False` instead agrees with the two-parameter fit. The script checks both agreements.

## Part D — Predict, then check

The theoretical prediction is that doubling the measurement noise standard deviation should approximately double the spread of σ̂₁. For fixed full-rank design matrix M and independent equal-variance noise of standard deviation s, the least-squares coefficient covariance is s²(MᵀM)⁻¹. The linearized transformation Δσ₁ ≈ −Δρ₁/ρ₁² explains why this scaling also holds approximately for conductivity.

The offset fit, including its intercept, is used as the noise-free measurement model. At the original probe positions, 500 independent Gaussian-noise datasets are generated per noise level. Every dataset is refitted with offset, and the sample standard deviation (`ddof=1`) of the 500 estimated conductivities is computed. The generator uses seed 42 with independent successive draws for the two ensembles.

| Probe noise SD | Fits | Sample SD of σ̂₁ |
|---|---:|---:|
| 0.005 V | 500 | 0.011027836 S/m |
| 0.010 V | 500 | 0.022135037 S/m |

The observed ratio is 2.00720, approximately 0.36% above 2. This supports the theoretical prediction. Finite Monte Carlo sampling and the nonlinear reciprocal transformation explain why exact doubling need not occur. The proposed prediction was written before the dataset-specific simulation in the AI workspace; it was not verified as a prior commit in the student's fork.

## Part E — AI use and hygiene

ChatGPT drafted the explanations, implemented the starter functions, computed the dataset-specific results, generated the plots and performed the noise experiment. A previous AI-generated draft for another dataset had inferred incorrect function interfaces and JSON fields; this implementation was instead filled directly into the official starter and checked against the official answer template. The analysis was adapted to this dataset's ID and residual features. The original docstrings and signatures were retained. Local tests checked the solvers, both offset settings, synthetic exact-fit recovery and all JSON keys. The AI-assisted simulation was completed before a prediction commit in the student's GitHub fork was verified, so the submission does not establish that the student's prediction was committed before Part D was attempted. The mentor should assess this requirement accordingly. The student should review and be able to explain the work and amend this disclosure to reflect their actual participation.

## Reproducing the results

Install numpy, matplotlib and scikit-learn. Run `python analysis.py` from the submission folder in the original repository layout, or `python analysis.py /path/to/251174_VibekKumar.npz`. The script regenerates answers.json and the figures and prints the numerical results and simulation spreads. The assigned dataset is already in the repository and is not duplicated in the submission.
