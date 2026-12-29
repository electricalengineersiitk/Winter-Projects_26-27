# Week 2 — Report (ID 251088_Sukhwinder)

## Q-A2

60 intact, 117 crack-like, 123 moisture-like (300 frames). A real experiment would only give you the noisy `dv`; `dv_clean` is the noise-free simulation output. We keep `dv_clean` because it is the ground truth that lets us study the physics (how big the signal is, before noise hides it) separately from the noise.

## Q-A3

![fig1](figures/fig1.png)

Figure 1 uses frame 26 (crack-like, distance 0.703) and frame 0 (moisture-like, distance 0.692).

Main difference: the crack-like curve is almost entirely positive (max +0.041, min -0.003), while the moisture-like curve is almost entirely negative (min -0.081, max +0.009).

Reason: a crack conducts worse than the background, so the voltages rise; moisture conducts better, so they drop.

## Q-B1

![fig2](figures/fig2.png)

## Q-B2

Median of the largest |dv_clean|: 4.49e-03 for defects with distance < 0.3 (n = 32) and 4.69e-02 for distance > 0.7 (n = 50). Ratio = **10.4**, i.e. about 10x, roughly half the "about 20 times" from the lecture (this is likely because our defects have a range of sizes and contrasts, so the exact figure differs). 23 damaged frames stay below 3 x noise_std; all of them are close to the centre (distances 0.05 to 0.47, all < 0.5), a mix of both kinds. Central defects are the ones noise can hide.

## Q-C1

![fig3](figures/fig3.png)

Baseline (always guess (0,0)), RMS on test frames: **0.568**.

Features = dv. Test error at smallest lambda: 1.419; best test error: 0.5625 (lambda ~ 0.16); baseline 0.568. The model can barely beat the baseline (0.5625 vs 0.568). A crack and a moisture defect at the same spot give dv of opposite sign (Fig. 1), while the position is the same, so position is not a linear function of dv: a linear model would have to map +pattern and -pattern to the same (x, y), which it can only do by predicting about the average, (0, 0).

## Q-C2

![fig4](figures/fig4.png)

Features = |dv| (removes the sign, so crack and moisture look alike):

| lambda | value | train RMS | test RMS |
|---|---|---|---|
| smallest | 1e-10 | 0.0000 | 0.787 |
| best | 6.3e-03 | 0.259 | 0.277 |
| largest | 1e+02 | 0.552 | 0.567 |

## Q-C3

(a) There are 168 training frames but 208 unknowns per output, so the system is underdetermined: with almost no regularisation the model can fit the training data exactly (training error ~ 0), including the noise. This doesn't generalise (test error 0.787, worse than the baseline).

(b) Both curves approach the baseline (~0.55 to 0.57). A huge lambda forces theta toward 0, so the prediction is (0, 0) for every frame.

(c) Small lambda (left side) is overfitting: train error tiny, test error large. Large lambda (right side) is underfitting: both errors high and equal to the baseline. The best lambda sits in between: there the train error (0.259) and test error (0.277) are close, which is the sign of a well-balanced model.

## Q-C4

Prediction (see predictions.md, written before running): edge more accurate, because of the stronger signal.

Result at best lambda (6.3e-03):

| group (true distance) | n | mean position error | error of always guessing (0, 0) | model / naive |
|---|---|---|---|---|
| < 0.4 (centre) | 17 | **0.135** | 0.241 | 0.56 |
| > 0.6 (edge) | 31 | **0.289** | 0.707 | 0.41 |

In absolute terms the centre is located about twice as accurately, so **my prediction was wrong**. Relative to the naive guess, however, the model improves more at the edge (error cut to 41% of the naive error, against 56% at the centre). So the stronger edge signal did help, but not enough to beat the fact that the edge is simply a larger area, where a given mistake costs more distance.

Explanation: the regularised linear model shrinks predictions toward the centre. The mean distance from the centre of the predictions is 0.381 versus 0.533 for the true positions. For edge defects the true mean is 0.707 and the predicted mean 0.604; for central defects 0.241 and 0.108. Shrinkage alone does not explain the edge error, though: the average inward shift is only 0.10, while the mean error is 0.289. The edge error is almost entirely in the distance, not the direction (mean angle error 2.3 degrees at the edge versus 11.4 at the centre; mean radial error 0.286 out of 0.289). The radial misses go both ways (65% of edge frames are pulled inwards, the rest pushed outwards), and they track the defect size: the correlation of the signed radial error with the defect radius r is 0.91. Small edge defects (below the median radius) are pulled inwards by 0.345 on average, large ones are pushed outwards by 0.123. The likely reason is that the model reads "weak signal" as "far from the edge", but the signal depends on both position and size, so a small defect at the edge looks like a larger one nearer the centre. A strong signal does not by itself mean a small position error with this model. (Caveat: the central group is small, n = 17, and the weakest central frames are near the noise level.)

End of report.
