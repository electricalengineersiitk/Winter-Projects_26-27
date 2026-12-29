# Week 2 report: 250972_SamyakYadav

All numbers below come from `week02.ipynb`, run top to bottom on `250972_SamyakYadav_week02.npz`.

## Q-A2

**Frame counts** (`np.bincount(kind)`):

| kind | meaning       | frames |
| ---- | ------------- | ------ |
| 0    | intact        | 60     |
| 1    | crack-like    | 123    |
| 2    | moisture-like | 117    |
|      | total         | 300    |

**dv vs dv_clean:**

In the real experiment, we would always get dv. While measuring voltages, we would always have some error due to electronics etc. Our dataset included noise over all 208 values of about 0.001.

dv is what we get from the experiment, but dv_clean is what we get from the formula, and follows the actual property.

## Q-A3

![Figure 1](figures/fig1.png)

Top: `v0`, the intact readings. Bottom: `dv_clean` for crack-like frame 6 (distance 0.626, conductivity 0.022) and moisture-like frame 0 (distance 0.707, conductivity 14.85).
The two curves change in opposite directions: the crack-like defect (frame 6) makes the readings rise, with spikes up to about +0.09, while the moisture-like defect (frame 0) makes them fall, with dips down to about −0.06. This is because a crack blocks current (conductivity 0.022) and raises the voltages, while moisture conducts better (conductivity 14.85) and lowers them. Both changes are concentrated in readings of about 55–140, the injections where the current passes near the defect.

## Q-B2

![Figure 2](figures/fig2.png)

| group (damaged frames)       | frames | median of largest \|dv_clean\| |
| ---------------------------- | ------ | ------------------------------ |
| distance < 0.3 (near centre) | 34     | 0.00421                        |
| distance > 0.7 (near edge)   | 60     | 0.0527                         |
| ratio (edge / centre)        |        | **12.5**                       |

18 damaged frames have their largest change below 3 × noise_std (0.003). Their distances range from 0.065 to 0.424, so all of them are within 0.43 of the centre.

Figure 2 shows the largest change rising steadily with distance from the centre: from about 0.002–0.005 for defects near the centre to about 0.05–0.15 near the edge, roughly 30–50 times larger (note the log scale). At any given distance the points still spread by up to about 10×, because the defects differ in size and conductivity. Crack-like and moisture-like points overlap completely, so the strength of the signal depends on where the defect is, not on its kind.

My ratio is 0.0527 / 0.00421 ≈ 12.5, smaller than the lecture's ≈ 20, but the same effect: edge defects are seen more than 10 times better. The lecture moved one defect between the exact centre and the edge, while my groups cover ranges of distance (< 0.3 and > 0.7) and mix defects of different sizes and conductivities, so the difference between the medians is smaller.

18 of my 240 damaged frames (7.5%) have their largest change below 3 × noise_std = 0.003. They are all near the centre, with distances from 0.065 to 0.424 (the lower-left corner of Figure 2). For these frames even the largest change in the frame is only about 1–3 times the noise, so in a real noisy measurement they would be hard to tell apart from an intact frame. This is the "blind spot" at the centre from the lecture.

## Q-C1

![Figure 3](figures/fig3.png)

Features = `dv` (the noisy readings, sign included).

| quantity                             | value                              |
| ------------------------------------ | ---------------------------------- |
| test error at the smallest λ (1e-10) | 1.272                              |
| best test error                      | 0.5428, at λ = 100 (the largest λ) |
| baseline (always guess (0, 0))       | 0.5428                             |

The best test error equals the baseline, and it only gets there at the largest λ, where the predictions are squashed to the centre. This model cannot beat the baseline.

In Figure 3 the test error falls from 1.272 at the smallest λ towards the baseline, but never goes below it. The best value, 0.5428 at λ = 100, is the same as the baseline (0.5428). At that λ, θ is almost zero, so the model just predicts the centre.

The reason is in Figure 1: a crack-like and a moisture-like defect change the readings in opposite directions (frame 6 spikes up, frame 0 dips down). Now picture a crack and a moisture defect at the same spot. Their dv are roughly mirror images, but they need the same answer (x, y). The model is linear (prediction = dv · θ), so flipping the sign of dv flips the prediction to the opposite side of the disc. No single θ can map both opposite inputs to the same position. Since my data has both kinds in about equal numbers (123 and 117), any weights that help one kind hurt the other, and the smallest error comes from shrinking θ to zero, which is the same as guessing (0, 0).

