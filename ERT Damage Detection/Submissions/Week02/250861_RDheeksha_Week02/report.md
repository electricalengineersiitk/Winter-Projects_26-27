# Week 2 report: 250861_RDheeksha

## A2
My file has 300 frames: 60 intact, 126 crack-like and 114 moisture-like.

A real experiment gives `dv`, because every measurement carries noise. We keep `dv_clean` to study the physics on its own: how large a defect's effect really is, and how it compares with the noise.

## A3
![Figure 1](figures/fig1.png)

The main difference is sign: the crack frame (0) has large positive spikes (up to 0.068), while the moisture frame (1) has large negative dips (down to -0.052).
The spikes are also at different reading numbers, because the two defects are at different places.

## B2
![Figure 2](figures/fig2.png)

The median largest |dv_clean| is 0.00447 for defects closer than 0.3 to the centre (39 frames) and 0.0515 for those farther than 0.7 (51 frames), a ratio of 11.5.

This is smaller than the lecture's "about 20 times". The lecture compared one edge and one centre defect of the same size, whereas these are medians over groups with different positions, sizes and conductivities.

20 of my 240 damaged frames stay below 3 x noise_std. All are in the inner part of the disc, at distances 0.06 to 0.39, and all have radius 0.162 or less. One of them is below noise_std itself.

## C1
![Figure 3](figures/fig3.png)

| Quantity | RMS error |
|---|---|
| Test, smallest lambda (1e-10) | 1.457 |
| Best test (lambda = 0.063) | 0.523 |
| Baseline | 0.531 |

The best model is only 0.008 below the baseline, so in practice it does not beat it.

Figure 1 shows that a crack and a moisture defect push the readings in opposite directions. At the same spot, `dv` is positive-dominated for one and roughly the reverse, negative-dominated, for the other, but the target (x, y) is identical. The model is linear with no intercept, so flipping the sign of `dv` flips the predicted position to the opposite side of the disc. It cannot satisfy both, and the compromise is to predict close to the centre.

## C2
![Figure 4](figures/fig4.png)

| lambda | Train RMS | Test RMS |
|---|---|---|
| 1e-10 (smallest) | 0.0000016 | 0.644 |
| 0.0158 (best) | 0.266 | 0.281 |
| 100 (largest) | 0.562 | 0.530 |

Taking the absolute value removes most of the sign difference, and the best test error is far below the baseline of 0.531.

## C3
**(a)** There are 168 training frames and 208 unknowns per output. With more unknowns than equations, the model can fit every training frame, noise included, so the training error is almost zero (0.0000016). The test error is 0.644, worse than the baseline.

**(b)** At lambda = 100 the penalty pushes theta towards zero, so every prediction goes towards (0, 0). Both curves therefore approach the error of guessing the centre: 0.530 on test (baseline 0.531) and 0.562 on train. They differ because the two sets contain different defect positions.

**(c)** The left side (small lambda) is overfitting: train error near zero, test error high. The right side (large lambda) is underfitting: both errors high. The best value, 0.0158, lies between them.

## C4
Prediction (in `predictions.md`): edge defects would be located more accurately.

| Test group | Frames | Mean position error | Mean true distance | Mean predicted distance |
|---|---|---|---|---|
| Centre (< 0.4) | 24 | 0.155 | 0.255 | 0.101 |
| Edge (> 0.6) | 25 | 0.312 | 0.707 | 0.552 |

The prediction was wrong: the error near the edge was about twice that near the centre.

The model pulls its predictions towards the centre: over all test frames the mean predicted distance is 0.329, against a true 0.492. This shrinkage costs little when the defect really is near the centre, but a lot when it is near the edge. So a small position error near the centre does not mean ERT senses the centre well; Figure 2 shows the signal there is much weaker.
