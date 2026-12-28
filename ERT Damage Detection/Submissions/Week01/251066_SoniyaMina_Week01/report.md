# Week 1: least squares on a two-layer composite bar

**ID:** 251066_SoniyaMina

Data: 25 probes, d = 0.0406 m, L = 0.1 m, A = 1e-4 m², I = 1 mA (J = 10 A/m²), noise std = 5 mV.

## Part A: Physics

**A1.** In steady state charge cannot build up anywhere, so ∇·J = 0. The sides are insulated, so
the flow is one-dimensional and dJ/dx = 0. J is therefore constant along the bar, including across
the interface, and equals I/A in both layers.

**A2.** At x = d the potential φ is continuous and the normal current density J is continuous.
The field E = J/σ jumps: σ1 E1 = σ2 E2, so **E2/E1 = σ1/σ2**. With my offset fit this is
95.52 / 18.94 = 5.04.

![Two-layer bar with voltage, field and current density](figures/diagram.png)

The diagram shows both answers: the voltage has a kink but no jump at x = d, E steps from 18.9 to
95.5 V/m, and J stays at 10 A/m².

## Part C: Fit and explain

### C1. Fit without offset

σ1 = **0.5680 S/m**, σ2 = **0.10165 S/m**

![Residuals without offset](figures/residuals_2param.png)

### C2. Is it noise?

No, there is a clear pattern. The residual starts at +12.3 mV at x = 0.0027 m, falls to a minimum of
−37.7 mV at x = 0.0412 m (next to the interface, d = 0.0406 m), then rises steadily to +120.6 mV at
x = 0.0980 m. It forms a V shape with its corner near x = d, and neighbouring points follow each
other instead of scattering randomly.

The RMS residual is **52.9 mV**, about 10.6 times the noise std of 5 mV, and the largest residual is
about 24 times the noise std. The mean is +21.1 mV rather than zero. Noise alone cannot explain this.

### C3. Fit with offset

σ1 = **0.5281 S/m**, σ2 = **0.10469 S/m**, v0 = **0.1318 V**, residual RMS = **5.03 mV**

E1 = J/σ1 = 18.94 V/m, E2 = J/σ2 = 95.52 V/m

![Residuals with offset](figures/residuals_3param.png)

The RMS drops from 52.9 mV to 5.03 mV, essentially equal to the 5 mV noise std. (Allowing for the
3 fitted parameters, √(Σr²/22) = 5.36 mV.) The V shape is gone and the points scatter about zero:
17 of 25 are within ±5 mV and 24 of 25 within ±10 mV, about what Gaussian noise would give. The
largest residual is 14.7 mV at x = 0.0695 m (about 2.9 noise std).

**I trust the offset model.** The model without offset forces φ(L) = 0, but my readings are all
shifted by about 132 mV. The fit could only absorb that shift by distorting ρ1 and ρ2, which left
the V-shaped residual and changed σ1 from 0.528 to 0.568 S/m (7.5 % too high relative to the offset
fit). A constant shift could come from the voltmeter zero or the ground contact; the data alone
cannot say which.

### C4. scikit-learn

`LinearRegression()` on the two-column matrix gives σ1 = 0.5281 S/m and σ2 = 0.10469 S/m, with
`intercept_` = 0.1318 V. It agrees with the **offset** fit, because its default is
`fit_intercept=True`, which adds a constant term even though the design matrix has no column of
ones. Setting `fit_intercept=False` removes it and solves the same problem as my 2-parameter fit.

## Part D: Predict, then check

**Prediction** (from `predictions.md`): doubling the noise grows the spread of σ1 by a factor of 2,
very nearly.

**Check:** 500 fake datasets each, offset fit taken as truth, random seed 251066.

| Noise std | Standard deviation of σ1 estimate |
|---|---|
| 5 mV | 0.00265 S/m |
| 10 mV | 0.00539 S/m |

Ratio = **2.03**.

**What I learned:** the result agrees with the prediction. With 500 samples, each standard deviation
is uncertain by about 3 %, so their ratio is uncertain by about 4.5 %. The 1.6 % difference from 2 is
within that, and is not evidence of an effect from σ1 = 1/ρ1 being nonlinear. That effect is tiny
here because the spread of σ1 is only about 0.5–1 % of its value.

## AI use

**Tool:** Claude (Anthropic).

**What I used it for:** I gave Claude the assignment sheet, my data file and the starter files and
asked it to solve the assignment. It wrote the four functions in `week01.py` and `analysis.py`,
ran the fits and the Part D simulation, produced `answers.json` and the plots, and wrote the Part D
prediction and the text of this report.
