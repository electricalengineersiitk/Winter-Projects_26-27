# Week 2 Report — ERT Dataset and Ridge Localisation

**ID:** `250333_DevashishDev`

---

## Part A: Make and Look at Your Dataset

### A2. Dataset Composition & `dv` vs `dv_clean`
In `250333_DevashishDev_week02.npz` (300 frames total, 208 readings per frame, `noise_std = 0.001`), the frame counts are:
- **Intact (`kind == 0`):** 60 frames
- **Crack-like (`kind == 1`):** 122 frames
- **Moisture-like (`kind == 2`):** 118 frames

A real ERT experiment gives you **`dv`**, because physical voltage measurements always contain measurement noise (here Gaussian noise with $\sigma = 10^{-3}$). We keep **`dv_clean`** as a simulation-only physics reference so we can study the clean boundary voltage response without noise masking it (e.g., comparing crack vs. moisture signatures in A3 and measuring how signal strength decays toward the centre in Part B), while using only noisy `dv` to train and evaluate the localisation models in Part C.

### A3. Crack-like vs Moisture-like Edge Defects (Figure 1)

![Figure 1: Intact readings v0 and clean voltage change dv_clean for edge crack-like and moisture-like defects](figures/fig1.png)

Using `i_crack = 0` (`dist = 0.686`, `r = 0.149`, `perm = 0.0289`) and `i_moist = 4` (`dist = 0.783`, `r = 0.088`, `perm = 10.40`), both curves spike only at readings near the electrodes closest to the defect while remaining near zero elsewhere, but they have **opposite signs**:
the resistive crack-like defect raises boundary voltages (**positive** spikes up to `+0.04899`, min `-0.00519`), whereas the conductive moisture-like defect lowers them (**negative** dips down to `-0.02648`, max `+0.00167`).

---

## Part B: What ERT Can See

### B2. Signal Decay with Depth and Noise Floor (Figure 2)

![Figure 2: Largest |dv_clean| vs defect distance from the centre on a log y-axis](figures/fig2.png)

From the 240 damaged frames in Figure 2:
- **Near centre (`dist < 0.3`, `n = 30`):** median `max |dv_clean| = 0.003976`
- **Near edge (`dist > 0.7`, `n = 65`):** median `max |dv_clean| = 0.052990`
- **Edge-to-centre ratio:** `13.33×`

This `13.33×` ratio is on the same order of magnitude as the lecture's "about 20 times" figure. It is somewhat smaller than 20× here because `make_dataset.py` averages over random defect radii (`0.08` to `0.25`) and conductivities (`10–100×` contrast) across broad zones (`dist < 0.3` and `dist > 0.7`), rather than placing the exact same defect at the exact centre vs right next to the rim.

- **Frames below `3 * noise_std` (`0.003`):** **18 out of 240** damaged frames (8 crack-like, 10 moisture-like).
- **Where they are:** Every single one of those 18 frames lies in the inner region of the disc, with distances ranging from `0.0653` to `0.4074` (none beyond `dist = 0.4074`).

---

## Part C: Ridge — Where Is the Defect?

Using the fixed 70/30 split of the 240 damaged frames (`168` training frames, `72` test frames, `208` unknowns per output coordinate), the test-set baseline RMS position error of always guessing `(0, 0)` is **`0.573925`** (and `0.584302` on the training split).

### C1. Features = `dv` (Figure 3)

![Figure 3: Train and test RMS position error vs lambda for raw signed features dv](figures/fig3.png)

- **Test RMS error at smallest $\lambda$ (`1e-10`):** `1.3430`
- **Best test RMS error:** `0.573930` (at $\lambda = 1.000 \times 10^2$)
- **Baseline (always guess `(0, 0)`):** `0.573925`

This model **cannot beat the baseline** (`0.573930 > 0.573925`). As shown in Figure 1, a crack-like defect and a moisture-like defect at the same $(x, y)$ position produce `dv` curves of **opposite signs**. Because the linear predictor $\hat{\mathbf{y}} = dv\,\hat{\theta}$ is odd in `dv`, flipping the sign of `dv` flips the predicted coordinates from $(x, y)$ to $(-x, -y)$. During training, crack and moisture defects in the same region pull the weights in opposite directions and cancel out, so the best ridge fit shrinks $\hat{\theta} \to 0$ and merely mimics the `(0, 0)` baseline.