## Q-C2

![Figure 4](figures/fig4.png)

Features = `|dv|`.

| λ               | train error | test error |
| --------------- | ----------- | ---------- |
| smallest, 1e-10 | 0.0000022   | 1.059      |
| best, 0.0398    | 0.309       | **0.302**  |
| largest, 100    | 0.587       | 0.542      |
| baseline        |             | 0.543      |

Yes, it beats the baseline. At the best λ = 0.0398 the test error is 0.302, compared with 0.543 for always guessing the centre: 0.241 lower, or about 44% smaller. In Figure 4 the test curve dips well below the dashed baseline in the middle, which it never did in C1.

Taking |dv| removes the sign. In C1, a crack and a moisture defect at the same spot gave roughly opposite dv, which pushed a linear model to opposite answers. With |dv| both kinds give similar features: large values at the readings whose current passes near the defect. So the pattern of which readings are large tells the model where the defect is, whatever its kind, and one set of weights works for both.

## Q-C3

Reading the U-curve in Figure 4:

**(a)** There are 168 training frames and 208 unknowns per output. At λ = 1e-10 the training error is 0.0000022, but the test error is 1.059.

At λ = 1e-10 there are 168 training frames but 208 unknowns per output, so there are more unknowns than equations, and some set of weights can fit every training frame exactly. With λ this small, ridge is almost plain least squares and finds such a fit: the training error is 0.0000022. But to fit every frame exactly, the weights also fit the noise in those frames. On the 72 test frames, whose noise is different, they fail badly: the test error is 1.059, about twice the baseline (0.543). The model has memorised the training frames rather than learned where defects are.

**(b)** At λ = 100 the train error is 0.587 and the test error is 0.542, and the baseline is 0.543.

At λ = 100 the penalty λ‖θ‖² outweighs fitting the data, so ridge shrinks θ almost to zero. Then every prediction is about (0, 0), so the model just guesses the centre, which is the baseline. The test error approaches the baseline (0.542 vs 0.543). The train error approaches the same kind of number for the training frames (0.587): the RMS distance of the training defects from the centre. The two differ slightly only because the two sets contain different frames.

**(c)** The left side (small λ) is overfitting: the training error is almost 0 but the test error is high (about 1.06), because the model fits the noise in the training frames. The right side (large λ) is underfitting: both errors are high (about 0.54–0.59), because θ is squashed so much that the model ignores the data and guesses the centre. The best λ is 0.0398, at the bottom of the test curve's U (test error 0.302). There, train (0.309) and test (0.302) are almost equal and both well below the baseline, so the model has learned the real pattern without memorising the noise.

## Q-C4

**My prediction** ([predictions.md](predictions.md), committed before the check): near-edge defects would be located more accurately than near-centre defects, because they give stronger signals.

**Result** (test frames, best λ = 0.0398):

| group               | test frames | mean position error | mean true distance | mean predicted distance |
| ------------------- | ----------- | ------------------- | ------------------ | ----------------------- |
| near centre (< 0.4) | 24          | **0.187**           | 0.249              | 0.063                   |
| near edge (> 0.6)   | 29          | **0.317**           | 0.705              | 0.601                   |
| all test frames     | 72          |                     | 0.501              | 0.332                   |

My prediction was wrong. Near-centre test defects had a mean position error of 0.187 (24 frames) and near-edge ones 0.317 (29 frames), so the centre was located about 1.7 times more accurately, the opposite of what I expected.

This surprised me, because Part B showed that edge defects give signals more than 10 times stronger. The explanation is in the distance columns: the predictions are pulled towards the centre. Over all test frames, the mean predicted distance is 0.332 against a true 0.501. For near-centre defects it is 0.063 against 0.249, and for near-edge defects 0.601 against 0.705. Ridge's penalty λ‖θ‖² keeps θ small, and a small θ pulls every prediction towards (0, 0). For centre defects this costs little, because they are already close to (0, 0): their mean error (0.187) is even smaller than their mean distance from the centre (0.249). For edge defects, being pulled inward, plus any error in direction around a ring of radius about 0.7, adds a lot of error. So two effects compete: stronger signals help edge defects, but shrinkage towards the centre hurts them more, and in my data the shrinkage wins. My reasoning about signal strength was right, but I hadn't thought about what ridge does to the predictions.

End of report.
