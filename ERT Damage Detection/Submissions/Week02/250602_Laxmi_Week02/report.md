# Week 2: ERT damage detection

ID: 250602_Laxmi

## Q-A2

In my file (`250602_Laxmi_week02.npz`), out of 300 frames total, 60 are intact, 129 are crack-like, and 111 are moisture-like.

In a real experiment I would only get `dv`, because real readings always have measurement noise added on top. I keep `dv_clean` here so I can see the true voltage change caused by the defect alone and compare its size against the noise floor (`noise_std = 0.001`).

## Q-A3

![Figure 1](figures/fig1.png)

Looking at my two outer frames (`dist > 0.6`), crack-like frame 14 (`dist = 0.789`) spikes positively up to `+0.05844` (dipping only slightly to `-0.00369`), whereas moisture-like frame 2 (`dist = 0.798`) spikes negatively down to `-0.05679` (rising only to `+0.00596`).
The main difference is this opposite sign: a low-conductivity crack increases the voltage difference while a high-conductivity moisture patch decreases it, and the spikes appear at different reading numbers because the two defects are at different angles.

## Q-B2

![Figure 2](figures/fig2.png)

In my Figure 2, for defects closer than 0.3 to the centre (35 frames), the median of the largest `|dv_clean|` is `0.003707`. For defects farther than 0.7 (44 frames), the median jumps to `0.051360`. The ratio is `13.86`, which is close to the "about 20 times" mentioned in lecture, just slightly lower for the random defect sizes and positions in my dataset.

Out of my 240 damaged frames, 18 stay below `3 * noise_std` (`0.003`). All 18 of them are near the centre of the disc, at distances from `0.087` to `0.429` (15 are within `0.3`, one is at `0.332`, and two are just past `0.4` at `0.406` and `0.429`).

## Q-C1

![Figure 3](figures/fig3.png)

Using `dv` as features, my test RMS position error at the smallest `lambda` (`1e-10`) is `1.565497`. The best test error across the whole sweep is `0.554093` (at `lambda = 0.630957`, shown as `6e-01`), which is basically the same as the always-guess-centre baseline (`0.556045`).

From Figure 1, I can see why a linear model on `dv` fails to beat the baseline. A crack and a moisture defect at the same `(x, y)` spot produce `dv` signals with opposite signs. Since `dv @ theta` is linear, flipping `dv` to `-dv` forces the model to predict `(-x, -y)` even though the defect did not move. Because my dataset has roughly equal numbers of cracks (129) and moisture defects (111), those opposite pulls cancel out and the fit collapses toward `(0, 0)`.

## Q-C2

![Figure 4](figures/fig4.png)

Using `|dv|` instead of `dv`, I got:
- At the smallest `lambda` (`1e-10`): train RMS error = `0.000002`, test RMS error = `1.097313`.
- At the best `lambda` (`0.0158489`, marked `2e-02`): train RMS error = `0.285082`, test RMS error = `0.293372`.
- At the largest `lambda` (`100`): train RMS error = `0.554011`, test RMS error = `0.555020`.

Taking `|dv|` removes the sign flip between cracks and moisture, bringing my best test error down to `0.293372`, almost half of the `0.556045` baseline.

## Q-C3

(a) At `lambda = 1e-10`, my training error is almost zero (`0.000002`) because I only have 168 training frames for 208 unknowns per output (`x` and `y`). With more unknowns than training examples and almost no penalty, the solver fits the training points (noise included) nearly exactly.

(b) At `lambda = 100`, my train error (`0.554011`) and test error (`0.555020`) both approach the always-guess-`(0, 0)` baseline errors (`0.555106` on train and `0.556045` on test). Such a large `lambda` dominates `A^T A + lambda I` and shrinks all weights in `theta` toward zero, so every predicted position pulls toward `(0, 0)`.

(c) The left side of my curve (`lambda < 0.0158489`, down to `1e-10`) is overfitting, since train error drops to `0.000002` while test error shoots up to `1.097313`. The right side (`lambda > 0.0158489`, up to `100`) is underfitting, because heavy regularization shrinks the weights too much and loses the position signal, pushing both curves back toward `0.555`.

## Q-C4

Before running the C4 cell, I wrote in `predictions.md` that my model would locate defects near the edge (`distance > 0.6`) more accurately than defects near the centre (`distance < 0.4`), because outer defects produce stronger voltage changes above the `0.001` noise level.

Running at `best_lam` (`0.0158489`) gave the opposite result:
- Near the centre (`distance < 0.4`, 22 test frames): mean position error = `0.158945` (mean true radius `0.266505`, mean predicted radius `0.108760`).
- Near the edge (`distance > 0.6`, 33 test frames): mean position error = `0.314091` (mean true radius `0.682596`, mean predicted radius `0.503499`).

My prediction was wrong: defects near the edge had roughly twice the mean error of defects near the centre (`0.314091` vs `0.158945`). Looking at all 72 test frames, the mean true distance from the centre is `0.521430`, while the mean distance of my predictions is only `0.339714`. Ridge regularization shrinks predictions inward toward `(0, 0)` (and `|dv|` is nonlinear in position, so a linear model struggles to recover exact outer coordinates). Because my predictions are pulled inward toward the origin, they stay fairly close to central defects by default, whereas for outer defects that inward shrinkage (plus any angle error) leaves a much larger distance miss.

End of report.
