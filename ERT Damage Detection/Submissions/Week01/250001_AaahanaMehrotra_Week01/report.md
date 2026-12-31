# Week 1 report: two-layer composite bar
250001_AaahanaMehrotra

## Part A: Physics

**A1.** The bar is one-dimensional, the sides are insulated, and the steady state has no
charge build-up. So ∇·J = 0 and J depends only on x. Integrating over a slice of the bar
gives J·A = I everywhere, so J = I/A is the same in both layers.

**A2.** At the interface x = d, the potential φ is continuous and so is the current density J.
The field E jumps. Since E = J/σ, E2/E1 = σ1/σ2.

## Part C: Fit and explain

**C1. Two-parameter fit (offset = False).**
σ1 = 0.785 S/m and σ2 = 0.242 S/m. Residuals are shown below.

![Residuals for the two-parameter fit](figures/residuals_2param.png)

**C2. Residual pattern.**
The residuals are not random. They form a V shape with its minimum at the interface. At
x = d the residual is about −57 mV. Between x ≈ 0.01 m and x ≈ 0.016 m they are
within about ±10 mV. Past the interface they climb steadily, reaching about +120 mV at
x ≈ 0.089 m. The mean residual is −7.7 mV for the nine probes left of d and +33.5 mV for the
sixteen probes right of d. The residuals change sign only twice in 25 probes, while
random noise would change sign about half the time. The largest residual, 120 mV, is
24 times the noise std of 5 mV. Systematic structure of this size cannot come from probe noise.

**C3. Three-parameter fit (offset = True).**
σ1 = 0.727 S/m, σ2 = 0.252 S/m and v0 = 0.143 V. The residual RMS is 5.8 mV against a noise
std of 5.0 mV. Residuals are shown below.

![Residuals for the three-parameter fit](figures/residuals_3param.png)

They lie within about
±13 mV and change sign 15 times in 24 steps, which looks like random scatter. The
residual RMS is close to the noise std. The offset model fits the data at the noise level
and I trust it. The 2-parameter model leaves a residual RMS of 52 mV, roughly ten times
the noise, so it is clearly missing a term. The offset v0 = 0.143 V shows that the data do not
start from zero at the grounded end. The model assumed v(L) = 0, and the data say otherwise.

**C4. scikit-learn.**
`LinearRegression()` with default settings gives σ1 = 0.727 S/m and σ2 = 0.252 S/m, and
intercept 0.143 V. These match the offset fit. The reason is `fit_intercept=True`, the
default. It adds a constant term, which plays the role of v0. Passing
`fit_intercept=False` reproduces the no-offset fit exactly (σ1 = 0.785 S/m).

**Fields from the offset fit.** J = I/A = 20 A/m². E1 = J/σ1 = 27.5 V/m and E2 = J/σ2 = 79.3 V/m.

## Part D: Predict, then check

Results: sd(σ1) at noise 5 mV = 0.00285 S/m. sd(σ1) at noise 10 mV = 0.00559 S/m. Ratio = 1.96.

Comparison with prediction: The standard deviation at noise 10mV is nearly twice the standard deviation at noise 5mV even though the mean value is similar.

## Part E: AI use and hygiene
After reading through and understanding the ibjective of the assignment, I used AI to generate the code scripts.
I used AI for making my report more readable, easy to understand and calculations of the necessary values that would make the report more comprehensive and detailed.
Exact values were more accurately observed from the graph and used in the calculations by the AI models.