### C2. Features = `|dv|` (Figure 4)

![Figure 4: Train and test RMS position error vs lambda for unsigned features |dv|](figures/fig4.png)

Taking `np.abs(dv)` removes the sign cancellation between cracks and moisture defects, cutting the test error roughly in half relative to the baseline:
- **Smallest $\lambda$ (`1e-10`):** train RMS = `1.946700e-06` (`0.0000`), test RMS = `0.6436`
- **Best $\lambda$ (`6.310e-03`):** train RMS = `0.2778`, test RMS = `0.2843`
- **Largest $\lambda$ (`1e+02`):** train RMS = `0.5829`, test RMS = `0.5729`

### C3. Reading the U-curve
**(a) Why training error is almost zero at the smallest $\lambda$:**
There are only **`168` training frames** against **`208` unknowns (features) per output coordinate** ($168 < 208$). Because the linear system has more unknowns than equations, it is underdetermined; with $\lambda = 10^{-10}$, ridge effectively drops the penalty and fits an exact interpolating solution to all 168 training rows (`train RMS = 1.9467e-06`), memorizing both the true positions and the measurement noise.

**(b) What both curves approach at the largest $\lambda$, and why:**
At $\lambda = 10^2$, the training error (`0.5829`) approaches the training `(0, 0)`-guess RMS (`0.584302`), and the test error (`0.5729`) approaches the test baseline (`0.573925`). A very large penalty $\lambda \|\theta\|^2$ dominates the data misfit term, driving $\hat{\theta} \to 0$ so every prediction $|dv|\,\hat{\theta}$ collapses toward the centre `(0, 0)`.

**(c) Overfitting vs underfitting:**
- **Left side ($\lambda < 6.310 \times 10^{-3}$):** **overfitting** — training error falls toward zero while test error climbs up to `0.6436` as the model fits the $10^{-3}$ noise.
- **Right side ($\lambda > 6.310 \times 10^{-3}$):** **underfitting** — both training and test errors rise together toward the `(0, 0)` baseline (`~0.58` / `0.57`) as heavy regularisation over-shrinks the weights.

### C4. Predict, Then Check
In [`predictions.md`](predictions.md), written before running the C4 evaluation, I predicted that at the best $\lambda$ (`6.310e-03`), the model would locate defects **near the edge (`dist > 0.6`)** more accurately than defects near the centre (`dist < 0.4`), because edge defects produce much larger boundary voltage signals (far higher SNR).

Evaluating the `best_lam = 6.310e-03` model on the 72 test frames gave the **opposite** result:
- **Near centre (`dist < 0.4`, `n = 16`):** mean position error = **`0.1929`**
- **Near edge (`dist > 0.6`, `n = 29`):** mean position error = **`0.3054`**
- **Mean distance from centre (all `72` test frames):** predictions = **`0.3773`**, true = **`0.5445`**
  - Subgroup `dist < 0.4`: mean predicted distance = `0.1088` vs mean true distance = `0.2959`
  - Subgroup `dist > 0.6`: mean predicted distance = `0.5068` vs mean true distance = `0.7229`

**Comparison & explanation:**
My prediction was wrong: defects near the centre have a substantially smaller mean position error (`0.1929`) than defects near the edge (`0.3054`). Comparing the radial distances explains why. Overall, the model's predictions are pulled inward toward the origin (`mean pred dist = 0.3773` vs `mean true dist = 0.5445`) because ridge regularisation shrinks $\hat{\theta}$ toward zero and central defects have very weak `|dv|` near the noise floor, keeping `|dv| @ theta` close to `(0, 0)`. For true central defects (`mean true dist = 0.2959`), predicting close to the origin (`mean pred dist = 0.1088`) happens to yield a small error (`0.1929`) despite poor SNR. For edge defects (`mean true dist = 0.7229`), however, that strong inward shrinkage (`mean pred dist = 0.5068`, a radial shortfall of ~`0.22`) plus the nonlinear dependence of `|dv|` on defect distance, radius, and conductivity contrast leaves a much larger position error (`0.3054`).
