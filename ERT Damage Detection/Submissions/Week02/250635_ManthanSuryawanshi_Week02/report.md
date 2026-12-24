# Week 2 report: 250635_ManthanSuryawanshi

## A2
My file has 300 frames: 60 intact (kind 0), 111 crack-like (kind 1) and 129 moisture-like (kind 2).
A real experiment can only give me `dv` (damaged minus intact, with measurement noise). `dv_clean` needs the exact noise-free simulation, so it cannot be measured. We keep it only to study the physics (what the defect alone does to the readings) and to see how much of a signal is lost in the noise.

## A3
![Figure 1](figures/fig1.png)
Top: `v0`, the 208 readings of the intact disc. Bottom: `dv_clean` for a crack-like frame (frame 1, distance 0.69) and a moisture-like frame (frame 7, distance 0.76).
The main difference is the sign. The crack-like defect (conductivity drops) mostly pushes readings up (max +0.0153, min only -0.0017), while the moisture-like defect (conductivity rises) mostly pushes them down (min -0.0506, max +0.0045). The two curves are roughly mirror images in sign (they are not the same shape, since the defects sit at different places), and both are localised: only the readings whose electrodes are near the defect change a lot.

## B1
![Figure 2](figures/fig2.png)
Peak |dv_clean| grows as the defect moves towards the edge, over about two orders of magnitude. Defects near the centre sit close to or below the noise lines, while defects near the edge are far above them. Crack-like and moisture-like frames follow the same overall trend.

## B2
Median peak for dist < 0.3: 0.00492. For dist > 0.7: 0.0491. Ratio = 9.99, so an edge defect changes the readings about 10 times more than a central one (the handout says "about 10 times", which matches).
16 damaged frames have peak < 3 * noise_std (3e-3). All 16 are central or mid-radius defects at distances 0.098, 0.117, 0.194, 0.21, 0.21, 0.212, 0.215, 0.299, 0.302, 0.327, 0.34, 0.354, 0.357, 0.404, 0.408, 0.413 (all below 0.42), and all have small radii (0.08 to 0.14). They are weak because they are near the centre and small, so they are hard to see even before noise is added.

## C1
![Figure 3](figures/fig3.png)
Features = `dv`. Baseline (always guess (0, 0)) = 0.577. Test error at the smallest lambda = 1.279, more than twice the baseline. The best test error = 0.5769 (at lambda about 16), which is the same as the baseline (0.5769 vs 0.5769 to 4 digits). The model cannot beat guessing the centre.
Why: a crack-like defect and a moisture-like defect at the same place give readings of opposite sign, so the map from `dv` to position is not linear (the sign depends on the kind, not on the position). The best a linear model can do is output about the mean position (0, 0), which is the baseline. The ridge penalty pushes the weights towards zero, which is why the best lambda lands where predictions are almost constant.

## C2
![Figure 4](figures/fig4.png)
Features = `|dv|`. Using the absolute value removes the sign, which was the problem in C1.
| lambda | train | test |
|---|---|---|
| smallest (1e-10) | 0.0000 | 0.6961 |
| best (4e-3) | 0.2381 | 0.2691 |
| largest (1e2) | 0.5339 | 0.5758 |

Baseline 0.577. At the best lambda the test error is 0.269, less than half the baseline.

## C3
(a) At the smallest lambda the training error is 0.0000 (exact fit) but the test error is 0.696, worse than the baseline. The training set has 168 frames and there are 208 unknowns per output, so there are more unknowns than equations and the model can fit the training data exactly, noise included.
(b) At the largest lambda, the training error (0.534) and test error (0.576) are both high and close to each other, and close to the baseline.
(c) The smallest lambda end is overfitting (train 0.0, test 0.70, huge gap). The largest lambda end is underfitting (both errors near the baseline; the weights are squeezed to almost zero).

## C4
Prediction (written in predictions.md before running): I predicted that edge defects (dist > 0.6) would be located better than central ones (dist < 0.4), because edge defects have a much stronger signal (B2), and that predictions would be shrunk towards the centre.
Result at best lambda: mean position error is 0.114 for test frames with true distance < 0.4 (16 frames) and 0.281 for true distance > 0.6 (32 frames). So my first prediction was wrong: central defects are located about 2.5 times more accurately than edge ones.
My second prediction was right: the mean distance from the centre is 0.437 for predictions and 0.546 for the true positions, so the predictions are pulled towards the centre.
Explanation: the central frames are few and the model is a linear map, so it is easy to be close when the guess is near the centre anyway (shrinkage towards (0, 0) is harmless there). For edge defects, shrinkage pulls the guess inwards, which costs a lot of error, even though the signal there is strong. So the signal strength (B2) tells us whether we can see the defect, not how accurately a regularised linear model can place it. Note also the sample sizes (16 and 32 frames) are small, so these numbers are noisy.

## Notes
- Part D checklist: base path is relative, notebook outputs cleared, only the `.npz` data file is included, and the numbers above come from running the notebook on my own file.
