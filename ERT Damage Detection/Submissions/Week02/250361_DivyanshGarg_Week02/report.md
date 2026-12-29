# Week 2 Report — 250361_DivyanshGarg

## Q-A2
- Intact frames (`kind = 0`): **60**
- Crack-like frames (`kind = 1`): **121**
- Moisture-like frames (`kind = 2`): **119**
- Total: **300**

A real experiment gives **`dv`** (noisy readings, since real sensors always include measurement noise with `noise_std = 0.001`). We keep **`dv_clean`** only to study the underlying ERT physics cleanly without noise hiding weak signals.

## Q-A3
![Figure 1](figures/fig1.png)

Frames plotted: crack-like index `9` (`dist = 0.837`, `r = 0.100`, `perm = 0.0115`) and moisture-like index `1` (`dist = 0.751`, `r = 0.105`, `perm = 88.31`).

The main difference is their **sign**: the crack-like defect (lower conductivity) produces sharp **positive spikes** (up to ~`+0.05`), while the moisture-like defect (higher conductivity) produces sharp **negative dips** (down to ~`-0.038`).

## Q-B2
![Figure 2](figures/fig2.png)

- Median peak `|dv_clean|` for `dist < 0.3` (39 frames): **`0.004270`**
- Median peak `|dv_clean|` for `dist > 0.7` (34 frames): **`0.048011`**
- Ratio (edge / centre): **`11.24x`**

This is smaller than the lecture's "about 20x" because we are comparing broad radial bands across random defect sizes (`r` in `[0.08, 0.25]`) and conductivities, rather than the exact same defect at the centre versus right at the edge.

Damaged frames below `3 * noise_std` (`0.003`): **`18 / 240`**. All 18 lie in the inner region between distances **`0.108`** and **`0.428`** from the centre, where boundary current sensitivity is weakest.

## Q-C1
![Figure 3](figures/fig3.png)

- Test RMS error at smallest lambda (`1e-10`): **`1.2691`**
- Best test RMS error (`lambda = 6.31e-02`): **`0.5276`**
- Baseline (always guess `(0, 0)`): **`0.5299`**

The model cannot meaningfully beat the baseline because, as Figure 1 shows, crack-like and moisture-like defects at the same position produce opposite signs in `dv`. For a linear model `dv @ theta`, flipping the sign of `dv` flips the predicted position from `(x, y)` to `(-x, -y)`. With 121 crack-like and 119 moisture-like frames cancelling each other out, the weights shrink toward zero and predict near `(0, 0)`.

## Q-C2
![Figure 4](figures/fig4.png)

- Smallest lambda (`1e-10`): train = **`0.000002`**, test = **`0.7670`**
- Best lambda (**`1.58e-02`**): train = **`0.2773`**, test = **`0.3022`**
- Largest lambda (`1e+02`): train = **`0.5274`**, test = **`0.5292`**
- Baseline: **`0.5299`**

## Q-C3
(a) At the smallest lambda (`1e-10`), training error is almost zero (`0.000002`) because there are **168 training frames** and **208 unknowns per output** (`208 > 168`). With more unknowns than equations, the unregularized model has enough freedom to fit every training point almost exactly, including noise.

(b) At the largest lambda (`1e+02`), both curves approach the baseline **`0.5299`** (train `0.5274`, test `0.5292`), because heavy regularization squashes `theta` toward `0`, forcing every prediction to `(0, 0)`.

(c) The **left side** (`lambda < 1.58e-02`) is **overfitting** (tiny train error, high test error from chasing noise). The **right side** (`lambda > 1.58e-02`) is **underfitting** (both errors rise toward the baseline because the model is too constrained).

## Q-C4
- Test frames near centre (`dist < 0.4`): **26 frames**, mean error = **`0.2040`**
- Test frames near edge (`dist > 0.6`): **23 frames**, mean error = **`0.3403`**
- Mean distance from centre (true): **`0.5014`**
- Mean distance from centre (predicted): **`0.3152`**

**Comparison with `predictions.md`:** My prediction was **wrong**. I predicted edge defects (`dist > 0.6`) would be located more accurately because their signal is ~11.24x stronger than central defects. In reality, **central defects had a much smaller mean error (`0.2040` vs `0.3403`)**.

**Why this happened:** Ridge regularization penalizes the weight size $\|\theta\|^2$, which shrinks predictions **inward toward the origin `(0, 0)`**. You can see this directly in the mean distances: the predicted distance (`0.3152`) is substantially smaller than the true distance (`0.5014`). Because predictions are pulled toward the centre, defects that actually lie near the centre benefit from that shrinkage, while defects near the edge get dragged inward and incur a larger error.

End of report.